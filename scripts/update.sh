#!/usr/bin/env bash
# Updates the files the template owns, listed in scripts/template-files.txt, in
# a thesis in progress to a TongjiThesis release, and leaves the writer's own
# files alone. Behind `make update`; scripts/update.ps1 does the same for
# `make.bat update`, so a change here is made there too.
#
#  1. Download TongjiThesis-update.zip from the release (the latest, or the
#     version named) into a temporary folder, and check its SHA-256 against
#     the digest GitHub's API gives for that asset when it is downloaded:
#     Publish attaches the zips after a release is published, so a release can
#     change. The update stops when the API cannot be read, gives no digest, or
#     gives another one.
#  2. Find the template files the writer changed: those whose hash differs from
#     scripts/template-files.sha256, the hashes of the version the project
#     holds. A changed file the new version also changes stops the update,
#     unless --force; one the new version leaves as it was is kept, and so is
#     the deletion of a file the new version does not change. A file the
#     manifest lists as unhashed (the workflows and version.txt, see
#     scripts/template-files.txt) is replaced with no such check.
#  3. Back up each file it replaces or removes in .template-backup/<version>/,
#     install the new files, and remove the template files the new version no
#     longer has.
#
# A hash is taken over the file with its carriage returns removed and, on each
# line marked x-release-please-version, the version replaced by v0.0.0: a
# Windows checkout (CRLF) is not a change, and a release commit, which rewrites
# only those lines, leaves the manifest as it was.
#
# Usage: scripts/update.sh [--force] [vX.Y.Z]
#        scripts/update.sh --manifest    rewrite scripts/template-files.sha256
#                                        from the files git tracks (maintainers)
# For tests: TONGJI_UPDATE_ZIP=<zip> installs a local zip, which has no digest
# to check, and TONGJI_UPDATE_API=<url> reads the releases from another server.

set -euo pipefail

repo=TJ-CSCCG/TongjiThesis
asset=TongjiThesis-update.zip
list=scripts/template-files.txt
manifest=scripts/template-files.sha256
marker=x-release-please-version
tmp=''
trap '[[ -z $tmp ]] || rm -rf "$tmp"' EXIT

die() {
  echo "Error: $*" >&2
  exit 1
}

# sha256: the SHA-256 of standard input, in hexadecimal.
sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | cut -d ' ' -f 1
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 | cut -d ' ' -f 1
  else
    openssl dgst -sha256 -r | cut -d ' ' -f 1
  fi
}

# hash_of FILE: the hash the manifest records for FILE (see the header).
hash_of() {
  if LC_ALL=C grep -q "$marker" "$1"; then
    LC_ALL=C tr -d '\r' <"$1" | LC_ALL=C sed "/$marker/s/v[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*/v0.0.0/"
  else
    LC_ALL=C tr -d '\r' <"$1"
  fi | sha256
}

# recorded MANIFEST PATH: the hash MANIFEST records for PATH, or nothing. A
# manifest read here may have CRLF line endings: Git for Windows checks it out so.
recorded() {
  [[ -f $1 ]] || return 0
  awk -v path="$2" '{ sub(/\r$/, "") } $2 == path { print $1; exit }' "$1"
}

# class_version FILE: the version on the \ProvidesClass line of tongjithesis.cls.
class_version() {
  sed -n '/\\ProvidesClass{tongjithesis}/{s/.*\[\(v[^] ]*\).*/\1/p;q;}' "$1"
}

