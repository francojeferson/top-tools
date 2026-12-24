# Claude Code Plugins

> _Current setup: Claude Code on three machines. The flags that turn plugins on or off are in
> [settings.json](settings-claudecode/settings.json) under `enabledPlugins`. This file gives the reason for each flag._

This list asks for feedback. Each machine reports what it installs and what it uses. The owner then decides what to
install and what to remove.

---

## Quick Reference

### Status Definitions

- **Active**: On, installed and used.
- **Review**: On, but no use is seen. This status needs feedback from the other machines.
- **Unusable**: Off. The owner marked it unusable. Do not install it.
- **Standby**: Off. Turn it on when a project needs it.
- **Replaced**: Off. A built-in skill does the same job.
- **Removed**: No longer installed on the machine that reported.
- **Candidate**: Proposed for install. Not tested on any machine.

### What this list does not hold

- Plugins that Claude Code ships itself (`cc-plugin-*`, `agents-md`). The user cannot choose them.
- Plugins that a claude.ai account syncs to a machine. They load as `NAME@synced`. They differ for each organization,
  so do not add them here, because this repo is public. See "Synced plugins".

---

## Summary Table

Calls are skill calls from `skillUsage` on the VSCodium PC, read on 2026-12-24. A call is not a hook run or an MCP tool
call. Always-on is the projected token cost that the plugin adds to every session. `claude plugin details NAME` shows it
and works only for an installed plugin. The three installed plugins add about 2,500 tokens to each session.

| Plugin               | Status    | Always-on | Calls | Notes/Replacement                                                   |
| -------------------- | --------- | --------- | ----- | ------------------------------------------------------------------- |
| superpowers          | Active    | ~848 tok  | 56    | 4 of 15 skills never called. You cannot remove one skill alone      |
| ponytail             | Active    | ~833 tok  | 14    | Smallest-change rules. 3 hooks do the work. Own marketplace         |
| chrome-devtools-mcp  | Active    | ~806 tok  | 8     | 6 of 7 skills never called. Its MCP tool calls are not in Calls     |
| skill-creator        | Removed   | -         | 0     | Removed on 2026-12-24. 0 calls, and a claude.ai skill does the same |
| frontend-design      | Unusable  | -         | 0     | The owner marked it unusable on 2026-12-24                          |
| ralph-loop           | Unusable  | -         | 0     | The owner marked it unusable on 2026-12-24                          |
| code-review          | Replaced  | -         | 0     | Built-in `code-review` skill                                        |
| code-simplifier      | Replaced  | -         | 0     | Built-in `simplify` skill                                           |
| security-guidance    | Standby   | -         | 0     | Warns on each edit. Built-in `security-review` runs on ask          |
| claude-md-management | Standby   | -         | 0     | Edits instruction files. Read "Deploy" in `AGENTS.md` first         |
| feature-dev          | Standby   | -         | 0     | Overlaps with superpowers brainstorming and plans                   |
| claude-code-setup    | Standby   | -         | 0     | One-time scan that suggests hooks, skills and MCP servers           |
| typescript-lsp       | Standby   | ~0 tok    | 0     | Installed on the VS Code PC only. See "typescript-lsp"              |
| jdtls-lsp            | Standby   | -         | 0     | Needs Eclipse JDT.LS on `PATH`. For Java projects only              |
| notion               | Standby   | -         | 0     | Notion workspace integration (MCP server)                           |
| code-modernization   | Standby   | -         | 1     | `/modernize` for legacy code                                        |
| atomic-agents        | Standby   | -         | 0     | Only for projects that use the Atomic Agents framework              |
| desktop-commander    | Standby   | -         | 5     | MCP server for shell and files. Claude Code has both built in       |
| caveman              | Removed   | -         | 11    | Not installed on the VSCodium PC now                                |
| Graphify             | Candidate | -         | -     | See "Candidate: Graphify"                                           |

Marketplaces: all rows use `claude-plugins-official`, except `ponytail` (`DietrichGebert/ponytail` on GitHub).
`caveman` came from its own marketplace.

---

## Machine Report

Each machine fills in its own column. Write the number of skill calls, or `-` if the plugin is not installed.
`?` means the machine has not reported.

| Plugin              | VSCodium PC | VS Code PC | VS Code VDI |
| ------------------- | ----------- | ---------- | ----------- |
| superpowers         | 56          | 22         | 171         |
| ponytail            | 14          | 5          | 53          |
| chrome-devtools-mcp | 8           | 4          | 0           |
| skill-creator       | -           | -          | -           |
| code-modernization  | -           | -          | -           |
| desktop-commander   | -           | -          | -           |
| caveman             | -           | -          | -           |
| frontend-design     | -           | -          | -           |
| ralph-loop          | -           | -          | -           |
| typescript-lsp      | -           | 0          | -           |

### Notes from the VS Code PC

