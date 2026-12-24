# Claude Code shared settings

This folder holds the shared copy of the Claude Code user files. The rules for changing them are in the repo-root `AGENTS.md`. This file holds the data behind those rules.

| File here | Deploy to |
| --- | --- |
| `settings.json` | `~/.claude/settings.json` |
| `AGENTS.md`, `RTK.md`, `CLAUDE.md` | `~/.claude/` |
| `skills/` | `~/.claude/skills/` |
| `claude-manager/` | `~/.claude/.claude-manager/` |

## What can beat this folder on one machine

Check these when a shared setting seems to have no effect.

- A Windows user variable. `CLAUDE_CODE_EFFORT_LEVEL` beats `effortLevel` and `modelSettings`. `CLAUDE_CODE_AUTO_COMPACT_WINDOW` beats `/autocompact`, `--autocompact` and `autoCompactWindow`. `CLAUDE_CODE_SUBAGENT_MODEL` sets the model of each subagent that has no model of its own. Check one with `[Environment]::GetEnvironmentVariable("NAME","User")`.
- The `env` block of the live `settings.json`.
- `~/.claude/settings.local.json`. It holds `skillOverrides`.
- User-scope MCP servers in `~/.claude.json`. A user-scope server starts in every project until you switch it off there. List them with `claude mcp list`. Remove one that the machine does not use with `claude mcp remove NAME --scope user`.
- The `--effort` flag beats `modelSettings`. The `claude` alias in `.bashrc` passes `--effort max`, so a terminal session starts at `max`, not at the shared `xhigh`. A settings file cannot hold `max`; only a flag or `CLAUDE_CODE_EFFORT_LEVEL` sets it. To follow the shared level, remove `--effort max` from the alias. Order of precedence: <https://code.claude.com/docs/en/model-config#adjust-effort-level>.

## Check a machine

These checks show bloat that the plugin flags do not show. They came from an audit of one machine, so check yours before you act.

- Plugins with the same `installedAt` time to the millisecond in `~/.claude/plugins/installed_plugins.json` look like one bulk install. Keep the plugins you use.
- A personal skill in `~/.claude/skills` that has the name of a superpowers skill can be an older copy. Compare it with the plugin copy. If they differ, move it out.
- Claude Code lists each file in `~/.claude/commands` as a command. A `README.md` there appears as the command `README`.
- A plugin that adds no skill, agent, command or tool loads nothing. An LSP plugin needs its language server on `PATH`.
- Move unused files to a dated backup folder outside `~/.claude`. Do not delete them.

## Decisions that are settled

Change one with a commit that says why.

- Rule order in `AGENTS.md`: the user request, project instruction files, this file, the output style, then plugin rules and skills (`9ad937a`, `6e22c12`).
- Effort is `xhigh`. No `CLAUDE_CODE_EFFORT_LEVEL` anywhere. The 5.5 models need their own `effortLevel` under `modelSettings` (`5c7aaca`, `85221d9`).
- Eleven plugins are off. They showed no use on one machine (`0dece53`). Turn one on if your machine uses it.
- `frontend-design` and `ralph-loop` are off. The owner marked them unusable on 2026-12-24. This replaces the earlier decision that kept `ralph-loop` on (`a69336f`). Do not turn them on.
- `skill-creator` is off and uninstalled on the VSCodium PC (2026-12-24). It had no call in seven months, and superpowers `writing-skills` covers the job on every machine. A machine with claude.ai skills also has `anthropic-skills:skill-creator`. Turn it on only on a machine that writes skills and has neither.
- `typescript-lsp` is off in the shared file. The VS Code PC has it installed (2026-12-24). A true flag made two machines that leave it out report drift. It needs a language server on `PATH`. The steps are in `src/claudecode-plugins.md`.
- `PONYTAIL_SUBAGENT_MATCHER` limits the ponytail rules to the `general-purpose` and `claude` agents (`a69336f`).
- Every listed model keeps a 1,000,000 auto-compact window. It was kept on purpose with `/autocompact keep all` on 2026-12-07. See "Auto-compact window" below.
- Do not use `rtk find`, `rtk grep`, or `rtk rg`. Read a full commit message with `rtk bypass git log` (`9ad937a`, `6e22c12`, `6443035`).

## RTK test results

Tested on 2026-12-07 against the plain command.

| Command | Result |
| --- | --- |
| `rtk read` | Byte-identical on 7 files, up to 1372 lines. |
| `rtk curl` | Byte-identical on a 137 KB JSON response. It printed values, not a schema. |
| `rtk git diff` | Kept all 71 changed lines of a 6-commit diff. |
| `rtk stat`, `rtk wc` | Same output as the plain command. |
| `rtk git log` | Default format: cuts each commit body and prints `[+N lines omitted]`. A custom `--format` keeps bodies but cuts long lines with `...`. |
| `rtk ls` | Shows up to 50 entries and says how many more. The count was exact (50 + 21 = 71). |
| `rtk find` | Drops folders without a warning. |
| `rtk grep`, `rtk rg` | Strip indentation and cut long lines at both ends. With many matches they show part of the list and say `+N more hidden` (28 lines against 41 in one test). `rtk rg` needs a real `rg` on PATH. |

## Wake a session on a push

Run this script in a Monitor. It speaks only when `origin` has changes that local `main` does not have. Drop `rtk bypass` on a machine without RTK.

```sh
cd /path/to/top-tools || exit 1
remote() { GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never rtk bypass git ls-remote --heads origin 2>/dev/null | awk '{sub("refs/heads/","",$2); print $1" "$2}' | sort; }
# Compare with local main, not with refs/remotes. A background fetch from an editor updates those and hides the push.
applied() { { rtk bypass git rev-parse refs/heads/main | tr -d '\n'; echo " main"; rtk bypass git for-each-ref --format='%(objectname) %(refname:lstrip=3)' refs/remotes/origin | grep -v -e ' HEAD$' -e ' main$'; } | sort; }
alerted=""
while true; do
  r=$(remote)
  if [ -n "$r" ]; then
    cur=$(printf '%s\n' "$r" | cksum)
    if [ "$r" != "$(applied)" ] && [ "$cur" != "$alerted" ]; then
      echo "origin has changes this clone has not applied: $(printf '%s\n' "$r" | awk '{printf "%s@%s ", $2, substr($1,1,7)}')"
      alerted=$cur
    fi
  fi
  sleep 120
done
```

## Auto-compact window

From the Claude Code docs (model config, "Set the auto-compact window"). Checked on 2026-12-07.

- The window is a token count of 100,000 or more. Claude Code caps it at the model's context window.
- Without a saved size, a current 1M model uses `auto`. That is 400K, and compaction runs near 367K tokens.
- With 1,000,000, compaction runs near 967K tokens. Later requests are larger, so a long session costs more.
- A per-model `modelSettings` entry beats the top-level `autoCompactWindow`. `CLAUDE_CODE_AUTO_COMPACT_WINDOW` beats the flag, `/autocompact` and both settings.
- A model that comes out later has no saved size, so it runs on `auto`. Add an entry for each new model id.
- `idleCompaction: false` stops compaction while a session sits idle.

## Open

- Plugin flags differ per machine, but they live in one shared file. Each local flip creates drift. There is no per-machine overlay yet.
