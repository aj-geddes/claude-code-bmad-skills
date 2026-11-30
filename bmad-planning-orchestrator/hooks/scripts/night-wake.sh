#!/usr/bin/env bash
# BMAD Planning & Orchestrator — NIGHT WAKE (UserPromptSubmit)
#
# A real human prompt while a night charter is open means the human is awake:
# write the wake marker carrying the charter's nonce (this lifts the night floor)
# and tell Claude to hand over the morning queue. An agent cannot fire
# UserPromptSubmit, so the marker is human-authenticated by construction; the
# floor also write-protects the marker path.
# Dormant (exit 0, no output) when no charter is open.

. "$(dirname "$0")/lib-night.sh"
[ -f "$POINTER" ] || exit 0
night_state
[ "$NIGHT_ACTIVE" = true ] || exit 0

if [ -n "$NONCE" ]; then
  printf 'woken-by: user-prompt\nat: %s\nnonce: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$NONCE" > "$WAKE_MARKER" 2>/dev/null
fi

echo "BMAD night: the user is awake — the night floor is lifted. Before anything else, run the bmad-night Wake step (close the charter, generate the morning report under ${OUT}/night/) and present the ranked morning queue, then handle the user's message. Nothing became ready-for-dev overnight; every morning item needs the user's call."
exit 0
