#!/usr/bin/env bash
# Tests the build entry points themselves: the Makefile, or make.bat on Windows.
# The compile jobs in ci.yml only take the success path with every tool
# installed; this script checks what a writer meets before that:
#
#   no-tex    No TeX on PATH. `help` works, each target names the one
#             tool it is missing, `fonts` downloads the windows font set, and
#             `update` installs a release built here into a copy of the
#             template: from a local zip, and from a local server that stands
#             in for GitHub's API, whose digest it must check.
#   texcount  TeXcount on PATH, latexmk still absent. Build targets still
#             refuse, and `wordcount` prints the counts TeXcount itself gives,
#             for the multi-file thesis and for one-file documents.
#
# Usage: bash scripts/test-make.sh no-tex|texcount

set -uo pipefail

stage=${1:-}
case $stage in
  no-tex|texcount) ;;
  *) echo "Usage: bash scripts/test-make.sh no-tex|texcount" >&2; exit 2 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
server=''
trap '[[ -z $server ]] || { kill "$server"; wait "$server"; } 2>/dev/null; rm -rf "$work"' EXIT
failures=0

is_windows() { [[ ${RUNNER_OS:-} == Windows || $OSTYPE == msys* || $OSTYPE == cygwin* ]]; }

# run_make DIR TARGET: run the platform's entry point in DIR.
# Sets $out (stdout and stderr together) and $status.
run_make() {
  local dir=$1 target=$2
  if is_windows; then
    out=$(cd "$dir" && MSYS_NO_PATHCONV=1 cmd /d /c "call make.bat $target" </dev/null 2>&1)
  else
    out=$(make -C "$dir" --no-print-directory "$target" </dev/null 2>&1)
  fi
  status=$?
}

# run_update DIR [force] [VERSION]: `make update` (make.bat update on Windows) in DIR.
run_update() {
  local dir=$1 force='' version='' arg
  shift
  for arg in "$@"; do
    if [[ $arg == force ]]; then force=force; else version=$arg; fi
  done
  if is_windows; then
    out=$(cd "$dir" && MSYS_NO_PATHCONV=1 cmd /d /c "call make.bat update $version $force" </dev/null 2>&1)
  else
    out=$(make -C "$dir" --no-print-directory update ${force:+FORCE=1} ${version:+VERSION=$version} </dev/null 2>&1)
  fi
  status=$?
}

# native_path PATH: PATH as the platform's own programs read it.
native_path() {
  if is_windows; then cygpath -w "$1"; else echo "$1"; fi
}

# sha256: the SHA-256 of standard input, in hexadecimal.
sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum | cut -d ' ' -f 1; else shasum -a 256 | cut -d ' ' -f 1; fi
}

pass() { echo "ok   - $1"; }
fail() {
  echo "FAIL - $1"
  printf '%s\n' "$out" | sed 's/^/       | /'
  failures=$((failures + 1))
}

# expect_ok NAME PATTERN: the last run exited 0 and printed PATTERN.
expect_ok() {
  if ((status == 0)) && grep -q -- "$2" <<<"$out"; then pass "$1"
  else fail "$1 (exit $status; expected 0 and output matching '$2')"; fi
}

# expect_error NAME PATTERN: the last run failed and printed PATTERN.
expect_error() {
  if ((status != 0)) && grep -q -- "$2" <<<"$out"; then pass "$1"
  else fail "$1 (exit $status; expected non-zero and output matching '$2')"; fi
}

# check NAME COMMAND...: COMMAND succeeds.
check() {
  local name=$1
  shift
  if "$@"; then pass "$name"; else fail "$name"; fi
}

# count_of LABEL: the number the last run printed after LABEL. The labels'
# English part is matched, so the Makefile's "(Chinese characters)\t:" and
# make.bat's "Chinese characters:" both read.
count_of() {
  sed -n "s/.*$1[^0-9]*\([0-9][0-9]*\).*/\1/p" <<<"$out" | head -n 1
}

# expect_count NAME LABEL EXPECTED
expect_count() {
  local got
  got=$(count_of "$2")
  if ((status == 0)) && [[ $got == "$3" ]]; then pass "$1: $2 = $3"
  else fail "$1: $2 expected $3, got '${got:-nothing}' (exit $status)"; fi
}

