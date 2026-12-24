---
name: verify-at-destination
description: Use when something exists to deliver an effect somewhere else (a hook, webhook, CI or publish step, scheduled job, export, notification, MCP server, permission rule, or an instruction file such as CLAUDE.md or a skill) and you need to know it really arrives, not just that it runs. Triggers - "is it actually working", "does it reach", "ran fine by hand but nothing happens", "tests pass but", "prove the fix", "verify end to end", "nothing shows up", or you are about to say it works because the config or output looks right. Not for launching an app (use run).
version: 1.0.0
---

# Verify at the destination

A piece can run, pass its checks and still deliver nothing. The checks read the **source**: what the script prints, what the config says, the exit code, "it worked by hand". Nobody read the **destination**: the place where the consumer actually gets the result. This skill tests the destination.

Method adapted from the article "O relógio que nunca chegou" (Lucas Gertel, 2026-10-16), then hardened on real repos.

## 1. Name the destination

Write one line: where does the consumer read the result?

- the model's context (session transcript, the request actually sent)
- the receiver's log, the e-mail that arrived, the page the site serves
- the response of the running server, the artifact the CI produced

If you cannot write the line, stop. An unnamed destination is the first finding, not a pass.

## 2. Plant a marker

Make a unique string (`MARKER-TEST-A`) travel the real path, the way production runs it. Running the piece by hand does not count.

## 3. Search the destination

Search with something you already proved on a known positive. Found: it arrives. Not found: either the piece fails or your search is blind (wrong place, wrong entry type, filtered output). Find out which before you conclude anything.

## 4. Get a failing baseline and a control

- A "before" that already passes proves nothing. Make the broken state reproduce (remove the config, scrub the PATH entry, use the runtime without the library), then show the fix flips it.
- Add a control that must NOT arrive (a folder nobody touched, a file never read). If the control shows up, the test is wrong.
- To blame a cause, change one thing in a copy and rerun. The failure must appear and disappear with it.

## 5. Count

Runs at the source vs arrivals at the destination, same selection. Give both numbers.

## 6. Sweep the siblings

List the other pieces built the same way and run the same test on each. Say how many you swept. "Only one is broken" needs the sweep.

## 7. Prove the fix the same way

Fresh start: new session, clean snapshot, new process. Same marker. The destination shows it. Then measure the cost of the fix (time per run, tokens per session), median of several runs.

## Rules

- A cheap check that passes can lie. `gradlew help` passed on a JDK where `compileJava` failed. Run the real command.
- Do not dump secrets to read a result. Count marker lines or print status only, and filter noisy output (a build may print the whole environment).
- Do not test against shared systems. Use dead-end hosts, strip credentials, bind to 127.0.0.1, and work in a throwaway copy (`git archive` or a file snapshot) so you do not block or disturb the user's working tree.
- Clean up: kill the whole process tree, confirm the port is closed, delete temp files, and remove any probe session you created. Attribute before deleting: match IDs, timestamps and the first prompt, because other sessions in the same project folder may be the user's.
- If an earlier claim of yours fails the test, say so plainly and fix the docs.
- Say what you could not test and why. "Untested: no Docker, no DB" beats "should work".
- Limit: this only works where someone wrote down the destination.

## Recipes: how to read the destination

- **Instruction or config files for an AI session:** start a fresh headless session (`command claude -p`, tools restricted, MCP off), ask it to quote a unique line, then read its events (`--output-format stream-json --verbose --no-session-persistence` leaves no session in the history, only an empty `session-env` folder) or its transcript. A root CLAUDE.md arrives as an `instructions` attachment. A nested one arrives as `nested_memory` only after a file in its folder is read, so rules that must always apply belong in the root file.
- **Skills:** in a fresh session read the `system/init` event for the skill list and the `Skill` tool calls for triggers. Run prompts that must trigger it and near-miss prompts that must not (this skill: 3 of 3 and 0 of 3).
- **Hooks:** read what the hook emits and where it lands in the transcript. Time 10 runs and take the median. Compare foreground and background: the source article says plain text from a background hook is dropped, so verify that on your version.
- **Permission or auto-mode rules:** in a fresh session, count first-try blocks against commands run, before and after the change.
- **HTTP routes:** request a listed and an unlisted path on the running server and compare the bodies, not only the status.
- **Build or CI:** run the exact CI command in a snapshot, read the test XML for counts, check that the artifact exists.
- **Servers:** start, probe over HTTP, kill the tree, confirm the port is closed. On Windows: `taskkill /PID <pid> /T /F`.
- **Jira or Confluence text you wrote:** the destination is the rendered page. Read it back with `expand=renderedFields` and look at the HTML. The create response echoes your own markup and looks fine while the page shows literal `{{ }}` or `&#33;`. Also read back links (direction), attachments (count) and custom fields.
- **Tool path allowlists:** a tool that uploads or reads files may only see one directory (the Atlassian MCP: the repo). Stage the file inside it, then delete the staging folder and confirm `git status` is clean.

## Report

Destination, marker, failing baseline, result, counts (runs vs arrivals), siblings swept, cost, not tested.
