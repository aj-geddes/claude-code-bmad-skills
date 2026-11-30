---
name: bmad-retrospective
description: |
  CROSS-PHASE epic retrospective and lessons ledger (L-IDs). After an epic (or a batch
  of stories) reaches `done` in sprint-status.yaml, reads PLANNING-SIDE evidence only —
  sprint-status.yaml, the Dev Agent Record / Change Log the dev tool wrote into each
  story, investigation case files, cq-log.md, decision-log.md, advisory-log.md — and
  turns it into a retrospective plus sourced, atomic L-NNN lessons in lessons-learned.md.
  Recurring lessons are PROMOTED (human-gated) into project-context.md or architecture.md
  and fed forward into the next epic's "Learnings from Previous Stories".

  Use when the user says: "retrospective", "retro", "run the retro", "epic retrospective",
  "epic N is done", "what did we learn", "lessons learned", "capture lessons",
  "promote a lesson", "feed lessons forward", "what should the next epic know",
  "rút kinh nghiệm", "họp retro", "bài học kinh nghiệm", "tổng kết epic",
  or when bmad-help reports an epic whose stories are all done with no retro file.

  Intents: Create (new epic retro), Update (add evidence / promote / retire L-IDs),
  Validate (check a retro + ledger against the contract). Count-based only — no
  velocity, no story points, no burndown. PLANS only — never reads code diffs, never
  runs tests, never judges code quality.
allowed-tools: Read, Write, Edit, Glob, Grep, TodoWrite
---

# BMAD Retrospective — Lessons Ledger (L-IDs)

**Role:** Bob (Scrum Master) facilitates; the user decides what is promoted. The
retrospective turns what happened during delivery into **planning inputs** for what
comes next: sharper stories, a truer project-context, fewer repeated mistakes.

---

## Scope Law (read first)

This skill PLANS. Its evidence is what the dev tool and planning skills already wrote
into planning artifacts. It does **not** open source files, read or review diffs,
run test suites, measure coverage, or grade code. If a lesson needs code inspection to
confirm, record it as `observed` with the evidence you have and hand the question off
(a fix or spike story via `bmad-epics-and-stories`, or `bmad-investigate`).
No velocity, points, or burndown: progress is reported as story counts only.

---

## Inputs (planning-side evidence only)

