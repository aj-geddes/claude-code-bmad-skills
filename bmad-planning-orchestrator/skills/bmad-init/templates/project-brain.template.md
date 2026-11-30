---
schema: bmad-project-brain/1
updated: {{TIMESTAMP}}
checkpoint: 0            # bump at every phase gate (brief, PRD, architecture, readiness, handoff)
gates: {}                # e.g. prd: {status: approved, d_id: D-004}  status: pending | awaiting-user | approved | skipped
---

<!--
PROJECT BRAIN — the one short file a fresh session reads first (and that survives compaction).
It holds the working set and POINTERS; the records live in decision-log.md, cq-log.md,
advisory-log.md, lessons-learned.md. Never copy a record here — one line + its ID.

Admission rule: "Would a fresh Claude, reading the repo and the planning docs, work this out
on its own?" If yes, it does not belong here. If no, it does.
Budget: ~2,500 tokens. Over budget → evict: resolved → delete; no longer surprising → delete;
durable lesson → bmad-retrospective (L-ID), then delete. Identity, model, pointers are never cut.
Written by the planning session on events: a decision gets a D-ID, a hypothesis dies, a gate
passes, the user corrects a misunderstanding — and before compaction (PreCompact hook).
On session start: read this file, then say back in ≤6 lines: identity · top thread + next
action · any gate awaiting the user · anything stale. "Correct me or say go."
-->

# Project Brain — {{PROJECT_NAME}}

## What this is (and why)
<!-- ≤5 sentences. What the project is, for whom, what "done" means, the one-sentence why.
     The user owns this paragraph — propose changes, don't rewrite it silently. -->

_(fill in)_

## Current mental model
<!-- ≤8 bullets. How the plan fits together NOW, compressed. Not a copy of the PRD. -->

- _(fill in)_

## Load-bearing facts
<!-- ≤10 bullets, EACH with a pointer (file path or D-/CQ-/R-/L-/C- ID). The surprising,
     true things a fresh session would get wrong. No pointer → not admitted. -->

- _(none yet)_

## Active threads
<!-- ≤6: name — state — next action — pointer @cN (checkpoint last confirmed). -->

- _(none yet)_

## Dead ends
<!-- ≤6: approach — why abandoned — D-ID. Stops a fresh session re-proposing it. -->

- _(none yet)_

## Open questions
<!-- ≤5 known unknowns that shape near-term planning (link the CQ if raised). -->

- _(none yet)_

## Pointers
- Decision log: `{{OUTPUT_FOLDER}}/decision-log.md` (next D-ID: D-002)
- CQ log: `{{OUTPUT_FOLDER}}/cq-log.md`
- Advisory log: `{{OUTPUT_FOLDER}}/advisory-log.md`
- Lessons: `{{OUTPUT_FOLDER}}/lessons-learned.md`
- Latest phase artifact: _(fill in)_
