#!/usr/bin/env bash
# BMAD Planning & Orchestrator — PROJECT-BRAIN FLUSH (PreCompact)
#
# Compaction is the event that destroys comprehension. Before the summarizer runs,
# this hook prints the current <output>/project-brain.md plus instructions, so the
# summary becomes a DELTA against the brain (what the brain does not hold yet)
# instead of a lossy paraphrase. The brain itself is a file and survives compaction.
# When a night charter is open, its queue and wake time are included too.
#
# ALWAYS exits 0 and never blocks compaction. Silent outside BMAD projects.

. "$(dirname "$0")/lib-night.sh" 2>/dev/null || exit 0
[ -d "$ROOT/$OUT" ] || exit 0
BRAIN="$ROOT/$OUT/project-brain.md"

{
  echo "=== BMAD PROJECT-BRAIN FLUSH (before compacting) ==="
  if [ -f "$BRAIN" ]; then
    echo "This project keeps a durable comprehension file at ${OUT}/project-brain.md (schema and"
    echo "~2,500-token budget in its header). In the summary: (1) list what the brain should gain"
    echo "— new dead ends, load-bearing facts with pointers, thread state changes, resolved"
    echo "questions — so it can be folded into the brain on the next turn; (2) summarize the"
    echo "transcript as a DELTA against the brain below: omit anything it already holds."
    echo "----- current project-brain.md -----"
    sed -n '1,200p' "$BRAIN"
    echo "----- end project-brain.md -----"
  else
    echo "No ${OUT}/project-brain.md yet. After compaction, create it from the plugin template"
    echo "(skills/bmad-init/templates/project-brain.template.md): identity, current mental model,"
    echo "load-bearing facts with pointers, active threads, dead ends, open questions."
  fi
  if [ -f "$POINTER" ]; then
    night_state
    if [ "$NIGHT_ACTIVE" = true ] && [ -f "$CHARTER" ]; then
      echo "A bmad-night charter is OPEN (${CHARTER#$ROOT/}). Keep in the summary: the queue item in"
      echo "progress, forks/parks made so far, and that the night floor applies (plan only, inside ${OUT}/)."
    fi
  fi
} 2>/dev/null
exit 0
