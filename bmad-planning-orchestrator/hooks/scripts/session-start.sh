#!/bin/bash
# BMAD Planning & Orchestrator — Session Start Hook
# Detects if cwd is a BMAD project and prints a one-line context summary.
# Exits silently (code 0) when not a BMAD project — no noise, no token cost.

# Locate the output folder: honour config if present, default to bmad-output/
CONFIG_FILE="bmad-output/project-context.md"
OUTPUT_FOLDER="bmad-output"

# Quick config probe: bmad-init writes <output>/config.yaml (paths.output_folder);
# the legacy project-config.yaml is still honoured.
for cfg in "bmad-output/config.yaml" "bmad-output/project-config.yaml"; do
  if [ -f "$cfg" ]; then
    OF=$(grep -m1 -E "^[[:space:]]*output_folder:" "$cfg" 2>/dev/null | sed -E "s/^[^:]*:[[:space:]]*//; s/[[:space:]]+#.*$//; s/[\"'[:space:]]//g" | tr -d "\r")
    case "$OF" in ""|*"{{"*) ;; *) OUTPUT_FOLDER="$OF" ;; esac
    CONFIG_FILE="${OUTPUT_FOLDER}/project-context.md"
    break
  fi
done

# Must have both an output folder AND project-context.md to be a BMAD project
if [ ! -d "$OUTPUT_FOLDER" ] || [ ! -f "$CONFIG_FILE" ]; then
  exit 0
fi

# Extract track and phase from project-context.md (first matching line each)
TRACK=$(grep -m1 "^track:" "$CONFIG_FILE" 2>/dev/null | cut -d: -f2 | tr -d ' "' | tr '[:upper:]' '[:lower:]')
PHASE=$(grep -m1 "^current_phase:" "$CONFIG_FILE" 2>/dev/null | cut -d: -f2 | tr -d ' "')

TRACK=${TRACK:-unknown}
PHASE=${PHASE:-unknown}

echo "BMAD context: track=${TRACK}, phase=${PHASE} — artifacts in ${OUTPUT_FOLDER}/"

# One-line CQ summary (silent when there are no Open / Provisional CQs)
CQ_LOG="${OUTPUT_FOLDER}/cq-log.md"
if [ -f "$CQ_LOG" ]; then
  sh "${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}/skills/bmad-cq/scripts/cq-count.sh" "$CQ_LOG" --line 2>/dev/null
fi

exit 0