# texcount_says DIR MODE: words in text by TeXcount's own one-line summary
# (-1), a different output path from the detailed block the entry points read.
texcount_says() {
  (cd "$1" && texcount main.tex -inc -1 "$2" 2>/dev/null) |
    sed -n 's/^\([0-9][0-9]*\)+.*/\1/p' | head -n 1
}

# fixture NAME BODY: a directory holding the entry points and a one-file main.tex.
fixture() {
  local dir="$work/$1"
  mkdir -p "$dir"
  cp "$root/Makefile" "$root/make.bat" "$dir/"
  printf '%s\n' "$2" >"$dir/main.tex"
  echo "$dir"
}

# template_copy DIR: a writer's project as this checkout would make it, the
# files its scripts/template-files.sha256 lists, that manifest and main.tex.
template_copy() {
  local dir=$1 path
  while read -r _ path; do
    mkdir -p "$dir/$(dirname "$path")"
    cp "$root/$path" "$dir/$path"
  done <"$root/scripts/template-files.sha256"
  cp "$root/scripts/template-files.sha256" "$dir/scripts/"
  cp "$root/main.tex" "$dir/"
}

# release_json FILE DIGEST: a release v9.9.9 as GitHub's API gives it, whose
# update zip, listed after another asset, has the digest DIGEST, a JSON value.
release_json() {
  mkdir -p "$(dirname "$1")"
  cat >"$1" <<EOF
{
  "tag_name": "v9.9.9",
  "assets": [
    {
      "name": "TongjiThesis-style.zip",
      "uploader": { "login": "github-actions[bot]", "type": "Bot" },
      "digest": "sha256:$(printf 'another asset' | sha256)",
      "browser_download_url": "$base/download/TongjiThesis-style.zip"
    },
    {
      "name": "TongjiThesis-update.zip",
      "uploader": { "login": "github-actions[bot]", "type": "Bot" },
      "digest": $2,
      "browser_download_url": "$base/download/TongjiThesis-update.zip"
    }
  ]
}
EOF
}

# release_zip DIR ZIP: the zip Publish builds from DIR, every path of its list,
# from git.
release_zip() {
  (
    cd "$1" || exit 1
    rm -rf .git
    git init -q . 2>/dev/null || exit 1
    git -c core.autocrlf=false add -A || exit 1
    # shellcheck disable=SC2046 # past its comments, the list holds one path per line
    git -c core.autocrlf=false archive --format=zip -o "$2" "$(git write-tree)" $(grep -v '^#' scripts/template-files.txt)
  )
}

# insert_line FILE LINE: FILE with LINE after its first line.
insert_line() {
  { head -n 1 "$1" && printf '%s' "$2" && tail -n +2 "$1"; } >"$1.new" && mv "$1.new" "$1"
}

# bump_checkout FILE: FILE with a newer actions/checkout, as Dependabot bumps it.
bump_checkout() {
  sed 's|\(actions/checkout@\)v[0-9][0-9]*|\1v99|' "$1" >"$1.new" && mv "$1.new" "$1"
}

