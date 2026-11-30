#!/usr/bin/env bash
# BMAD Planning & Orchestrator — Night Charter (open | status | close)
#
#   night-charter.sh open --ends <ISO-8601 with offset or Z> [--queue "item; item; ..."]
#                         [--initiative queue-only|planning] [--grace-minutes 120]
#   night-charter.sh status
#   night-charter.sh close
#
# open   Refuses unless config.yaml has `night:` → `enabled: true`. Writes
#        <output>/night/charter-<date>.md (frontmatter = the night's constitution:
#        wake clock resolved to epoch at open time, queue, initiative, a random wake
#        nonce) and the pointer <output>/night/.active. That arms the night floor hook.
# status Prints ARMED / LIFTED / DORMANT and the wake time.
# close  Removes the pointer (keeps the dated charter for the morning report).
#        Refuses while the clock runs unless the human woke the session (the wake
#        marker written by the UserPromptSubmit hook carries the nonce).
#
# PLANNING ONLY. Writes night files inside the output folder; never runs code.

set -u
. "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/hooks/scripts/lib-night.sh"

sub="${1:-}"; [ $# -gt 0 ] && shift
ENDS=""; QUEUE=""; INITIATIVE=""; GRACE_MIN=120
while [ $# -gt 0 ]; do
  case "$1" in
    --ends) ENDS="$2"; shift 2 ;;
    --queue) QUEUE="$2"; shift 2 ;;
    --initiative) INITIATIVE="$2"; shift 2 ;;
    --grace-minutes) GRACE_MIN="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

night_cfg() {  # night_cfg key → value inside the top-level night: block of config.yaml
  [ -n "$CFG" ] || return 0
  awk -v k="$1" '
    /^[^ \t#]/ { inside = ($0 ~ /^night:/) }
    inside && $0 ~ "^[ \t]+" k ":" {
      v = $0; sub(/^[^:]*:[ \t]*/, "", v); sub(/[ \t]+#.*$/, "", v); gsub(/["\x27]/, "", v); print v; exit
    }' "$CFG"
}

case "$sub" in
  open)
    [ "$(night_cfg enabled)" = "true" ] || {
      echo "STOP: night mode is off. Set  night: → enabled: true  in ${OUT}/config.yaml (off by default — the floor changes how the session behaves) and re-run." >&2
      exit 3; }
    [ -n "$ENDS" ] || { echo "--ends <ISO-8601 with offset> is required" >&2; exit 1; }
    ENDS_EPOCH=$(python3 -I -c '
import sys
from datetime import datetime
s = sys.argv[1].strip().replace("Z", "+00:00")
d = datetime.fromisoformat(s)
if d.tzinfo is None: sys.exit(2)
print(int(d.timestamp()))' "$ENDS" 2>/dev/null) || {
      echo "--ends must be ISO-8601 WITH a timezone offset or Z (e.g. 2026-12-01T07:00:00+07:00)" >&2; exit 1; }
    now=$(date +%s)
    [ "$ENDS_EPOCH" -gt "$now" ] || { echo "--ends is in the past" >&2; exit 1; }
    [ -f "$POINTER" ] && { night_state; [ "$NIGHT_ACTIVE" = true ] && { echo "A charter is already open: ${CHARTER#$ROOT/}" >&2; exit 1; }; }
    INITIATIVE=${INITIATIVE:-$(night_cfg initiative)}; INITIATIVE=${INITIATIVE:-queue-only}
    case "$INITIATIVE" in queue-only|planning) ;; *) echo "--initiative must be queue-only or planning" >&2; exit 1 ;; esac
    case "$GRACE_MIN" in ''|*[!0-9]*) echo "--grace-minutes must be a number" >&2; exit 1 ;; esac
    NONCE=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
    DATE=$(date +%Y-%m-%d)
    mkdir -p "$NIGHT_DIR/forks" "$NIGHT_DIR/parked"
    FILE="charter-${DATE}.md"
    rm -f "$WAKE_MARKER" "$NIGHT_DIR/.stop-state" "$NIGHT_DIR/.done"
    {
      echo "---"
      echo "night_charter:"
      echo "  schema: bmad-night/1"
      echo "  date: ${DATE}"
      echo "  opened_at: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
      echo "  opened_epoch: ${now}"
      echo "  ends: \"${ENDS}\""
      echo "  ends_epoch: ${ENDS_EPOCH}"
      echo "  grace_seconds: $((GRACE_MIN * 60))"
      echo "  wake_nonce: ${NONCE}"
      echo "  initiative: ${INITIATIVE}"
      echo "  status: open"
      echo "---"
      echo ""
      echo "# Night charter — ${DATE}"
      echo ""
      echo "Wake at **${ENDS}**. Initiative: **${INITIATIVE}**."
      echo ""
      echo "## Queue (priority order)"
      echo ""
      if [ -n "$QUEUE" ]; then
        printf '%s\n' "$QUEUE" | tr ';' '\n' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' | grep . | awk '{ printf "%d. [ ] %s\n", NR, $0 }'
      else
        echo "_(empty — initiative only)_"
      fi
      echo ""
      echo "## Floor (always on while open)"
      echo ""
      echo "- Plan only: edits only inside \`${OUT}/\`; no code, tests, builds, installs, deploys, git writes, deletes."
      echo "- Nothing becomes \`ready-for-dev\` and no handoff manifest is emitted overnight — morning gate."
      echo "- Strategic choices follow the Night Ladder (fork / default as proposed / park). The user decides in the morning."
      echo ""
      echo "> The night uses the same subscription quota as day work. The clock is the only limit."
    } > "$NIGHT_DIR/$FILE"
    printf '%s\n' "$FILE" > "$POINTER"
    echo "Night charter OPEN → ${OUT}/night/${FILE}"
    echo "  wake at   : ${ENDS}"
    echo "  initiative: ${INITIATIVE}"
    echo "  floor     : ARMED (any prompt from the user lifts it)"
    ;;
  status)
    if [ ! -f "$POINTER" ]; then echo "night: DORMANT (no charter open)"; exit 0; fi
    night_state
    if [ "$NIGHT_ACTIVE" = true ]; then
      if [ -f "$CHARTER" ]; then echo "night: ARMED — ${CHARTER#$ROOT/}, wake at $(fm_val "$CHARTER" ends)"
      else echo "night: ARMED (FAIL-CLOSED — pointer names a missing charter: ${CHARTER#$ROOT/})"; fi
    else
      echo "night: LIFTED (human awake or clock + grace passed) — run close, then the morning report"
    fi
    ;;
  close)
    [ -f "$POINTER" ] || { echo "No charter open."; exit 0; }
    night_state
    if [ "$NIGHT_ACTIVE" = true ]; then
      echo "REFUSED: the night is still running and the user has not woken the session. Only a prompt from the user (or the clock) ends the night." >&2
      exit 3
    fi
    if [ -f "$CHARTER" ]; then
      tmp="${CHARTER}.tmp"; sed 's/^  status: open$/  status: closed/' "$CHARTER" > "$tmp" && mv "$tmp" "$CHARTER"
    fi
    rm -f "$POINTER" "$NIGHT_DIR/.stop-state"
    echo "Night charter CLOSED (${CHARTER#$ROOT/}). Floor disarmed. Next: morning-report.sh"
    ;;
  *)
    sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
    exit 1 ;;
esac
exit 0
