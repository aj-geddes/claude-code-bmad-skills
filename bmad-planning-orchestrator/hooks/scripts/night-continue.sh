#!/usr/bin/env bash
# BMAD Planning & Orchestrator — NIGHT CONTINUE (Stop)
#
# While a night charter is open, a Stop is turned into "take the next item":
# the hook blocks the stop and points Claude at the queue. Tripwire: if nothing in
# the output folder changed since the last block, the night has run out of
# valuable work — the hook lets the session stop (going idle is a valid outcome).
# In the final 30 minutes it asks for the morning report instead.
# Dormant (exit 0, no output) when no charter is open or the human is awake.

. "$(dirname "$0")/lib-night.sh"
[ -f "$POINTER" ] || exit 0
night_state
[ "$NIGHT_ACTIVE" = true ] || exit 0
[ -n "$ENDS_EPOCH" ] || exit 0          # corrupt charter: keep the floor, don't loop

STATE="$NIGHT_DIR/.stop-state"
now=$(date +%s)
[ -f "$NIGHT_DIR/.done" ] && exit 0      # bmad-night wrote the morning report and finished

progress=true
if [ -f "$STATE" ]; then
  changed=$(find "$ROOT/$OUT" -type f -newer "$STATE" ! -path "*/night/.*" ! -name 'floor-denials.log' 2>/dev/null | head -1)
  [ -z "$changed" ] && progress=false
fi

if [ "$progress" = false ]; then
  idle=$(cat "$STATE" 2>/dev/null | tr -cd '0-9'); idle=$(( ${idle:-0} + 1 ))
  if [ "$idle" -ge 2 ]; then
    exit 0                               # tripwire: two stops with no new planning state
  fi
  printf '%s' "$idle" > "$STATE"
else
  printf '0' > "$STATE"
fi

ends_h=$(date -r "$ENDS_EPOCH" +%H:%M 2>/dev/null || date -d "@$ENDS_EPOCH" +%H:%M 2>/dev/null)
if [ $((ENDS_EPOCH - now)) -le 1800 ]; then
  reason="BMAD night (wake at ${ends_h}): dawn slice. Generate the morning report now (bmad-night Report: scripts/morning-report.sh + dawn narrative), then create ${OUT}/night/.done and stop."
else
  reason="BMAD night (wake at ${ends_h}): do not stop yet. Take the next item from the charter queue (or, if initiative allows, the best planning initiative) per bmad-night. Apply the Night Ladder: fork reversible choices, default low-stakes ones as proposed D-IDs, park one-way/high-stakes ones. If nothing left clears the value bar, write the morning report, create ${OUT}/night/.done, and stop."
fi
printf '{"decision":"block","reason":"%s"}\n' "$(printf '%s' "$reason" | sed 's/"/\\"/g')"
exit 0
