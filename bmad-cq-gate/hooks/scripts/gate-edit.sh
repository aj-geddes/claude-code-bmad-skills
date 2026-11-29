#!/usr/bin/env bash
# bmad-cq-gate — PreToolUse on Edit|Write|MultiEdit|NotebookEdit
# Blocks code edits while Open CQs block the active story. Planning files
# (output folder, docs/, .claude/, *.md) and files outside the project stay
# editable so the CQ can be decided and recorded.
# Disable per project: .claude/cq-gate.off  (or env CQ_GATE=off)

. "$(dirname "$0")/lib.sh"
[ "${CQ_GATE:-on}" = "off" ] && exit 0
[ -f "$ROOT/.claude/cq-gate.off" ] && exit 0

input=$(cat)
path=$(printf '%s' "$input" | json_str file_path)
[ -z "$path" ] && path=$(printf '%s' "$input" | json_str notebook_path)
[ -z "$path" ] && exit 0

in_project "$path" || exit 0
is_planning "$path" && exit 0

cqs=$(blocking_cqs)
[ -z "$cqs" ] && exit 0

{
  echo "bmad-cq-gate: code edit blocked — Open CQs must be decided before coding:"
  printf '%s\n' "$cqs" | awk -F'|' '{ printf "  - %s: %s (stories: %s)\n", $1, $2, $3 }'
  echo "Do this now: for each CQ, show the options + recommendation from the CQ log and ASK the user"
  echo "to decide (AskUserQuestion if available): choice, Provisional or Confirmed, review trigger."
  echo "Never decide for the user. Record it with the bmad-cq workflow (status, decision-log, story"
  echo "citations), then retry this edit. Mark code that depends on a Provisional CQ with \`CQ-NNN provisional\`."
} >&2
exit 2
