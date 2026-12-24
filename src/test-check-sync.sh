#!/usr/bin/env bash
# Tests check-sync.sh on a temporary machine that matches the repo, then breaks it one way at a time.
# Reads the repo and writes only to a temporary folder. Usage: bash src/test-check-sync.sh    Exit code: 0 all pass, 1 a test failed.
# CI runs it (.github/workflows/sync-check.yml) when check-sync.sh or this file changes.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 2
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
failed=0

fresh() { # a machine with the repo's files, user settings, and stand-in code and codium commands
  rm -rf "$T/home" "$T/appdata" "$T/bin"
  mkdir -p "$T/home/.config/git" "$T/home/.claude/skills/verify-at-destination" "$T/appdata/Code/User" "$T/appdata/VSCodium/User" "$T/bin"
  for f in .bashrc .bash_profile .gitconfig .inputrc; do tr -d '\r' <"gitconfig/$f" >"$T/home/$f"; done
  tr -d '\r' <gitconfig/git-prompt.sh >"$T/home/.config/git/git-prompt.sh"
  for f in AGENTS.md CLAUDE.md RTK.md settings.json skills/verify-at-destination/SKILL.md; do tr -d '\r' <"settings-claudecode/$f" >"$T/home/.claude/$f"; done
  for e in Code VSCodium; do cp settings-vscode/settings.json "$T/appdata/$e/User/settings.json"; done
  for cli in code codium; do
    tr -d '\r' <settings-vscode/extensions.txt | sed 's/#.*//' | awk -v cli="$cli" 'NF && ($2 == "" || $2 == cli) {print $1}' >"$T/bin/$cli.txt"
    printf '#!/usr/bin/env bash\n[ "$1" = --list-extensions ] && cat "$(dirname "$0")/%s.txt"\n' "$cli" >"$T/bin/$cli"
    chmod +x "$T/bin/$cli"
  done
}

t() { # name expected-exit must-match must-not-match (a pattern of "" is skipped)
  local out status
  out=$(HOME="$T/home" APPDATA="$T/appdata" PATH="$T/bin:$PATH" bash check-sync.sh); status=$?
  if [ "$status" = "$2" ] && { [ -z "$3" ] || grep -q -- "$3" <<<"$out"; } && { [ -z "$4" ] || ! grep -q -- "$4" <<<"$out"; }; then
    echo "ok    $1"
  else
    echo "FAIL  $1 (exit $status, expected $2)"; sed 's/^/        /' <<<"$out"; failed=1
  fi
}

U="$T/appdata/Code/User/settings.json"

fresh;                                                          t "a matching machine is in sync" 0 "in sync"
fresh; echo "# edit" >>"$T/home/.inputrc";                      t "a changed LF file is reported without the CR label" 1 "DIFFERS.*inputrc" "CR bytes"
fresh; sed -i 's/$/\r/' "$T/home/.bashrc";                      t "a CRLF copy is reported with the CR label" 1 "DIFFERS.*bashrc.*CR bytes"
fresh; rm "$T/home/.bash_profile";                              t "a missing file is reported" 1 "MISSING.*bash_profile"
fresh; sed -E -i 's/("ruff.lineLength": )[0-9]+/\1999/' "$U";  t "a changed setting is reported" 1 "ruff.lineLength = 999"
fresh; sed -i '/"window.commandCenter"/d' "$U";                t "a missing setting is reported" 1 "window.commandCenter"
fresh; sed -i '1a\  "zzz.extra": 1,' "$U";                       t "an extra setting is not reported" 0 "in sync"
fresh; sed -E -i 's/("editor.rulers": )\[[^]]*\]/\1[999]/' "$U"; t "a missing list item is reported" 1 "editor.rulers lacks"
fresh; sed -i '1a\  "python.analysis.typeCheckingMode": "basic",' "$U"; t "a key of a missing extension is stale" 1 "stale key python.analysis"
fresh; sed -i '1a\  "python.analysis.typeCheckingMode": "basic",' "$U"; echo ms-python.vscode-pylance >>"$T/bin/code.txt"
                                                                t "the same key is fine with its extension" 0 "in sync"
fresh; sed -i '/^ms-python.python$/d' "$T/bin/code.txt";        t "a missing extension is reported" 1 "code: not installed  ms-python.python"
fresh; sed -i 's/^maaeettdd.gitless$/maattdd.gitless/' "$T/bin/codium.txt"; t "the VS Code ID on VSCodium is reported" 1 "codium: not installed  maaeettdd.gitless"
fresh; echo some.extra >>"$T/bin/code.txt";                    t "an extra extension is information only" 0 "code: not in the list  some.extra"
# Take the plugin names from the shared file, so that a flag you turn on or off does not break the test.
off=$(grep -m1 -oE '"[a-z0-9-]+@[a-z0-9-]+": false' settings-claudecode/settings.json | cut -d'"' -f2)
on=$(grep -m1 -oE '"[a-z0-9-]+@[a-z0-9-]+": true' settings-claudecode/settings.json | cut -d'"' -f2)
fresh; sed -i "/\"$off\"/d" "$T/home/.claude/settings.json";    t "a plugin flag that is false may be absent" 0 "in sync"
fresh; sed -i "/\"$on\"/d" "$T/home/.claude/settings.json";     t "a plugin flag that is true must be present" 1 "$on"

# The script skips a line it cannot read, and the cases above build their lists the same way, so check the format here.
bad=$(tr -d '\r' <settings-vscode/extensions.txt | sed 's/#.*//' | grep -vE '^[[:space:]]*([A-Za-z0-9-]+\.[A-Za-z0-9_.-]+([[:space:]]+(code|codium))?)?[[:space:]]*$')
if [ -z "$bad" ]; then echo "ok    every line of extensions.txt is an ID with an optional editor"
else echo "FAIL  extensions.txt has a line that check-sync.sh cannot read: $bad"; failed=1; fi

# The stale key list has the same fault: a pair without its colon matches no key, and the script reports nothing.
pairs=$(grep -m1 -oE 'for pair in [^;]+' check-sync.sh | sed 's/^for pair in //')
badpairs=$(printf '%s\n' $pairs | grep -vE '^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)*\.:[A-Za-z0-9-]+\.[A-Za-z0-9_.-]+$')
if [ -n "$pairs" ] && [ -z "$badpairs" ]; then echo "ok    every stale key pair is a key prefix, a colon and an extension ID"
else echo "FAIL  the stale key list of check-sync.sh is missing or has a pair that is not prefix:id: ${badpairs:-no list found}"; failed=1; fi

exit "$failed"