# `make update` (make.bat update) to v9.9.9, a release built here from this
# checkout. It changes the class, adds a font set, drops the mac one, bumps
# thesis.yml as Dependabot would, writes its version into version.txt as a
# release commit does, and changes the update scripts and make.bat near their
# top, so a script that kept reading the file it replaced would read the wrong
# text.
test_update() {
  local old release zip dir file candidate python
  old=$(sed -n '/\\ProvidesClass{tongjithesis}/{s/.*\[\(v[^] ]*\).*/\1/p;q;}' "$root/style/tongjithesis.cls")
  release=$work/release
  zip=$work/TongjiThesis-update.zip
  template_copy "$release"
  sed '/\\ProvidesClass{tongjithesis}/s/\[v[0-9.]*/[v9.9.9/' "$release/style/tongjithesis.cls" >"$work/cls"
  printf '%s\n' '% A change in v9.9.9.' >>"$work/cls"
  mv "$work/cls" "$release/style/tongjithesis.cls"
  printf '%s\n' 9.9.9 >"$release/version.txt"
  printf '%s\n' '% A font set new in v9.9.9.' >"$release/style/font/tongji-cjk-font-new.def"
  rm "$release/style/font/tongji-cjk-font-mac.def"
  insert_line "$release/scripts/update.sh" $'# A change in v9.9.9.\n'
  insert_line "$release/scripts/update.ps1" $'# A change in v9.9.9.\n'
  insert_line "$release/make.bat" $'REM A change in v9.9.9.\r\n'
  bump_checkout "$release/.github/workflows/thesis.yml"
  # The new hashes, then the zip; and a zip whose latexmkrc its hashes do not describe.
  if ! (cd "$release" && git init -q . 2>/dev/null && git add -A && bash scripts/update.sh --manifest >/dev/null) ||
    ! release_zip "$release" "$zip" ||
    ! cp -R "$release" "$work/tampered" ||
    ! printf '%s\n' '# Not in the hashes.' >>"$work/tampered/latexmkrc" ||
    ! release_zip "$work/tampered" "$work/tampered.zip"; then
    out=''
    fail "build the v9.9.9 update zips"
    return
  fi

  # A Dependabot pull request changes thesis.yml alone and cannot rewrite the
  # hashes, so the hashes must not depend on it.
  dir=$work/dependabot
  template_copy "$dir"
  bump_checkout "$dir/.github/workflows/thesis.yml"
  out=$(cd "$dir" && git init -q . 2>/dev/null && git add -A && bash scripts/update.sh --manifest 2>&1)
  check "a bump of thesis.yml leaves the hashes as they were" cmp -s "$dir/scripts/template-files.sha256" "$root/scripts/template-files.sha256"

  # A release commit writes the version alone into version.txt, and Publish
  # checks the hashes of that commit, so they must not depend on it either.
  dir=$work/release-commit
  template_copy "$dir"
  printf '%s\n' 9.9.9 >"$dir/version.txt"
  out=$(cd "$dir" && git init -q . 2>/dev/null && git add -A && bash scripts/update.sh --manifest 2>&1)
  check "a release's version.txt leaves the hashes as they were" cmp -s "$dir/scripts/template-files.sha256" "$root/scripts/template-files.sha256"

  dir=$work/update-clean
  template_copy "$dir"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "update installs a release and names both versions" "$old → v9.9.9"
  check "update prints the compare link" grep -qF "compare/$old...v9.9.9" <<<"$out"
  check "update replaces the class" grep -qF 'A change in v9.9.9' "$dir/style/tongjithesis.cls"
  check "update adds a file new in the release" test -f "$dir/style/font/tongji-cjk-font-new.def"
  check "update removes a file the release no longer has" test ! -e "$dir/style/font/tongji-cjk-font-mac.def"
  check "update backs up the class it replaced" cmp -s "$dir/.template-backup/$old/style/tongjithesis.cls" "$root/style/tongjithesis.cls"
  check "update backs up the file it removed" cmp -s "$dir/.template-backup/$old/style/font/tongji-cjk-font-mac.def" "$root/style/font/tongji-cjk-font-mac.def"
  check "git ignores the backups" grep -qxF '*' "$dir/.template-backup/.gitignore"
  check "update installs the release's hashes" cmp -s "$dir/scripts/template-files.sha256" "$release/scripts/template-files.sha256"
  check "update leaves main.tex alone" cmp -s "$dir/main.tex" "$root/main.tex"
  check "update replaces thesis.yml" grep -qF 'actions/checkout@v99' "$dir/.github/workflows/thesis.yml"
  check "update replaces version.txt" grep -qx '9.9.9' "$dir/version.txt"
  for file in scripts/update.sh scripts/update.ps1 make.bat; do
    check "update replaces $file, which runs it" grep -qF 'A change in v9.9.9' "$dir/$file"
  done
  check "the replaced scripts finish the update" grep -qF 'compile again' <<<"$out"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "a second update finds nothing to do" "up to date"

  dir=$work/update-again
  template_copy "$dir"
  mkdir -p "$dir/.template-backup/$old"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "update keeps an earlier backup of the same version" ".template-backup/$old-2/"
  check "the second backup holds the class" test -f "$dir/.template-backup/$old-2/style/tongjithesis.cls"

  dir=$work/update-tampered
  template_copy "$dir"
  TONGJI_UPDATE_ZIP=$(native_path "$work/tampered.zip") run_update "$dir"
  expect_error "update refuses a zip its hashes do not describe" "latexmkrc in TongjiThesis-update.zip does not match"
  check "the refused zip changes nothing" cmp -s "$dir/style/tongjithesis.cls" "$root/style/tongjithesis.cls"

  dir=$work/update-edited
  template_copy "$dir"
  printf '%s\n' '% My change.' >>"$dir/style/tongjithesis.cls"
  cp "$dir/style/tongjithesis.cls" "$work/edited.cls"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_error "update refuses to replace a class the writer changed" "and v9.9.9 changes them too"
  check "the refusal names the class" grep -qx '  style/tongjithesis.cls' <<<"$out"
  check "the refused update changes nothing" cmp -s "$dir/style/tongjithesis.cls" "$work/edited.cls"
  check "the refused update makes no backup" test ! -e "$dir/.template-backup"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir" force
  expect_ok "FORCE replaces the changed class" "$old → v9.9.9"
  check "FORCE backs up the changed class" cmp -s "$dir/.template-backup/$old/style/tongjithesis.cls" "$work/edited.cls"

  dir=$work/update-kept
  template_copy "$dir"
  printf '%s\n' '# My setting.' >>"$dir/latexmkrc"
  cp "$dir/latexmkrc" "$work/latexmkrc"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "update keeps a change to a file the release leaves as it was" "latexmkrc (you changed it"
  check "the kept file is the writer's" cmp -s "$dir/latexmkrc" "$work/latexmkrc"

  # thesis.yml and version.txt have no hash, so a changed one is replaced
  # without a question, and a missing one is added: an Overleaf project has no
  # version.txt.
  dir=$work/update-workflow
  template_copy "$dir"
  rm "$dir/version.txt"
  printf '%s\n' '# My change.' >>"$dir/.github/workflows/thesis.yml"
  cp "$dir/.github/workflows/thesis.yml" "$work/thesis.yml"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "update replaces a changed thesis.yml without an edit check" "replaced  .github/workflows/thesis.yml"
  check "the replaced thesis.yml is the release's" cmp -s "$dir/.github/workflows/thesis.yml" "$release/.github/workflows/thesis.yml"
  check "the backup keeps the changed thesis.yml" cmp -s "$dir/.template-backup/$old/.github/workflows/thesis.yml" "$work/thesis.yml"
  check "update adds a missing version.txt" cmp -s "$dir/version.txt" "$release/version.txt"

  dir=$work/update-deleted
  template_copy "$dir"
  rm "$dir/.vscode/settings.json"
  printf '%s\n' '% My change.' >>"$dir/style/font/tongji-cjk-font-mac.def"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "update keeps the deletion of a file the release leaves as it was" ".vscode/settings.json (you deleted it"
  check "the deleted file stays deleted" test ! -e "$dir/.vscode/settings.json"
  check "update keeps a changed file the release drops" grep -qF 'tongji-cjk-font-mac.def (you changed it' <<<"$out"
  check "the changed file the release drops is the writer's" grep -qF '% My change.' "$dir/style/font/tongji-cjk-font-mac.def"

  dir=$work/update-unlisted
  template_copy "$dir"
  rm "$dir/scripts/template-files.sha256"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_error "update without hashes cannot tell the writer's changes" "template-files.sha256 is missing"
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir" force
  expect_ok "FORCE updates a project without hashes" "$old → v9.9.9"

  # make reads VERSION and FORCE from the environment too; update takes them
  # only from its command line. make.bat has no such variables.
  if ! is_windows; then
    dir=$work/update-environment
    template_copy "$dir"
    printf '%s\n' '% My change.' >>"$dir/style/tongjithesis.cls"
    out=$(cd "$dir" && TONGJI_UPDATE_ZIP=$zip VERSION=22.04 FORCE=1 make --no-print-directory update </dev/null 2>&1)
    status=$?
    expect_error "update ignores VERSION and FORCE in the environment" "and v9.9.9 changes them too"
  fi

  # Git for Windows checks text files out with CRLF line endings, the manifest too.
  dir=$work/update-crlf
  template_copy "$dir"
  for file in style/tongjithesis.cls scripts/template-files.sha256; do
    awk '{ printf "%s\r\n", $0 }' "$dir/$file" >"$work/crlf"
    mv "$work/crlf" "$dir/$file"
  done
  TONGJI_UPDATE_ZIP=$(native_path "$zip") run_update "$dir"
  expect_ok "a CRLF checkout is not a change" "$old → v9.9.9"
  check "a CRLF manifest still names the files to remove" test ! -e "$dir/style/font/tongji-cjk-font-mac.def"

  # The download path: a local server answers for GitHub's API and the release.
  python=''
  for candidate in python3 python; do
    if "$candidate" -c 'import sys; sys.exit(sys.version_info < (3, 7))' >/dev/null 2>&1; then
      python=$candidate
      break
    fi
  done
  if [[ -z $python ]]; then
    out=''
    fail "the download tests need Python 3.7 or later on PATH"
    return
  fi
  mkdir -p "$work/www/download"
  cp "$zip" "$work/www/download/"
  cat >"$work/serve.py" <<'EOF'
import http.server, pathlib, sys, threading

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=sys.argv[1], **kwargs)

    def guess_type(self, path):
        return "application/zip" if path.endswith(".zip") else "application/json"

    def log_message(self, *args):
        pass

