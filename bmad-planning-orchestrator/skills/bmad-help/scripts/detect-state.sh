#!/bin/bash
# BMAD Planning State Detector
# Scans the output folder for planning artifacts, lists which exist, and prints the
# inferred phase + track. ROUTER ONLY — produces no planning documents.
#
# Usage: detect-state.sh [output-folder]   (default: bmad-output)

set -u

OUT="${1:-bmad-output}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors (degrade gracefully if not a TTY)
if [ -t 1 ]; then
  RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
  BLUE='\033[0;34m'; GRAY='\033[0;37m'; NC='\033[0m'
else
  RED=''; GREEN=''; YELLOW=''; BLUE=''; GRAY=''; NC=''
fi

mark() { # $1 = path-or-glob, $2 = label
  local found=""
  for f in $1; do
    if [ -e "$f" ]; then found="$f"; break; fi
  done
  if [ -n "$found" ]; then
    printf "  ${GREEN}[x]${NC} %-22s ${GRAY}%s${NC}\n" "$2" "$found"
    return 0
  else
    printf "  ${GRAY}[ ]${NC} %-22s ${GRAY}(missing)${NC}\n" "$2"
    return 1
  fi
}

exists_any() { # returns 0 if any glob matches
  for f in $1; do [ -e "$f" ] && return 0; done
  return 1
}

echo ""
echo -e "${BLUE}== BMAD Planning State ==${NC}"
echo -e "${BLUE}Output folder:${NC} ${OUT}"
echo ""

if [ ! -d "$OUT" ]; then
  echo -e "${YELLOW}Output folder '${OUT}' does not exist — project not initialized.${NC}"
  echo -e "Inferred phase: ${YELLOW}uninitialized${NC}"
  echo -e "Track: ${GRAY}unknown${NC}"
  echo ""
  echo "PHASE=uninitialized"
  echo "TRACK=unknown"
  exit 0
fi

# --- Threaded artifacts ---
echo -e "${BLUE}Threaded:${NC}"
mark "$OUT/project-context.md"            "project-context"; HAS_CTX=$?
mark "$OUT/decision-log.md"               "decision-log";    HAS_LOG=$?
echo ""

# --- Phase artifacts ---
echo -e "${BLUE}Analysis (optional):${NC}"
mark "$OUT/product-brief*.md $OUT/analysis/product-brief*.md" "product-brief"; HAS_BRIEF=$?
echo ""

echo -e "${BLUE}Planning:${NC}"
mark "$OUT/prd*.md $OUT/planning/prd*.md"             "prd";        HAS_PRD=$?
mark "$OUT/tech-spec*.md $OUT/planning/tech-spec*.md" "tech-spec";  HAS_SPEC=$?
mark "$OUT/epics*.md $OUT/planning/epics*.md"         "epics";      HAS_EPICS=$?
mark "$OUT/ux-design*.md $OUT/ux/ux-design*.md"       "ux-design";  HAS_UX=$?
echo ""

echo -e "${BLUE}Solutioning:${NC}"
mark "$OUT/architecture*.md $OUT/solutioning/architecture*.md" "architecture"; HAS_ARCH=$?
mark "$OUT/devops-plan*.md $OUT/solutioning/devops-plan*.md" "devops-plan"; HAS_DEVOPS=$?
mark "$OUT/threat-model*.md $OUT/solutioning/threat-model*.md" "threat-model"; HAS_THREAT=$?
echo ""

echo -e "${BLUE}Implementation-handoff:${NC}"
STORY_DIR=""
for d in "$OUT/stories" "$OUT/implementation/stories" "$OUT"; do
  if exists_any "$d/*.story.md"; then STORY_DIR="$d"; break; fi
