#!/usr/bin/env bash
# The files the template owns, listed in scripts/template-files.txt, and their
# hashes in scripts/template-files.sha256: the version a writer's copy holds,
# with which an update tells the writer's own edits from the template.
#
# A hash is taken over the file with its carriage returns removed and, on each
# line marked x-release-please-version, the version replaced by v0.0.0: a
# Windows checkout (CRLF) is not a change, and a release commit, which rewrites
# only those lines, leaves the manifest as it was.
#
# Usage: scripts/update.sh --manifest    rewrite scripts/template-files.sha256
#                                        from the files git tracks (maintainers)

set -euo pipefail

list=scripts/template-files.txt
manifest=scripts/template-files.sha256
marker=x-release-please-version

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

# hash_of FILE: the hash the manifest records for FILE (see above).
hash_of() {
  if LC_ALL=C grep -q "$marker" "$1"; then
    LC_ALL=C tr -d '\r' <"$1" | LC_ALL=C sed "/$marker/s/v[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*/v0.0.0/"
  else
    LC_ALL=C tr -d '\r' <"$1"
  fi | sha256
}

write_manifest() {
  local files file
  # The list holds one path per line; git expands each folder to its files.
  # shellcheck disable=SC2046
  files=$(git ls-files --error-unmatch -- $(cat "$list")) ||
    die "$list names a path that git does not track"
  while IFS= read -r file; do
    [[ $file == "$manifest" ]] || printf '%s  %s\n' "$(hash_of "$file")" "$file"
  done <<<"$files" >"$manifest.update"
  mv -f "$manifest.update" "$manifest"
  echo "Wrote $manifest."
}

main() {
  cd "$(dirname "$0")/.."
  if [[ ${1:-} != --manifest ]]; then
    echo "Usage: scripts/update.sh --manifest" >&2
    exit 2
  fi
  write_manifest
}

main "$@"; exit
