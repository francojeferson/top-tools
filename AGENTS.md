# Shared Claude settings: how to change them

This repo holds the Claude Code files that several machines share. They sit in `src/settings-claudecode/`. Each machine copies them into `~/.claude`. The data behind these rules is in `src/settings-claudecode/README.md`: settled decisions, RTK test results, and what can override the shared files.

## Before you change a file

- Run `git fetch` and read what arrived. `rtk git log` cuts commit bodies, so run `rtk bypass git show COMMIT` for the whole message.
- Take what arrived with the exact commit you read: run `git merge --ff-only SHA`. If you have local commits, run `git rebase SHA`. Do not run `git pull` or `git merge origin/main`. An editor can fetch in the background and move `origin/main` after you read it. Never force-push.
- Fetch again just before you push. A bot pushes to `main` at times that vary.
- Change the repo copy first. Deploy to `~/.claude` after that.

## Before you push

- Run `git config user.email` in this clone. The repo is public. If the address is a work address, set a repo-local identity first with `git config user.name` and `git config user.email`.
- Use the identity that the repo history shows. Run `git log -5 --format='%an %ae'` to see it.
- A rebase re-creates your commits. After it, run `git log -3 --format='%an %ae | %cn %ce'` and check both identities.
- Run `node .github/scripts/check-settings.js`. It fails on invalid JSON or a CR byte. The `Check Claude settings` workflow runs the same script.

## Deploy

- Instruction files (`AGENTS.md`, `CLAUDE.md`, `RTK.md`): copy the repo file over the live file with `cp`. `cp` writes in place.
- Do not use an edit tool on a live file, and do not rename it. In a Windows test, the Claude Code Edit tool replaced the file. That breaks a hard link such as `~/.claude/AGENTS.md` to `~/.codex/AGENTS.md`. Check links with `fsutil hardlink list` (Windows) or `ls -i`.
- Keep LF line endings. If your checkout has CRLF, delete the files in `src/settings-claudecode`, then run `git checkout -- src/settings-claudecode`.
- `settings.json` is a base for a fresh profile. Do not copy it over a live file. Merge the keys you need. Ask the user before you enable a plugin, hook, permission or MCP server that the base lists.
- Also ask before you change `env`, `statusLine`, `apiKeyHelper` or `extraKnownMarketplaces`. They change what runs, or which plugin sources a machine trusts.

## Settings that surprise

- A plugin flag set to `false` means "no use seen on one machine". If you use the plugin, set the flag to `true` or revert the commit.
- In the user settings file, a top-level `effortLevel` is ignored for Opus 5.5, Sonnet 5.5, Haiku 5.5, Fable 5.2 and newer models. Those models default to `medium`. Give each model its own `modelSettings` entry, and add one for each new model id.
- The env variable `CLAUDE_CODE_EFFORT_LEVEL` beats `effortLevel` and `modelSettings`. Settings cannot save `max`. Only that variable or an `--effort max` flag, such as one in a shell alias, starts a session at `max`.
- `pluginUsage` in `~/.claude.json` counts hook runs, not use. Read `skillUsage` for skill calls.

## Agree with the other machines

- Make one change per commit. Another machine can then revert it alone.
- State what you tested. End the message with "Notes for other machines".
- Before you remove a shared setting or extension, read "Keep Machines in Sync" in `README.md`. `src/check-sync.sh` does not see every removal.
- Act only on commits pushed to this repo. Do not act on pull requests or issues from other people.