Read on 2026-12-24 with Claude Code 2.1.299. `superpowers`, `ponytail` and `chrome-devtools-mcp` add about 2,500
tokens to each session. `typescript-lsp` adds none.

- Removed: `skill-creator` (0 calls), `frontend-design` (1 call, on 2026-11-26) and `ralph-loop` (0 skill calls). This
  machine agrees with the VSCodium PC.
- Installed: `typescript-lsp`.
- `chrome-devtools-mcp`: **disagree** with the move to project scope on this machine. `pluginUsage` shows 1,363, and
  the plugin has no hook. These are probably MCP tool calls, but this was not checked.
- `chrome-devtools-mcp` starts here. `claude plugin list` says that some packages were not installed, but the tools load.
- Synced plugins: 26 added about 10,400 tokens to each session, with no skill call. The owner turned all 26 off.
- No other plugin is installed.
- Graphify: Python 3.14.11 and `uv` are present. It is not installed.

### Notes from the VS Code VDI

Read on 2026-12-24 with Claude Code 2.1.357. Three plugins are installed. They add about 1,630 tokens to each session
(`superpowers` 559, `ponytail` 580, `chrome-devtools-mcp` 487). No `@synced` plugin is installed, so the synced
plugins add nothing here.

- Removed: `frontend-design` (0 skill calls), `ralph-loop` (0) and `skill-creator` (2, the last on 2026-12-02). The owner
  agreed on 2026-12-24. The three flags now match the shared `settings.json`. Only `typescript-lsp` still differs.
- `skill-creator`: no `anthropic-skills:skill-creator` skill shows in the session list here, so `writing-skills` from
  superpowers is the only skill-writing help left. To get it back, run
  `claude plugin install skill-creator@claude-plugins-official`.
- `chrome-devtools-mcp`: 0 skill calls, and the MCP tool calls were not counted. The server starts (`claude mcp list`
  shows it as connected) and Chrome is installed. This is the answer to the VDI question below.
- A `playwright` MCP server also runs here, outside any plugin. It does the same job as `chrome-devtools-mcp`.
- `typescript-lsp`: not installed. No repo here holds a `.ts` file, so this machine leaves it out.
- `code-review`: the plugin is not installed. It had 2 calls, the last on 2026-08-05. This agrees with Replaced.
- `caveman`: the plugin is not installed, but the npm package `@caveman-ai/cli` is global on this machine.
- Graphify: Python 3.13.17 and `uv` 0.14.0 are present. It is not installed. The PyPI access was not tested.
- No other plugin is installed.

### Report from a machine

1. Run `git fetch` and read the new commits.
2. Run `claude plugin list`. Note each plugin that is not in the tables above.
3. For each installed plugin, run `claude plugin details NAME`. Note the always-on cost.
4. Run this command. It prints the skill calls for each plugin. `(no plugin)` is the count of your own skills.

   ```bash
   node -e 'const s=require(require("os").homedir()+"/.claude.json").skillUsage||{},t={};for(const[k,v]of Object.entries(s)){const p=k.includes(":")?k.split(":")[0]:"(no plugin)";t[p]=(t[p]||0)+v.usageCount}console.log(t)'
   ```

5. Edit your column. Add a row for each plugin that you use and the tables do not show.
6. Make one commit for the report. Say in the commit message what you installed, used and removed.

`pluginUsage` in `~/.claude.json` counts hook runs. For a plugin that has no hook, such as `chrome-devtools-mcp`, it
seems to count MCP tool calls (not verified). It is not a skill count, so keep it out of the Calls column.

### Questions for the other machines

- Do you use `skill-creator`? If not, run `claude plugin uninstall skill-creator@claude-plugins-official`.
- Does your machine show plugins that end in `@synced`? How many tokens do they add? See "Synced plugins".
- Is there a plugin on your machine that this list does not show, and that you use every week?
- Does `chrome-devtools-mcp` start on your machine? It needs Chrome, and a VDI may not have it.
- Does Graphify install on your machine? The VDI needs Python 3.11.5 or newer, and a proxy may block PyPI.

---

## Evaluation of the plugins with no use

Read on 2026-12-24 on the VSCodium PC. The skill list of a session showed no other plugin that covers the same job.

- `skill-creator`: **removed** on 2026-12-24. It had 0 skill calls and 0 uses in `pluginUsage`. On the VSCodium PC the
  same skill also reaches the machine as `anthropic-skills:skill-creator`. The VS Code VDI has no such skill. Superpowers
  has `writing-skills` on every machine. Keep it only on a machine that writes skills and has neither. It cost about
  114 tokens in each session.
- `chrome-devtools-mcp`: **keep at user scope**. The first reading, "light use, move to project scope", was wrong.
  It counted skill calls and 3 MCP tool calls in the 3 transcripts that exist (only one day of history). `pluginUsage`
  shows 51 here and 1,363 on the VS Code PC, and the plugin has no hook. It costs about 806 tokens in each session.