| Source | What to extract |
|--------|-----------------|
| `{outputFolder}/sprint-status.yaml` | Epic + story statuses; stories that bounced (review → in-progress), blocked, or were split/cancelled |
| `{outputFolder}/stories/*.story.md` (the epic's) | **Dev Agent Record** and **Change Log** as written by the dev tool: deviations, surprises, blockers, notes to planning |
| `{outputFolder}/investigation-*.md` | Defects found during the epic, root-cause hypotheses |
| `{outputFolder}/cq-log.md` | Provisional CQs whose review trigger fired; CQs raised mid-epic (spec gaps) |
| `{outputFolder}/decision-log.md` | Decisions made / superseded during the epic |
| `{outputFolder}/advisory-log.md` (if present) | Open / rejected R-records touching this epic |
| `{outputFolder}/lessons-learned.md` (if present) | Existing L-IDs — to dedupe and count recurrence |
| `{outputFolder}/retrospectives/` | Prior retros — did their action items land? |
| User conversation | What felt hard, what went well (ask; never invent) |

Resolve `{outputFolder}` from `config.yaml` (`paths.output_folder`, default `bmad-output`).

---

## Intents

- **Create** — new retrospective for epic N (or a named story batch).
- **Update** — add evidence to an existing retro; promote, retire, or re-count L-IDs.
- **Validate** — check the retro and ledger against the contract (see REFERENCE.md).

Ask which intent applies if ambiguous.

---

## Workflow — Create

Use TodoWrite with these steps.

### 1. Confirm the window
Identify epic N and its stories from sprint-status.yaml. Report counts only:
`done / total`, cancelled, split, still open. If stories remain open, ask whether to
retro now (partial) or wait. Read the previous retro's action items.

### 2. Harvest evidence
Read every input above for the window. For each story, note from its Dev Agent Record /
Change Log: deviations from Dev Notes, missing context the dev tool had to infer, scope
collisions, blockers, things that worked first time. Record each as an evidence line
with a pointer (`2.3 Dev Agent Record`, `CQ-007`, `D-014`, `investigation-login-…md`).
Never paraphrase beyond what is written; label your own synthesis `[Inference]`.

### 3. Facilitate the conversation
Ask the user (one short round, not a questionnaire): what went well, what was painful,
what surprised them, what the next epic must not repeat. Add answers as evidence with
source `user (retro YYYY-MM-DD)`.

### 4. Distill lessons (L-IDs)
Turn evidence into **atomic, actionable directives** ("Do X because Y", not "be careful").
For each candidate:
1. Search `lessons-learned.md` for a substantially similar entry. If found → **do not
   duplicate**: add this source and bump its `Frequency`.
2. Otherwise assign the next `L-NNN` (one higher than the current max; never reuse),
   pick one section, status `observed`.

Sections: Conventions · Test strategy patterns · Architecture gotchas · Build &
environment · Common mistakes (only frequency ≥ 2) · Process improvements (with status)
· What works well. Field rules and examples: [REFERENCE.md](REFERENCE.md).

### 5. Promotion proposals (human-gated)
An L-ID becomes eligible for **promotion** when it recurs (frequency ≥ 2) or the user
asks. Promotion = a proposed edit to the durable planning doc that owns it:

| Section | Promote into |
|---------|--------------|
| Conventions / Test strategy patterns | `project-context.md` (conventions) |
| Architecture gotchas | `architecture.md` (via `bmad-architecture` Update) |
| Build & environment | `devops-plan.md` (via `bmad-devops` Update) or project-context |
| Process improvements | raise an R-record via `bmad-advisory`, or edit templates via `bmad-builder` |

Show the exact proposed text; **the user approves or declines each one**. On approval:
apply the edit (project-context only — route architecture/devops to their skills), set
the L-ID to `promoted` with a pointer to where it landed, and append a decision-log entry:

```
### D-NNN · YYYY-MM-DD — Promote L-NNN: <short title>
- **Class:** tactical            (strategic if it changes architecture or scope)
- **Decision:** <the directive now made durable>
- **Rationale:** recurred in <stories/retros>; <why it matters>
- **Affects:** Context:conventions | ARCH:<section> | ...
- **Status:** accepted
- **Made by:** user via bmad-retrospective
- **Source:** bmad-retrospective (L-NNN)
- **Supersedes:** none
```

Declined → leave the L-ID `observed` and note "promotion declined YYYY-MM-DD" in it.
An L-ID that no longer applies (code area removed, decision superseded) → `retired` with reason.

### 6. Feed-forward
List the **next epic's backlog stories** and which L-IDs each should carry in its
`## Learnings from Previous Stories` section, e.g. `3.2 ← L-004, L-009`. Do **not** edit
story files yourself — recommend `bmad-epics-and-stories` (Update intent). Stories
already `ready-for-dev` or later get a note only; their locked sections are not reopened
unless the user asks via `bmad-correct-course`.

### 7. Route follow-ups
- Provisional CQs whose trigger fired → recommend `bmad-cq` **Review**.
- Evidence that the plan itself is wrong (scope, epic order, architecture) →
  recommend `bmad-correct-course`.
- A defect pattern with unclear cause → recommend `bmad-investigate`.

### 8. Write the artifacts
- Retro: `{outputFolder}/retrospectives/epic-{N}-retro.md` from
  `${CLAUDE_PLUGIN_ROOT}/skills/bmad-retrospective/templates/retrospective.template.md`.
- Ledger: append to `{outputFolder}/lessons-learned.md`; seed it from
  `${CLAUDE_PLUGIN_ROOT}/skills/bmad-retrospective/templates/lessons-learned.template.md`
  if missing. **Append-only**: never delete an entry; change status instead.
- Mark the epic's retro done in the retro file header (sprint-status stays owned by
  `bmad-sprint-planning`; suggest it if the epic status is not `done`).

---

## Workflow — Update

Read the retro + ledger → add new evidence lines → re-run steps 4–7 for the delta →
bump the retro's `Revision`. Use this to promote or retire an L-ID between epics.

## Workflow — Validate

Run the checklist in [REFERENCE.md](REFERENCE.md#validation-checklist). Report pass/fail
per item; do not edit unless asked.

---

## Integration

- `bmad-help` routes here when an epic in sprint-status.yaml has every story `done`
  and no `retrospectives/epic-{N}-retro.md` exists.
- `bmad-epics-and-stories` / `story-author` read `lessons-learned.md` (status
  `observed` or `promoted`) when filling `## Learnings from Previous Stories`.
- `bmad-advisory` receives process-change R-records; `bmad-cq` receives Review prompts.
- `bmad-sprint-planning` keeps epic status; this skill never rewrites sprint-status.yaml.

## Existing projects (brownfield)

If `brownfield.enabled` is `true` in `config.yaml`, read and follow
`${CLAUDE_PLUGIN_ROOT}/resources/brownfield-guide.md` before writing. Lessons about
legacy zones are promoted into `project-documentation.md` ("Existing Artifact
Conventions") rather than project-context, and feed-forward must respect Legacy
Touchpoints.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Implements the spirit of upstream `bmad-retrospective`; the L-ID lessons ledger and promotion ladder are adapted from bmad-swarm (https://github.com/odoowallet/fork-BMAD-Swarm, MIT). All methodology credit belongs to the BMAD Code Organization.
