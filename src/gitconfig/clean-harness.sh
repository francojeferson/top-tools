#!/usr/bin/env bash
# Lists the leftover state of AI coding agents. Dry run by default; -f deletes, asking per category;
# undo puts back the restore point that -f saved first.
# Usage: clean-harness.sh [--home DIR] [-f [-y] | undo]
# Needs GNU find (-printf) and GNU tar (--skip-old-files): Git Bash and Linux. On macOS install GNU findutils (or every size shows 0) and gnu-tar.
shopt -s nullglob   # a glob with no match expands to nothing, never to the literal pattern: undo and agent_running rely on it
H=$HOME
RESTORE=.clean-harness/restore   # relative to $H; holds one <date>-<pid>.tar per -f run

# Never matched by any pattern below (test-clean-harness.sh checks it).
PROTECTED=(.claude/settings.json .claude/CLAUDE.md .claude/skills .claude/plugins
  .codex/auth.json .codex/config.toml .codex/AGENTS.md .local/share/opencode/auth.json)

# process name|label: an agent that is open blocks every deletion
TOOLS=("claude|Claude Code" "codex|Codex" "opencode|OpenCode")

# id|label|way back (1 = the restore point holds it)|space-separated globs under $H (a glob that hits a folder counts every file inside)
CATS=(
  "sessions|sessões do Claude Code|1|.claude/projects/*/*.jsonl .claude/projects/*/[0-9a-f][0-9a-f]??????-????-????-????-????????????"   # the 2nd: session folders (subagents/, tool-results/)
  "memories|memórias do Claude Code|1|.claude/projects/*/memory .claude/agent-memory"
  "history|histórico de prompts do Claude Code|0|.claude/history.jsonl"
  "caches|caches do Claude Code|0|.claude/cache .claude/debug .claude/paste-cache .claude/shell-snapshots .claude/telemetry"
  "harness-caches|caches de Codex e OpenCode|0|.codex/cache .codex/log .codex/tmp .codex/shell_snapshots .local/share/opencode/log .local/share/opencode/snapshot"
  "opencode|sessões do OpenCode|0|"   # no globs: the sessions are in a database, so oc_ids lists them and remove asks the CLI
)

die() { echo "clean-harness: $*" >&2; exit 2; }

# hits <id>: set HITS to the paths one category matched (cwd must be $H)
hits() {
  local row id globs p; HITS=()
  for row in "${CATS[@]}"; do
    IFS='|' read -r id _ _ globs <<< "$row"
    [[ $id == "$1" ]] || continue
    # unquoted on purpose: split the patterns, then glob them; nullglob keeps a missing literal path, so test it
    for p in $globs; do [[ -e $p ]] && HITS+=("$p"); done
  done
}

