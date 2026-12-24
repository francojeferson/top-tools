#!/usr/bin/env bash
# Shows how this machine differs from the repo. Reads only; changes nothing.
# Usage (Git Bash): bash src/check-sync.sh    Exit code: 0 in sync, 1 differences.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 2
drift=0

report() { echo "$1"; drift=1; }

# The live copy must have LF (a CRLF copy in the home folder is the fault that .gitattributes prevents).
# A clone that was made before .gitattributes can still hold CRLF, so strip CR from the repo copy only.
same_file() { # repo-file live-file
  local why=
  if [ ! -e "$2" ]; then report "MISSING  $2  (from $1)"
  elif ! cmp -s <(tr -d '\r' <"$1") "$2"; then
    # Count with tr: in Git Bash, $'\r' inside $( ) became an empty pattern, and grep hides CR from a file.
    [ "$(tr -cd '\r' <"$2" | wc -c)" -gt 0 ] && why=', live copy has CR bytes'
    report "DIFFERS  $2  (from $1)$why"
  fi
}

# A settings file is a base to merge, so check only that the live file has each shared value.
# Extra live keys are fine: an extension can write its own keys, and an absent plugin flag is off.
# shortcut: the comment strip is a regex, so a string that holds ",}" breaks it; use a real JSONC parser then.
subset() { # repo-json live-json label
  node -e '
    const fs = require("fs");
    const strip = s => s.replace(/^\uFEFF/, "").replace(/"(?:\\.|[^"\\])*"|\/\/.*|\/\*[\s\S]*?\*\//g, m => m[0] === "\"" ? m : "").replace(/,(\s*[}\]])/g, "$1");
    const read = p => JSON.parse(strip(fs.readFileSync(p, "utf8")));
    const missing = [];
    const walk = (want, have, path) => {
      if (Array.isArray(want)) {
        const got = Array.isArray(have) ? have.map(x => JSON.stringify(x)) : [];
        want.filter(x => !got.includes(JSON.stringify(x))).forEach(x => missing.push(path + " lacks " + JSON.stringify(x)));
      } else if (want && typeof want === "object") {
        for (const k in want) walk(want[k], have == null ? have : have[k], path ? path + " > " + k : k);
      } else if (want !== have && !(want === false && have === undefined && path.startsWith("enabledPlugins"))) {
        missing.push(path + " = " + JSON.stringify(have) + ", shared " + JSON.stringify(want));
      }
    };
    walk(read(process.argv[1]), read(process.argv[2]), "");
    missing.forEach(m => console.log(process.argv[3] + "   " + m));
    process.exit(missing.length ? 1 : 0);
  ' "$@"
}

for f in .bashrc .bash_profile .gitconfig .inputrc; do same_file "gitconfig/$f" "$HOME/$f"; done
same_file gitconfig/git-prompt.sh "$HOME/.config/git/git-prompt.sh"
for f in AGENTS.md CLAUDE.md RTK.md skills/verify-at-destination/SKILL.md; do
  same_file "settings-claudecode/$f" "$HOME/.claude/$f"
done

if [ ! -e "$HOME/.claude/settings.json" ]; then
  report "MISSING  $HOME/.claude/settings.json  (from settings-claudecode/settings.json)"
else
  subset settings-claudecode/settings.json "$HOME/.claude/settings.json" CLAUDE || drift=1
fi

for editor in code:Code codium:VSCodium; do
  cli=${editor%:*}
  command -v "$cli" >/dev/null || continue
  live=${APPDATA:-$HOME/.config}/${editor#*:}/User/settings.json
  if [ ! -e "$live" ]; then report "MISSING  $live  (from settings-vscode/settings.json)"
  else subset settings-vscode/settings.json "$live" "$cli settings" || drift=1
  fi
  # A line is "id" for both editors, or "id code" / "id codium" for one.
  want=$(tr -d '\r' <settings-vscode/extensions.txt | sed 's/#.*//' | awk -v cli="$cli" 'NF && ($2 == "" || $2 == cli) {print tolower($1)}')
  have=$("$cli" --list-extensions | tr -d '\r' | tr '[:upper:]' '[:lower:]')
  for id in $(comm -23 <(printf '%s\n' "$want" | sort) <(printf '%s\n' "$have" | sort)); do report "$cli: not installed  $id"; done
  # Extra extensions are information only: a project or an employer can need them.
  for id in $(comm -13 <(printf '%s\n' "$want" | sort) <(printf '%s\n' "$have" | sort)); do echo "$cli: not in the list  $id"; done
  # A key without its extension does nothing, and the settings editor shows it as unknown. The subset check cannot see extra keys.
  for pair in python.analysis.:ms-python.vscode-pylance black-formatter.:ms-python.black-formatter isort.:ms-python.isort tailwindCSS.:bradlc.vscode-tailwindcss; do
    [ -e "$live" ] && grep -qE "^[[:space:]]*\"${pair%:*}" "$live" && ! grep -qx "${pair#*:}" <<<"$have" &&
      report "$cli settings   stale key ${pair%:*}*  (${pair#*:} is not installed)"
  done
done

[ "$drift" = 0 ] && echo "in sync"
exit "$drift"