server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
pathlib.Path(sys.argv[2]).write_text(str(server.server_address[1]))
threading.Timer(300, server.shutdown).start()
server.serve_forever()
EOF
  "$python" "$(native_path "$work/serve.py")" "$(native_path "$work/www")" "$(native_path "$work/port")" \
    </dev/null >"$work/serve.log" 2>&1 &
  server=$!
  for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
    [[ -s $work/port ]] && break
    sleep 0.5
  done
  if [[ ! -s $work/port ]]; then
    out=$(cat "$work/serve.log")
    fail "start the local release server"
    return
  fi
  base=http://127.0.0.1:$(cat "$work/port")
  release_json "$work/www/releases/latest" "\"sha256:$(sha256 <"$zip")\""
  release_json "$work/www/releases/tags/v9.9.9" "\"sha256:$(printf 'another file' | sha256)\""
  release_json "$work/www/releases/tags/v9.9.8" null

  dir=$work/update-download
  template_copy "$dir"
  TONGJI_UPDATE_API=$base/releases run_update "$dir"
  expect_ok "update downloads the latest release and checks its digest" "$old → v9.9.9"

  dir=$work/update-digest
  template_copy "$dir"
  TONGJI_UPDATE_API=$base/releases run_update "$dir" v9.9.9
  expect_error "update refuses a download whose digest differs" "SHA-256 of the download"
  check "the refused download changes nothing" cmp -s "$dir/style/tongjithesis.cls" "$root/style/tongjithesis.cls"

  dir=$work/update-no-digest
  template_copy "$dir"
  TONGJI_UPDATE_API=$base/releases run_update "$dir" v9.9.8
  expect_error "update refuses a release that gives no digest" "no SHA-256 digest"
  check "the release without a digest changes nothing" cmp -s "$dir/style/tongjithesis.cls" "$root/style/tongjithesis.cls"

  dir=$work/update-offline
  template_copy "$dir"
  TONGJI_UPDATE_API=http://127.0.0.1:1/releases run_update "$dir"
  expect_error "update stops when it cannot read the API" "cannot be checked"
  check "the stopped update changes nothing" cmp -s "$dir/style/tongjithesis.cls" "$root/style/tongjithesis.cls"
}