# matches <id> [find args]: find the files of one category
matches() { hits "$1"; (( ${#HITS[@]} )) && find "${HITS[@]}" -type f "${@:2}"; }

# oc_ids: print the id of each OpenCode session. Only for the real $HOME, because the CLI cannot be pointed at another one.
# Only ids shaped like ses_<letters and digits> pass. A failed or garbled answer means no sessions, never a deletion.
oc_ids() {
  local out
  [[ $H == "$HOME" ]] && command -v opencode >/dev/null || return 0
  out=$(opencode --pure db --format json 'SELECT s.id FROM session AS s LEFT JOIN session AS parent ON parent.id = s.parent_id WHERE s.parent_id IS NULL OR parent.id IS NULL') &&
    [[ $out == *\[* ]] || { echo "aviso: opencode db falhou; ignorei as sessões do OpenCode" >&2; return 1; }   # remove must not claim a deletion
  grep -oE '"id": *"ses_[A-Za-z0-9]+"' <<< "$out" | grep -oE 'ses_[A-Za-z0-9]+' || true   # no id is not a failure
}

# count_size <id>: print "<files> <bytes>" (OpenCode: sessions, size unknown)
count_size() {
  if [[ $1 == opencode ]]; then echo "$(oc_ids | wc -l) 0"; return; fi
  matches "$1" -printf '%s\n' | awk '{n++; b+=$1} END{printf "%d %.0f\n", n, b}'
}

# remove <id>: delete one category; OpenCode sessions go through its CLI, never rm
remove() {
  local s ids rc=0
  if [[ $1 == opencode ]]; then
    ids=$(oc_ids) || return 1   # the list is asked again here, and that call can fail
    for s in $ids; do opencode --pure session delete "$s" >/dev/null || rc=1; done   # try every session, report once
    return $rc
  fi
  hits "$1"; rm -rf -- "${HITS[@]}"
}

human() {
  if (( $1 < 1048576 )); then echo "$(($1 / 1024)) KiB"; return; fi
  local t=$(($1 * 10 / 1048576)); echo "$((t / 10)).$((t % 10)) MiB"
}

# is_up <name>: is a process with this name running? CH_PROCESSES (space-separated) replaces the check, for tests
# tasklist gets -FI, not //FI: MSYS_NO_PATHCONV=1 leaves //FI as it is and tasklist then fails. A tasklist that fails means open, never closed.
is_up() {
  local out
  if [[ ${CH_PROCESSES+x} ]]; then [[ " $CH_PROCESSES " == *" $1 "* ]]
  elif command -v tasklist >/dev/null; then out=$(tasklist -FI "IMAGENAME eq $1.exe" -NH) || return 0; grep -qi "$1\.exe" <<< "$out"
  else pgrep -x "$1" >/dev/null; fi
}

# pid_alive <pid>: a Windows pid is not a Bash pid, so ask tasklist; pids get reused, so the image must be Claude Code's
pid_alive() {
  local out
  if command -v tasklist >/dev/null; then out=$(tasklist -FI "PID eq $1" -NH -FO CSV) || return 0; grep -qiE '^"(claude|node)\.exe"' <<< "$out"
  else kill -0 "$1" 2>/dev/null; fi
}

# agent_running: print the label of an open agent and return 0, else return 1 (cwd must be $H)
agent_running() {
  local row name label f pid
  for row in "${TOOLS[@]}"; do
    IFS='|' read -r name label <<< "$row"
    is_up "$name" && { echo "$label"; return 0; }
  done
  # Claude Code may run as node.exe, so also trust the pid in its session files
  for f in .claude/sessions/*.json; do
    for pid in $(sed -n 's/.*"pid": *\([0-9][0-9]*\).*/\1/p' "$f"); do
      pid_alive "$pid" && { echo "Claude Code"; return 0; }
    done
  done
  return 1
}

# refuse_if_open: exit 1 while an agent is open; exit 2 when nothing can tell (cwd must be $H)
refuse_if_open() {
  local tool
  [[ ${CH_PROCESSES+x} ]] || command -v tasklist >/dev/null || command -v pgrep >/dev/null ||
    die "não achei tasklist nem pgrep: não sei se um agente está aberto"   # not in agent_running: die there would only leave a subshell
  if tool=$(agent_running); then echo "recusado: $tool está aberto. Feche e tente de novo." >&2; exit 1; fi
}

look() {
  local row id label n b total=0
  for row in "${CATS[@]}"; do
    IFS='|' read -r id label _ <<< "$row"
    read -r n b <<< "$(count_size "$id")"
    printf '%s%*s %4d arquivos  %s\n' "$label" $((38 - ${#label})) '' "$n" "$(human "$b")"
    total=$((total + n))
  done
  if (( total )); then echo 'Nada foi apagado. Use -f para limpar.'; else echo "nada encontrado em $H"; fi
}

# clean: ask per category (-y skips the questions), save a restore point, then delete what was approved
clean() {
  local row id label back n b way ans rp rc=0 todo=() saving=0
  refuse_if_open
  # every question comes first: the restore point must exist before the first deletion
  for row in "${CATS[@]}"; do
    IFS='|' read -r id label back _ <<< "$row"
    read -r n b <<< "$(count_size "$id")"
    (( n )) || continue
    way='[SEM VOLTA]'; (( back )) && way='[com volta]'
    if (( ! yes )); then
      printf 'Apagar %s (%d arquivos, %s) %s? [s/N] ' "$label" "$n" "$(human "$b")" "$way"
      read -r ans || ans=n
      [[ $ans == [sS] ]] || continue
    fi
    todo+=("$row|$n|$b"); (( back )) && saving=1
  done
  (( ${#todo[@]} )) || { echo 'nada para apagar'; return 0; }
  if (( saving )); then
    rp=$RESTORE/$(date +%Y%m%d-%H%M%S)-$$.tar   # the pid keeps two runs in the same second apart
    # written as .part and renamed at the end: an interrupted run leaves no truncated .tar for undo to pick
    mkdir -p "$RESTORE" && for row in "${todo[@]}"; do
      IFS='|' read -r id _ back _ <<< "$row"
      (( back )) && { hits "$id"; printf '%s\0' "${HITS[@]}"; }   # the paths rm -rf removes, not only their files: tar recurses
    done | tar --null -T - -cf "$rp.part" && mv -- "$rp.part" "$rp" ||
      { rm -f -- "$rp.part"; echo "falhou ao criar o ponto de restauração; nada foi apagado" >&2; exit 1; }
    echo "ponto de restauração: $H/$rp"
  fi
  for row in "${todo[@]}"; do
    IFS='|' read -r id label _ _ n b <<< "$row"
    if remove "$id"; then echo "apagado: $label ($n arquivos, $(human "$b"))"
    else echo "falhou ao apagar: $label" >&2; rc=1; fi   # keep going: the other categories may still work
  done
  (( saving )) && echo "Dica: o ponto guarda cópia das sessões, que podem ter segredos. Apague com rm -rf \"$H/.clean-harness\" quando não precisar mais."
  return $rc
}

# undo: put the newest restore point back into $H; a file that already exists is kept, so newer work is never overwritten
undo() {
  local pts=("$RESTORE"/*.tar)   # names start with the date, so the last one is the newest
  refuse_if_open
  (( ${#pts[@]} )) || { echo 'nenhum ponto de restauração' >&2; exit 1; }
  tar -xf "${pts[-1]}" --skip-old-files || { echo "falhou ao restaurar: $H/${pts[-1]}" >&2; exit 1; }
  echo "restaurado: $H/${pts[-1]}"
}

[[ ${BASH_SOURCE[0]} == "$0" ]] || return 0   # sourced by the tests: stop after the definitions
mode=look yes=0   # mode is the name of the function to run
while (( $# )); do
  case $1 in
    --home) (( $# >= 2 )) || die "--home exige uma pasta"; H=$2; shift 2 ;;
    -f) [[ $mode == undo ]] && die "-f e undo não combinam"; mode=clean; shift ;;
    -y) yes=1; shift ;;
    undo) [[ $mode == clean ]] && die "-f e undo não combinam"; mode=undo; shift ;;
    *) die "opção desconhecida: $1 (uso: clean-harness.sh [--home DIR] [-f [-y] | undo])" ;;
  esac
done
cd -- "$H" 2>/dev/null || die "pasta não existe: $H"; H=$PWD
"$mode"