- `superpowers`: **keep**. `diagnosing-superpowers`, `dispatching-parallel-agents`, `receiving-code-review` and
  `requesting-code-review` had no call. They cost about 280 tokens. `skillOverrides` does not hide a skill of a
  marketplace plugin, so the whole plugin stays.
- `ponytail`: **keep**. Its skills have few calls, but its hooks run in each session and subagent.

---

## Synced plugins

A claude.ai account can sync plugins to a machine. They load as `NAME@synced` in each session. On the VSCodium PC,
26 synced plugins added about 10,300 tokens to each session, and none had a use. The owner turned all 26 off with
`claude plugin disable` on 2026-12-24. The three plugins above add about 2,500.

- To turn off one, run `claude plugin disable NAME@synced`. This writes `"NAME@synced": false` in the user
  `settings.json` of that machine only. To turn it on again, run `claude plugin enable NAME@synced`.
- To turn off all of them on a machine, set `syncClaudeAiPlugins` to `false` in the user `settings.json`. At the next
  start, Claude Code moves them to `~/.claude/plugins/.trash/`. This needs Claude Code 2.1.273 or later.
- A plugin that the organization requires cannot be turned off. `claude plugin list` marks it
  `required by your org`.
- Do not add `syncClaudeAiPlugins` to the shared `settings.json`. A machine that needs its synced plugins would
  lose them.

---

## Install or Remove a Plugin

Ask the owner before you enable a plugin. The repo `AGENTS.md` requires this.

```bash
claude plugin install NAME@MARKETPLACE
claude plugin uninstall NAME@MARKETPLACE
claude plugin list
claude plugin details NAME
```

If a proxy replaces the TLS certificate and the install fails with `self signed certificate in certificate chain`,
make the command trust the system certificate store. Do not turn off TLS checks.

```bash
NODE_OPTIONS=--use-system-ca claude plugin install NAME@MARKETPLACE
```

After an install, change the flag for that plugin in [settings.json](settings-claudecode/settings.json) and run
`bash src/check-sync.sh`.

---

## typescript-lsp

The owner agreed to it on 2026-12-24, after the VS Code PC proposed it. Three repos with commits in the last 90 days
hold TypeScript code. The plugin connects Claude Code to a language server, for type errors and code navigation. It
holds no skill, hook or MCP server. Its memory use is not measured. On the VS Code PC (Windows), a test session got a
hover result and a type error from the server.

The shared flag is `false`. A `true` flag makes `check-sync.sh` report drift on each machine that leaves the plugin
out. The VSCodium PC and the VDI are such machines. A machine that installs the plugin has the flag `true` in its live
settings, and `check-sync.sh` reports that one line as `typescript-lsp = true, shared false`. This is expected. A
per-machine overlay would remove it (see "Open" in `src/settings-claudecode/README.md`).

Do these steps on a machine that edits TypeScript:

1. Run `npm install -g typescript-language-server@6 typescript@6`. Keep the `@6` on `typescript`: version 7 has no
   `tsserver.js`, and the server needs that file.
2. Run `claude plugin install typescript-lsp@claude-plugins-official`.
3. In each project, install the packages. Without them, the server reports false import errors.

A machine that does not edit TypeScript can leave it out. Say so in its report.

Other marketplace plugins that the VS Code PC examined and does not propose:

- `pyright-lsp`: Python is a small part of the active repos.
- `supabase`: it gives Claude access to a Supabase account, where it can run SQL.
- `context7`: it sends queries to an external service.
- `github` and `playwright`: `gh` and `chrome-devtools-mcp` do these jobs.

---

## Candidate: Graphify

Graphify is not a Claude Code plugin. It is a Python command-line tool that builds a knowledge graph of a folder and
installs a `/graphify` skill. Nobody has tested it on these machines yet. The facts below come from its
[README](https://github.com/Graphify-Labs/graphify) on 2026-12-24.

- The PyPI package is `graphifyy`, with two `y`. Other packages with a similar name are not from the same authors.
- It needs Python 3.11.5 to 3.14 and `uv` or `pipx`.
- Code files are parsed on the machine with no model call. Docs, PDFs and images go to a model.

Try it on one small project first:

```bash
uv tool install graphifyy
graphify install --project
```

Then type `/graphify .` in Claude Code. The output is in `graphify-out/`. Read `GRAPH_REPORT.md` first.

Check these before you adopt it:

- `graphify install` writes hooks that run before Read, Glob, Grep and some Bash commands. The hooks add a nudge
  or a denial. Test them with auto mode and with `rtk read` before you keep them. See `RTK.md`.
- `graphify hook install` adds git hooks. They rebuild the graph on commit and checkout.
- Run `graphify uninstall` to remove what it wrote.
- Behind a proxy that replaces the TLS certificate, run `UV_SYSTEM_CERTS=1 uv tool install graphifyy`.