if [[ $stage == no-tex ]]; then
  for tool in latexmk texcount; do
    if command -v "$tool" >/dev/null 2>&1; then
      echo "Precondition: $tool is on PATH. Run the no-tex stage before TeX Live is installed." >&2
      exit 2
    fi
  done

  run_make "$root" help
  expect_ok "help runs without TeX" "Available targets"
  for target in all forms graduate english clean; do
    run_make "$root" "$target"
    expect_error "$target names the missing latexmk" "latexmk not found in PATH"
  done
  run_make "$root" wordcount
  expect_error "wordcount names the missing texcount" "texcount not found in PATH"

  # `fonts` needs no TeX: it downloads the windows set from the font repo's latest release.
  dir=$(fixture fonts '\documentclass{article}')
  mkdir -p "$dir/scripts" && cp "$root/scripts/fetch-fonts.sh" "$dir/scripts/"
  run_make "$dir" fonts
  if ((status == 0)) && [[ -s "$dir/fonts/simsun.ttc" && -s "$dir/fonts/simhei.ttf" ]]; then
    pass "fonts downloads the windows set into fonts/"
  else
    fail "fonts downloads the windows set into fonts/ (exit $status)"
  fi

  test_update

  # Omit just one summary so a successful first count also exercises the total.
  mkdir "$work/bin"
  if is_windows; then
    printf '%s\r\n' '@if not "%4"=="%MISSING_MODE%" echo Words in text: 0' >"$work/bin/texcount.cmd"
  else
    printf '%s\n' '#!/bin/sh' 'if [ "$4" != "$MISSING_MODE" ]; then echo "Words in text: 0"; fi' >"$work/bin/texcount"
    chmod +x "$work/bin/texcount"
  fi
  for mode in -ch-only -char-only -chinese; do
    class='\documentclass{article}'
    if [[ $mode == -char-only ]]; then class='\documentclass[english]{article}'; fi
    dir=$(fixture "missing$mode" "$class")
    PATH="$work/bin:$PATH" MISSING_MODE="$mode" run_make "$dir" wordcount
    expect_error "wordcount rejects a missing $mode summary" "Error: Could not determine word count[.]"
  done
