#!/usr/bin/env bash
# Shows how this machine differs from the repo. Reads only; changes nothing.
# Usage (Git Bash): bash src/check-sync.sh    Exit code: 0 in sync, 1 differences.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 2
drift=0

report() { echo "$1"; drift=1; }

same_file() { # repo-file live-file
  if [ ! -e "$2" ]; then report "MISSING  $2  (from $1)"
  elif ! cmp -s <(tr -d '\r' <"$1") <(tr -d '\r' <"$2"); then report "DIFFERS  $2  (from $1)"
  fi
}

for f in .bashrc .bash_profile .gitconfig .inputrc; do same_file "gitconfig/$f" "$HOME/$f"; done
same_file gitconfig/git-prompt.sh "$HOME/.config/git/git-prompt.sh"
for f in AGENTS.md CLAUDE.md RTK.md skills/verify-at-destination/SKILL.md; do
  same_file "settings-claudecode/$f" "$HOME/.claude/$f"
done

# The Claude settings file is a base to merge, so check only that the live file has each shared value.
if [ ! -e "$HOME/.claude/settings.json" ]; then
  report "MISSING  $HOME/.claude/settings.json  (from settings-claudecode/settings.json)"
else
  node -e '
    const fs = require("fs");
    const read = p => JSON.parse(fs.readFileSync(p, "utf8"));
    const missing = [];
    const walk = (want, have, path) => {
      if (Array.isArray(want)) {
        const got = Array.isArray(have) ? have.map(x => JSON.stringify(x)) : [];
        want.filter(x => !got.includes(JSON.stringify(x))).forEach(x => missing.push(path + " lacks " + JSON.stringify(x)));
      } else if (want && typeof want === "object") {
        for (const k in want) walk(want[k], have == null ? have : have[k], path ? path + " > " + k : k);
      } else if (want !== have && !(want === false && have === undefined)) { // an absent plugin flag is off
        missing.push(path + " = " + JSON.stringify(have) + ", shared " + JSON.stringify(want));
      }
    };
    walk(read(process.argv[1]), read(process.argv[2]), "");
    missing.forEach(m => console.log("CLAUDE   " + m));
    process.exit(missing.length ? 1 : 0);
  ' settings-claudecode/settings.json "$HOME/.claude/settings.json" || drift=1
fi

for editor in code:Code codium:VSCodium; do
  cli=${editor%:*}
  command -v "$cli" >/dev/null || continue
  same_file settings-vscode/settings.json "${APPDATA:-$HOME/.config}/${editor#*:}/User/settings.json"
  want=$(sed 's/#.*//' settings-vscode/extensions.txt | tr -d ' \r' | grep .)
  [ "$cli" = codium ] && want=$(printf '%s\n' "$want" | grep -vx ms-python.vscode-pylance | sed 's/^maattdd\.gitless$/maaeettdd.gitless/')
  have=$("$cli" --list-extensions | tr -d '\r' | tr '[:upper:]' '[:lower:]')
  for id in $(comm -23 <(printf '%s\n' "$want" | sort) <(printf '%s\n' "$have" | sort)); do report "$cli: not installed  $id"; done
  # Extra extensions are information only: a project or an employer can need them.
  for id in $(comm -13 <(printf '%s\n' "$want" | sort) <(printf '%s\n' "$have" | sort)); do echo "$cli: not in the list  $id"; done
done

[ "$drift" = 0 ] && echo "in sync"
exit "$drift"