done
STORY_COUNT=0
READY_COUNT=0
BEYOND_COUNT=0
CQ_BLOCKED_COUNT=0
CQ_BLOCKED_IDS=""
if [ -n "$STORY_DIR" ]; then
  for sf in "$STORY_DIR"/*.story.md; do
    [ -e "$sf" ] || continue
    STORY_COUNT=$((STORY_COUNT+1))
    # Read the VALUE of the status field: "**Status:** x", "status: x" or "## Status" + next line.
    # (Only the first word after the label — the template's lifecycle comment must not count.)
    st=$(awk '
      { sub(/\r$/, "") }
      want && NF { print; exit }
      tolower($0) ~ /^\*\*status:\*\*/ { sub(/^\*\*[Ss]tatus:\*\*[ \t]*/, ""); print; exit }
      tolower($0) ~ /^status:/            { sub(/^[Ss]tatus:[ \t]*/, ""); print; exit }
      tolower($0) ~ /^## *status/         { want = 1 }
    ' "$sf" 2>/dev/null | awk '{ print tolower($1) }' | tr -d '"`*')
    # Open CQs listed in the story's "## Clarifications (CQ)" section block ready-for-dev
    if grep -qE '^[[:space:]]*- \[ \] *CQ-[0-9]+' "$sf" 2>/dev/null; then
      CQ_BLOCKED_COUNT=$((CQ_BLOCKED_COUNT+1))
      CQ_BLOCKED_IDS="${CQ_BLOCKED_IDS}${CQ_BLOCKED_IDS:+,}$(basename "$sf" | grep -oE '^[0-9]+\.[0-9]+')"
    fi
    case "$st" in
      *in-progress*|*review*|*done*) BEYOND_COUNT=$((BEYOND_COUNT+1)); READY_COUNT=$((READY_COUNT+1)) ;;
      *ready-for-dev*)               READY_COUNT=$((READY_COUNT+1)) ;;
    esac
  done
  printf "  ${GREEN}[x]${NC} %-22s ${GRAY}%s (%d stories, %d ready-for-dev)${NC}\n" \
    "stories" "$STORY_DIR" "$STORY_COUNT" "$READY_COUNT"
  HAS_STORIES=0
else
  printf "  ${GRAY}[ ]${NC} %-22s ${GRAY}(no *.story.md found)${NC}\n" "stories"
  HAS_STORIES=1
fi
echo ""

# --- Clarification questions (bmad-cq) ---
CQ_OPEN=0; CQ_PROV=0
CQ_LOG="$OUT/cq-log.md"
if [ -f "$CQ_LOG" ]; then
  eval "$(sh "$SCRIPT_DIR/../../bmad-cq/scripts/cq-count.sh" "$CQ_LOG" 2>/dev/null | grep -E '^(OPEN|PROVISIONAL)=[0-9]+$')"
  CQ_OPEN=${OPEN:-0}; CQ_PROV=${PROVISIONAL:-0}
  printf "  ${GREEN}[x]${NC} %-22s ${GRAY}%s (%d Open, %d Provisional; %d stories blocked)${NC}
"     "cq-log" "$CQ_LOG" "$CQ_OPEN" "$CQ_PROV" "$CQ_BLOCKED_COUNT"
  echo ""
fi

# --- Track detection (from decision-log) ---
TRACK="unknown"
if [ "$HAS_LOG" -eq 0 ]; then
  raw=$(grep -iE 'track[:= ].*(quick[- ]?flow|bmad[- ]?method|enterprise)' "$OUT/decision-log.md" 2>/dev/null | tail -1)
  case "$(echo "$raw" | tr '[:upper:]' '[:lower:]')" in
    *enterprise*)            TRACK="enterprise" ;;
    *bmad?method*|*bmad-method*|*bmad_method*) TRACK="bmad-method" ;;
    *quick*)                 TRACK="quick-flow" ;;
  esac
fi

# --- Phase inference ---
PHASE="planning"
if [ "$HAS_CTX" -ne 0 ]; then
  PHASE="uninitialized"
elif [ "$HAS_STORIES" -eq 0 ] && [ "$STORY_COUNT" -gt 0 ] && [ "$READY_COUNT" -eq "$STORY_COUNT" ]; then
  if [ "$BEYOND_COUNT" -gt 0 ]; then
    PHASE="implementation-external"   # dev tool has taken over
  else
    PHASE="handoff-complete"
  fi
elif [ "$HAS_STORIES" -eq 0 ]; then
  PHASE="implementation-handoff"
elif [ "$HAS_ARCH" -eq 0 ] || [ "$HAS_EPICS" -eq 0 ]; then
  PHASE="solutioning"
elif [ "$HAS_PRD" -eq 0 ] || [ "$HAS_SPEC" -eq 0 ]; then
  PHASE="planning"
