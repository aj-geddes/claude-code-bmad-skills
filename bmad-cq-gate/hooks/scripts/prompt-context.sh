#!/usr/bin/env bash
# bmad-cq-gate — UserPromptSubmit / SessionStart
# When Open CQs block the active story and the user is about to code,
# tell Claude to run the CQ decision step FIRST. Silent otherwise.

. "$(dirname "$0")/lib.sh"
[ "${CQ_GATE:-on}" = "off" ] && exit 0
[ -f "$ROOT/.claude/cq-gate.off" ] && exit 0

event="${1:-prompt}"
if [ "$event" = "prompt" ]; then
  # Match ONLY the user's prompt text, never the rest of the hook JSON (paths, ids…)
  prompt=$(cat | json_str prompt | tr '[:upper:]' '[:lower:]' | tr '\n\t' '  ')
  [ -z "$prompt" ] && exit 0
  printf ' %s ' "$prompt" | grep -qE \
    '(^|[^[:alnum:]_])(dev|dev-story|implement|implementation|code|coding|story|stories|build|fix|feature|refactor)([^[:alnum:]_]|$)|làm story|làm tiếp|code tiếp|viết code|sửa code|sửa lỗi|triển khai|bắt đầu (dev|code|làm)|chạy story' \
    || exit 0
fi

cqs=$(blocking_cqs)
[ -z "$cqs" ] && exit 0

echo "CQ gate: before writing any code, resolve these Open CQs with the user (they block the active story):"
printf '%s\n' "$cqs" | awk -F'|' '{ printf "  - %s: %s (stories: %s)\n", $1, $2, $3 }'
echo "Step 1: present each CQ's options + recommendation and ask the user to decide (Provisional/Confirmed + review trigger). Step 2: record via bmad-cq (or the cq-gate skill). Step 3: only then implement. Code edits are blocked until then."
exit 0
