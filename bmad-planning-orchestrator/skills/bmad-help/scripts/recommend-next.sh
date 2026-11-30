#!/bin/bash
# BMAD Next-Step Recommender
# Calls detect-state.sh, maps the detected state -> the single next skill to run.
# ROUTER ONLY — produces no planning documents, runs no tests/builds/lints.
#
# Usage: recommend-next.sh [output-folder]   (default: bmad-output)

set -u

OUT="${1:-bmad-output}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -t 1 ]; then
  GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; GRAY='\033[0;37m'; NC='\033[0m'
else
  GREEN=''; YELLOW=''; BLUE=''; GRAY=''; NC=''
fi

# Pull the machine-readable tail from the detector
STATE="$(bash "$SCRIPT_DIR/detect-state.sh" "$OUT" 2>/dev/null | grep -E '^[A-Z_]+=' )"
get() { echo "$STATE" | grep -E "^$1=" | head -1 | cut -d= -f2-; }

PHASE="$(get PHASE)"
TRACK="$(get TRACK)"
HAS_CTX="$(get HAS_CTX)"
HAS_PRD="$(get HAS_PRD)"
HAS_SPEC="$(get HAS_SPEC)"
HAS_EPICS="$(get HAS_EPICS)"
HAS_UX="$(get HAS_UX)"
HAS_ARCH="$(get HAS_ARCH)"
HAS_DEVOPS="$(get HAS_DEVOPS)"
HAS_STORIES="$(get HAS_STORIES)"
STORY_COUNT="$(get STORY_COUNT)"
READY_COUNT="$(get READY_COUNT)"
BEYOND_COUNT="$(get BEYOND_COUNT)"
CQ_OPEN="$(get CQ_OPEN)"
CQ_PROVISIONAL="$(get CQ_PROVISIONAL)"
CQ_BLOCKED_COUNT="$(get CQ_BLOCKED_COUNT)"
CQ_BLOCKED_IDS="$(get CQ_BLOCKED_IDS)"
HAS_THREAT="$(get HAS_THREAT)"
NIGHT_OPEN="$(get NIGHT_OPEN)"
MORNING_PENDING="$(get MORNING_PENDING)"
ADVISORY_PAUSE="$(get ADVISORY_PAUSE)"
RETRO_DUE="$(get RETRO_DUE)"

# Track flags
needs_arch=0; needs_epics=0; needs_prd=0
case "$TRACK" in
  quick-flow)  needs_prd=0; needs_arch=0; needs_epics=0 ;;
  bmad-method) needs_prd=1; needs_arch=1; needs_epics=1 ;;
  enterprise)  needs_prd=1; needs_arch=1; needs_epics=1 ;;
  *)           needs_prd=1; needs_arch=1; needs_epics=1 ;;  # unknown: assume full
esac

SKILL=""; WHY=""; NOTE=""

if [ "${NIGHT_OPEN:-0}" = "1" ]; then
  SKILL="bmad-night"
  WHY="A night charter is open. If the user is back, run Wake (close the charter, generate the morning report) before anything else."
  NOTE="While the charter is open the night floor allows planning edits inside the output folder only."
elif [ "${MORNING_PENDING:-0}" = "1" ]; then
  SKILL="bmad-night"
  WHY="A morning report is waiting. Walk the user through ANSWER THESE and PICK ONE before new planning."
  NOTE="When done, the skill marks it reviewed (night/.reviewed-<report-name>)."
elif [ "${ADVISORY_PAUSE:-0}" -gt 0 ]; then
  SKILL="bmad-advisory"
  WHY="${ADVISORY_PAUSE} pause-tier recommendation(s) are open in advisory-log.md. Get the user's accept/reject before building further on the affected artifacts."
elif [ "${HAS_CTX:-0}" != "1" ]; then
  SKILL="bmad-init"
  WHY="No project-context.md — the project is not initialized. Establish project context and CONFIRM the track."
  NOTE="Analysis (bmad-product-brief / bmad-research / bmad-brainstorm) is optional; offer it but do not require it."
elif [ "$TRACK" = "unknown" ]; then
  SKILL="(confirm track with the user)"
  WHY="project-context.md exists but no track is recorded in decision-log.md. Confirm Quick Flow / BMad Method / Enterprise before routing track-specific steps."
elif [ "${HAS_PRD:-0}" != "1" ] && [ "${HAS_SPEC:-0}" != "1" ]; then
  if [ "$TRACK" = "quick-flow" ]; then
    SKILL="bmad-tech-spec"
    WHY="No tech-spec yet. Quick Flow needs a tech-spec (no PRD)."
  else
    SKILL="bmad-prd"
    WHY="No PRD yet. This track requires a PRD before solutioning."
  fi