else
  PHASE="planning"
fi

echo -e "${BLUE}Inferred phase:${NC} ${YELLOW}${PHASE}${NC}"
echo -e "${BLUE}Track:${NC} ${YELLOW}${TRACK}${NC}"
echo ""

# --- Cross-phase signals: night mode, advisories, epics waiting for a retrospective ---
NIGHT_OPEN=0; [ -f "$OUT/night/.active" ] && NIGHT_OPEN=1
MORNING_PENDING=0
latest_report=$(ls -1t "$OUT"/night/morning-report-*.md 2>/dev/null | head -1)
if [ -n "$latest_report" ] && [ ! -f "$OUT/night/.reviewed-$(basename "$latest_report")" ]; then MORNING_PENDING=1; fi
ADVISORY_PAUSE=0
if [ -f "$OUT/advisory-log.md" ]; then
  ADVISORY_PAUSE=$(awk '/<!--/{c=1} /-->/{c=0;next} !c && /^\|[[:space:]]*R-[0-9]+/ && /\|[[:space:]]*pause[[:space:]]*\|/ && /\|[[:space:]]*(open|reopened)[[:space:]]*\|/ {n++} END{print n+0}' "$OUT/advisory-log.md")
fi
RETRO_DUE=""
if [ -n "$STORY_DIR" ]; then
  for ep in $(ls "$STORY_DIR"/*.story.md 2>/dev/null | sed -E 's#.*/([^./]+)\.[^.]+\..*#\1#' | sort -u); do
    total=0; done_n=0
    for sf in "$STORY_DIR/$ep".*.story.md; do
      [ -f "$sf" ] || continue
      total=$((total+1))
      grep -qiE '^\*\*Status:\*\*[[:space:]]*done' "$sf" && done_n=$((done_n+1))
    done
    if [ "$total" -gt 0 ] && [ "$done_n" -eq "$total" ] && [ ! -f "$OUT/retrospectives/epic-${ep}-retro.md" ]; then
      RETRO_DUE="${RETRO_DUE:+$RETRO_DUE,}${ep}"
    fi
  done
fi

# Machine-readable tail (consumed by recommend-next.sh)
echo "PHASE=${PHASE}"
echo "TRACK=${TRACK}"
echo "HAS_CTX=$([ $HAS_CTX -eq 0 ] && echo 1 || echo 0)"
echo "HAS_LOG=$([ $HAS_LOG -eq 0 ] && echo 1 || echo 0)"
echo "HAS_BRIEF=$([ $HAS_BRIEF -eq 0 ] && echo 1 || echo 0)"
echo "HAS_PRD=$([ $HAS_PRD -eq 0 ] && echo 1 || echo 0)"
echo "HAS_SPEC=$([ $HAS_SPEC -eq 0 ] && echo 1 || echo 0)"
echo "HAS_EPICS=$([ $HAS_EPICS -eq 0 ] && echo 1 || echo 0)"
echo "HAS_UX=$([ $HAS_UX -eq 0 ] && echo 1 || echo 0)"
echo "HAS_ARCH=$([ $HAS_ARCH -eq 0 ] && echo 1 || echo 0)"
echo "HAS_DEVOPS=$([ $HAS_DEVOPS -eq 0 ] && echo 1 || echo 0)"
echo "HAS_THREAT=$([ $HAS_THREAT -eq 0 ] && echo 1 || echo 0)"
echo "NIGHT_OPEN=${NIGHT_OPEN}"
echo "MORNING_PENDING=${MORNING_PENDING}"
echo "ADVISORY_PAUSE=${ADVISORY_PAUSE}"
echo "RETRO_DUE=${RETRO_DUE}"
echo "HAS_STORIES=$([ $HAS_STORIES -eq 0 ] && echo 1 || echo 0)"
echo "STORY_COUNT=${STORY_COUNT}"
echo "READY_COUNT=${READY_COUNT}"
echo "BEYOND_COUNT=${BEYOND_COUNT}"
echo "CQ_OPEN=${CQ_OPEN}"
echo "CQ_PROVISIONAL=${CQ_PROV}"
echo "CQ_BLOCKED_COUNT=${CQ_BLOCKED_COUNT}"
echo "CQ_BLOCKED_IDS=${CQ_BLOCKED_IDS}"
