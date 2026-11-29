#!/usr/bin/env sh
# BMAD Planning & Orchestrator — CQ Count
# ----------------------------------------
# Counts CQs by status in a cq-log.md (ignores the commented template block).
#
# SCOPE: planning only. Reads a planning document; never touches code.
#
# Usage:
#   sh "${CLAUDE_PLUGIN_ROOT}/skills/bmad-cq/scripts/cq-count.sh" [cq-log.md] [--line]
#
#   (default path: bmad-output/cq-log.md)
#   --line   Emit one summary line (used by the SessionStart hook); silent if 0 Open & 0 Provisional
#
# Default output (key=value): OPEN= PROVISIONAL= CONFIRMED= REVERSED=
# Exit codes: 0 ok (also when the file is missing — prints nothing), 2 bad usage

LOG="bmad-output/cq-log.md"
LINE=false
for a in "$@"; do
  case "$a" in
    --line) LINE=true ;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) printf 'Unknown option: %s\n' "$a" >&2; exit 2 ;;
    *) LOG="$a" ;;
  esac
done

[ -f "$LOG" ] || exit 0

counts=$(awk '
  /<!--/ { c=1 }
  !c && /^- \*\*Status:\*\*/ {
    s=$0; sub(/^- \*\*Status:\*\*[ \t]*/, "", s); split(s, w, /[ \t]/); n[w[1]]++
  }
  /-->/ { c=0 }
  END { printf "%d %d %d %d", n["Open"], n["Provisional"], n["Confirmed"], n["Reversed"] }
' "$LOG")

set -- $counts
if [ "$LINE" = true ]; then
  [ "$1" -eq 0 ] && [ "$2" -eq 0 ] && exit 0
  echo "BMAD CQs: $1 Open, $2 Provisional ($LOG) — Open CQs block ready-for-dev; use bmad-cq to decide/review. Never decide a CQ for the user."
else
  printf 'OPEN=%s\nPROVISIONAL=%s\nCONFIRMED=%s\nREVERSED=%s\n' "$1" "$2" "$3" "$4"
fi
exit 0