# inside PATH: PATH is relative and stays inside the project.
inside() {
  case $1 in
    '' | /* | *..* | *\\* | *:*) return 1 ;;
  esac
}

# report WORD LIST: one indented line for each line of LIST, after WORD.
report() {
  local prefix='  '
  [[ -z $1 ]] || prefix=$(printf '  %-10s' "$1")
  [[ -z $2 ]] || printf '%s' "$2" | sed "s|^|$prefix|"
}

write_manifest() {
  local paths files file hash
  # Past its comments, the list holds one path per line, which Publish and the
  # README's git command pass on as they are; git expands each folder to its files.
  paths=$(grep -v '^#' "$list") || die "$list names no path"
  ! LC_ALL=C grep -q -e '^[[:space:]]*$' -e $'\r' -e ' ' <<<"$paths" ||
    die "$list must hold one path per line, with no blank line, space or CR"
  # shellcheck disable=SC2086
  files=$(git ls-files --error-unmatch -- $paths) ||
    die "$list names a path that git does not track"
  while IFS= read -r file; do
    [[ $file != "$manifest" ]] || continue
    case $file in
      # Dependabot rewrites a workflow, and a release commit version.txt: see the list.
      .github/workflows/* | version.txt) hash=unhashed ;;
      *) hash=$(hash_of "$file") ;;
    esac
    printf '%s  %s\n' "$hash" "$file"
  done <<<"$files" >"$manifest.update"
  mv -f "$manifest.update" "$manifest"
  echo "Wrote $manifest."
}

# fetch VERSION ZIP: download the release's update zip into ZIP and check it.
fetch() {
  local version=$1 zip=$2 api url json flat tag rest fields download digest
  if [[ -n ${TONGJI_UPDATE_ZIP:-} ]]; then
    [[ -f $TONGJI_UPDATE_ZIP ]] || die "TONGJI_UPDATE_ZIP=$TONGJI_UPDATE_ZIP is not a file"
    echo "Installing $TONGJI_UPDATE_ZIP, a local file, without a digest check."
    cp "$TONGJI_UPDATE_ZIP" "$zip"
    return
  fi
  command -v curl >/dev/null 2>&1 || die "curl not found in PATH"
  api=${TONGJI_UPDATE_API:-https://api.github.com/repos/$repo/releases}
  if [[ -n $version ]]; then url=$api/tags/$version; else url=$api/latest; fi
  json=$(curl -fsSL --retry 3 --connect-timeout 20 -H 'Accept: application/vnd.github+json' "$url") ||
    die "could not read $url${version:+ (is there a release $version?)}, so the download cannot be checked. Nothing was changed."
  # One line, with no space around the colons, so each field reads "key":value.
  flat=$(printf '%s' "$json" | tr -d '\r\n' | sed 's/"[[:space:]]*:[[:space:]]*/":/g')
  tag=$(sed -n 's/.*"tag_name":"\([^"]*\)".*/\1/p' <<<"$flat")
  [[ $flat == *"\"name\":\"$asset\""* ]] ||
    die "release ${tag:-$version} has no $asset: older releases have none, and a release published minutes ago may still be attaching it. Nothing was changed."
  # The asset's own fields run from its name to its download URL, which GitHub
  # lists last; were that order to change, no digest is found and nothing is installed.
  rest=${flat#*\"name\":\""$asset"\"}
  [[ $rest == *'"browser_download_url":"'* ]] || die "GitHub gives no download URL for $asset. Nothing was changed."
  fields=${rest%%\"browser_download_url\":*}
  download=${rest#"$fields"\"browser_download_url\":\"}
  download=${download%%\"*}
  digest=$(sed -n 's/.*"digest":"sha256:\([0-9a-f]\{64\}\)".*/\1/p' <<<"$fields")
  [[ -n $digest ]] ||
    die "GitHub gives no SHA-256 digest for $asset of $tag, so the download cannot be checked. Nothing was changed."
  echo "Downloading $asset of $tag ..."
  curl -fsSL --retry 3 --connect-timeout 20 -o "$zip" "$download" || die "could not download $download. Nothing was changed."
  [[ $(sha256 <"$zip") == "$digest" ]] ||
    die "the SHA-256 of the download is not the digest GitHub gives for $asset ($digest). Nothing was changed."
}

update() {
  local force=$1 version=$2 new_dir new_manifest old new hash path here before backup n=2
  local replace='' add='' remove='' keep='' conflict=''

  [[ -f style/tongjithesis.cls ]] || die "style/tongjithesis.cls not found: this is not a TongjiThesis project"
  old=$(class_version style/tongjithesis.cls)
  [[ -n $old ]] || die "style/tongjithesis.cls has no version on its \\ProvidesClass line"
  command -v unzip >/dev/null 2>&1 || die "unzip not found in PATH"

  tmp=$(mktemp -d)
  fetch "$version" "$tmp/$asset"
  new_dir=$tmp/new
  unzip -q "$tmp/$asset" -d "$new_dir" || die "could not unpack $asset. Nothing was changed."
  new_manifest=$new_dir/$manifest
  [[ -f $new_manifest && -f $new_dir/style/tongjithesis.cls ]] || die "$asset holds no TongjiThesis update. Nothing was changed."
  new=$(class_version "$new_dir/style/tongjithesis.cls")
  [[ -n $new && -n $(recorded "$new_manifest" style/tongjithesis.cls) ]] ||
    die "$asset holds no class with a version in its $manifest. Nothing was changed."
  # The next update compares the project with this manifest, so it must describe the zip.
  while read -r hash path; do
    path=${path%$'\r'}
    [[ -n $hash ]] || continue
    inside "$path" || die "$asset names a path outside the project: $path. Nothing was changed."
    [[ -f $new_dir/$path && ($hash == unhashed || $(hash_of "$new_dir/$path") == "$hash") ]] ||
      die "$path in $asset does not match its $manifest. Nothing was changed."
  done <"$new_manifest"

  # What to do with each file of the new version.
  while read -r hash path; do
    path=${path%$'\r'}
    [[ -n $hash ]] || continue
    if [[ $hash == unhashed ]]; then
      if [[ ! -f $path ]]; then
        add+="$path"$'\n'
      elif ! cmp -s "$path" "$new_dir/$path"; then
        replace+="$path"$'\n'
      fi
      continue
    fi
    if [[ ! -f $path ]]; then
      before=$(recorded "$manifest" "$path")
      if [[ $force == yes || -z $before || $before != "$hash" ]]; then
        add+="$path"$'\n'
      else
        keep+="$path (you deleted it; $new does not change it)"$'\n'
      fi
      continue
    fi
    cmp -s "$path" "$new_dir/$path" && continue
    here=$(hash_of "$path")
    before=$(recorded "$manifest" "$path")
    if [[ $force == yes || $here == "$hash" || $here == "$before" ]]; then
      replace+="$path"$'\n'
    elif [[ $before == "$hash" ]]; then
      keep+="$path (you changed it; $new does not)"$'\n'
    else
      conflict+="$path"$'\n'
    fi
  done <"$new_manifest"
  # Template files of the old version that the new one no longer has.
  if [[ -f $manifest ]]; then
    while read -r hash path; do
      path=${path%$'\r'}
      inside "$path" && [[ -f $path && -z $(recorded "$new_manifest" "$path") ]] || continue
      if [[ $force == yes || $hash == unhashed || $(hash_of "$path") == "$hash" ]]; then
        remove+="$path"$'\n'
      else
        keep+="$path (you changed it; $new no longer has it)"$'\n'
      fi
    done <"$manifest"
  fi

  if [[ -n $conflict ]]; then
    {
      if [[ -f $manifest ]]; then
        echo "Error: you changed these template files, and $new changes them too:"
      else
        echo "Error: $manifest is missing, so these files may hold your changes:"
      fi
      report '' "$conflict"
      echo "Nothing was changed. Move your changes into your own files (the preamble of main.tex,"
      echo "for example), or replace these files with 'make update FORCE=1' (scripts/update.sh --force),"
      echo "which keeps a copy of each in .template-backup/."
    } >&2
    exit 1
  fi

  if [[ -z $replace$add$remove ]]; then
    cmp -s "$new_manifest" "$manifest" 2>/dev/null || cp "$new_manifest" "$manifest"
    echo "TongjiThesis $new: the template files are up to date."
    [[ -z $keep ]] || { echo "Kept your changes:"; report '' "$keep"; }
    return
  fi

  backup=.template-backup/$old
  while [[ -e $backup ]]; do
    backup=.template-backup/$old-$n
    n=$((n + 1))
  done
  mkdir -p "$backup"
  [[ -f .template-backup/.gitignore ]] || echo '*' >.template-backup/.gitignore
  while IFS= read -r path; do
    [[ -n $path ]] || continue
    mkdir -p "$backup/$(dirname "$path")"
    cp -p "$path" "$backup/$path"
  done <<<"$replace$remove"

  # Each file goes in under a new name and is renamed into place: bash reads a
  # running script as it goes, and this script may be one of the files.
  while IFS= read -r path; do
    [[ -n $path ]] || continue
    mkdir -p "$(dirname "$path")"
    cp "$new_dir/$path" "$path.update"
    mv -f "$path.update" "$path"
  done <<<"$replace$add"
  while IFS= read -r path; do
    [[ -z $path ]] || rm -f "$path"
  done <<<"$remove"
  cp "$new_manifest" "$manifest.update"
  mv -f "$manifest.update" "$manifest"

  echo "TongjiThesis $old → $new"
  report replaced "$replace"
  report added "$add"
  report removed "$remove"
  [[ -z $keep ]] || { echo "Kept your changes:"; report '' "$keep"; }
  echo "The files replaced or removed are in $backup/."
  echo "What changed: https://github.com/$repo/compare/$old...$new"
  echo "Read the notes of the versions after $old in https://github.com/$repo/blob/$new/CHANGELOG.md,"
  echo "then run 'make cleanall' and compile again."
}

main() {
  local force=no version='' semver='^v?[0-9]+\.[0-9]+\.[0-9]+$'
  if [[ -n ${TONGJI_UPDATE_ZIP:-} && $TONGJI_UPDATE_ZIP != /* ]]; then
    TONGJI_UPDATE_ZIP=$PWD/$TONGJI_UPDATE_ZIP
  fi
  cd "$(dirname "$0")/.."
  while (($#)); do
    if [[ $1 == --manifest ]]; then
      write_manifest
      return
    elif [[ $1 == --force ]]; then
      force=yes
    elif [[ $1 =~ $semver ]]; then
      version=v${1#v}
    else
      echo "Usage: scripts/update.sh [--force] [vX.Y.Z] | --manifest" >&2
      exit 2
    fi
    shift
  done
  update "$force" "$version"
}

# One line, read before it runs: an update can replace this file.
main "$@"; exit