else
  if ! command -v texcount >/dev/null 2>&1; then
    echo "Precondition: texcount is not on PATH. Install it before the texcount stage." >&2
    exit 2
  fi
  if command -v latexmk >/dev/null 2>&1; then
    echo "Precondition: latexmk is on PATH. This stage checks that build targets refuse without it; install TeXcount alone." >&2
    exit 2
  fi

  run_make "$root" all
  expect_error "all still names the missing latexmk when only texcount is installed" "latexmk not found in PATH"

  # The template's own thesis: several files pulled in by \input.
  chinese=$(texcount_says "$root" -ch-only)
  total=$(texcount_says "$root" -chinese)
  run_make "$root" wordcount
  if [[ -n $chinese && $chinese -gt 0 ]]; then
    expect_count "thesis" "Chinese characters" "$chinese"
    expect_count "thesis" "Total characters" "$total"
  else
    fail "TeXcount reports no Chinese characters in the thesis ('${chinese:-nothing}')"
  fi

  # One-file documents print no per-file sums, which is where a count used to go missing.
  dir=$(fixture chinese '\documentclass{article}
\begin{document}
你好世界
\end{document}')
  run_make "$dir" wordcount
  expect_count "one-file Chinese" "Chinese characters" 4
  expect_count "one-file Chinese" "Total characters" 4

  dir=$(fixture english '\documentclass[english]{article}
\begin{document}
Hello world
\end{document}')
  run_make "$dir" wordcount
  expect_count "one-file English" "Latin characters" 10
  expect_count "one-file English" "Total characters" 2

  # An English thesis sets language=english, on a line of its own in the option list.
  dir=$(fixture language-english '\documentclass[
  language=english,
]{tongjithesis}
\begin{document}
Hello world
\end{document}')
  run_make "$dir" wordcount
  expect_count "language=english" "Latin characters" 10

  dir=$(fixture commented-language '\documentclass[
  % language=english,
  language=chinese, % use language=english for an English thesis
]{tongjithesis}
\begin{document}
你好世界
\end{document}')
  run_make "$dir" wordcount
  expect_count "commented English option" "Chinese characters" 4

  dir=$(fixture empty '\documentclass{article}
\begin{document}
\end{document}')
  run_make "$dir" wordcount
  expect_count "one-file empty body" "Chinese characters" 0
  expect_count "one-file empty body" "Total characters" 0
fi

if ((failures > 0)); then
  echo "$failures check(s) failed." >&2
  exit 1
fi
echo "All $stage checks passed."