elif [ "$needs_arch" = "1" ] && [ "${HAS_UX:-0}" != "1" ]; then
  SKILL="bmad-ux"
  WHY="No ux-design.md. UX is recommended when the project has a UI."
  NOTE="If the project has NO user interface, skip UX and proceed to architecture."
elif [ "$needs_arch" = "1" ] && [ "${HAS_ARCH:-0}" != "1" ]; then
  SKILL="bmad-architecture"
  WHY="No architecture.md. This track requires solutioning before stories."
  if [ "$TRACK" = "enterprise" ]; then
    NOTE="Enterprise: bmad-devops (deployment plan) and bmad-threat-model (security) follow."
  fi
elif [ "$TRACK" = "enterprise" ] && [ "${HAS_DEVOPS:-0}" != "1" ]; then
  SKILL="bmad-devops"
  WHY="No devops-plan.md. Enterprise requires environment and deployment planning before epics and stories."
elif [ "$TRACK" = "enterprise" ] && [ "${HAS_THREAT:-0}" != "1" ]; then
  SKILL="bmad-threat-model"
  WHY="No threat-model.md. Enterprise requires a STRIDE/DREAD threat model before epics and stories, so security work items become stories."
elif [ "$needs_epics" = "1" ] && [ "${HAS_EPICS:-0}" != "1" ]; then
  SKILL="bmad-epics-and-stories"
  WHY="No epics.md. Break the PRD into epics before story compilation."
  [ "$TRACK" = "bmad-method" ] && [ "${HAS_THREAT:-0}" != "1" ] && NOTE="If the PRD handles auth, personal data, or payments, run bmad-threat-model first (optional on this track)."
elif [ "${HAS_STORIES:-0}" != "1" ]; then
  SKILL="bmad-epics-and-stories"
  WHY="No story files yet. Compile ready-for-dev story context objects."
  NOTE="Story files: {epic}.{story}.{slug}.story.md. Size each 'small enough for one agent session' (~2-8h); split if larger."
elif [ "${CQ_BLOCKED_COUNT:-0}" -gt 0 ]; then
  SKILL="bmad-cq"
  WHY="${CQ_BLOCKED_COUNT} story(ies) (${CQ_BLOCKED_IDS}) list Open CQs and cannot become ready-for-dev. Decide them with the user (Provisional or Confirmed) first."
  NOTE="Only the user decides a CQ. Provisional is fine: it unblocks the story; record the assumption and a review trigger."
elif [ "${STORY_COUNT:-0}" -gt 0 ] && [ "${READY_COUNT:-0}" -lt "${STORY_COUNT:-0}" ]; then
  remaining=$(( ${STORY_COUNT:-0} - ${READY_COUNT:-0} ))
  SKILL="bmad-epics-and-stories"
  WHY="${remaining} of ${STORY_COUNT} stories are not yet ready-for-dev. Finish compiling their context objects."
  NOTE="Delivery is count-based: ${READY_COUNT}/${STORY_COUNT} ready. No velocity/points/burndown."
elif [ -n "${RETRO_DUE:-}" ]; then
  SKILL="bmad-retrospective"
  WHY="Every story of epic(s) ${RETRO_DUE} is done and no retrospective exists yet. Capture lessons (L-IDs) and feed them into the next epic's stories."
elif [ "${BEYOND_COUNT:-0}" -gt 0 ]; then
  SKILL="(none — implementation underway externally)"
  WHY="Stories have advanced past ready-for-dev (in-progress/review/done). Implementation is running in an external dev tool — outside this plugin's scope."
else
  SKILL="(none — handoff complete)"
  WHY="All required planning artifacts exist and every story is ready-for-dev. Hand the stories off to your external dev tool."
fi

echo ""
echo -e "${BLUE}== Next Step ==${NC}"
echo -e "${BLUE}Phase:${NC} ${PHASE}    ${BLUE}Track:${NC} ${TRACK}"
echo ""
echo -e "${YELLOW}Run:${NC}  ${GREEN}${SKILL}${NC}"
echo -e "${YELLOW}Why:${NC}  ${WHY}"
[ -n "$NOTE" ] && echo -e "${GRAY}Note: ${NOTE}${NC}"
echo ""

# Skipped optional phases (informational)
echo -e "${GRAY}Skipped/optional: Analysis is always optional."
if [ "$TRACK" = "quick-flow" ]; then
  echo -e "Quick Flow skips Architecture and Epics; UX only if there is a UI.${NC}"
else
  echo -e "UX applies only when the project has a UI.${NC}"
fi
echo ""

if [ "${CQ_OPEN:-0}" -gt 0 ] || [ "${CQ_PROVISIONAL:-0}" -gt 0 ]; then
  echo -e "${GRAY}CQs: ${CQ_OPEN:-0} Open, ${CQ_PROVISIONAL:-0} Provisional — bmad-cq (Status / Review) keeps them honest.${NC}"
  echo ""
fi

echo "NEXT_SKILL=${SKILL}"
