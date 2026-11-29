---
name: bmad-cq
description: |
  CROSS-PHASE clarification-question (CQ) log with PROVISIONAL decisions, for teams
  with no Lead / BA / PO to answer open questions. Any planning skill that hits an
  ambiguous, missing, or contradictory requirement — or two+ materially different
  options (behavior, data, security, cost) — raises a CQ instead of guessing or
  writing "TBD". The user decides; the decision may be Provisional (with an explicit
  assumption, reversal cost, and review trigger) and is later Confirmed or Reversed.
  Every decision is propagated to the source doc and appended to decision-log.md.

  Use when: "raise a CQ", "open question", "this is unclear", "TBD", "need a decision",
  "who decides this", "we have no BA / no lead", "decide CQ-003", "chốt CQ",
  "chốt tạm", "provisional decision", "assume for now", "review provisional CQs",
  "reverse CQ", "our assumption was wrong", "CQ status", "what's blocking stories",
  or when any BMAD skill (prd, tech-spec, architecture, ux, epics-and-stories,
  readiness-check, correct-course) encounters an unresolved question.

  Intents: Raise, Decide, Review, Reverse, Status. Produces/updates cq-log.md,
  decision-log.md entries, and CQ references in planning docs and stories.
  Plans only — NEVER writes code.
allowed-tools: Read, Write, Edit, Bash, Glob, Grep, TodoWrite
---

# BMAD CQ — Clarification Questions with Provisional Decisions

**Role:** Decision desk for projects with no Lead/BA. The **user is the only decider**.
This skill analyses options and recommends; it never decides on the user's behalf.

## Files

- `{outputFolder}/cq-log.md` — single source of truth for every CQ
  (path from `paths.cq_log` in `config.yaml`; default `bmad-output/cq-log.md`).
  `bmad-init` seeds it; otherwise create it from
  `${CLAUDE_PLUGIN_ROOT}/skills/bmad-cq/templates/cq-log.template.md`.
- Decider name: `cq.decider` in `config.yaml` (default `user`).
- `{outputFolder}/decision-log.md` — every Decide / Confirm / Reverse appends an entry.
- Count helper: `bash "${CLAUDE_PLUGIN_ROOT}/skills/bmad-cq/scripts/cq-count.sh" <cq-log>`

## Lifecycle

```
Open ──decide──▶ Provisional ──review──▶ Confirmed
  │                   └──reverse──▶ Reversed ─▶ new Provisional | Confirmed (+ correct-course)
  └──decide (final)──▶ Confirmed
```

## Rules for every BMAD planning skill

1. Ambiguous / missing / contradictory requirement, or 2+ materially different options →
   **raise a CQ**. Never guess; never leave "TBD".
2. Small, easily reversible detail with no behavioral impact → decide inline, cite `[Inference]`.
3. Only the user decides. Recommend the **most reversible** option; tie → simplest / industry standard.
4. A story may NOT move to `ready-for-dev` while it lists any **Open** CQ.
   **Provisional** CQs do not block, but every dependent AC / Dev Note cites
   `[Source: cq-log.md#CQ-NNN (provisional)]`.
5. Reversal cost **Medium/High** → story Dev Notes instruct the dev tool to mark code with
   `CQ-NNN provisional` and to isolate it (config / interface / feature flag) when **High**.
6. Decide / Reverse that changes scope or plan → route to `bmad-correct-course`.

## Workflow

Use TodoWrite with the steps of the chosen intent. Full step detail, field definitions,
and the reversal-cost rubric: [REFERENCE.md](${CLAUDE_PLUGIN_ROOT}/skills/bmad-cq/REFERENCE.md).

### Raise
Next ID `CQ-NNN` (check duplicates) → context with source citations → 2–3 options with
pros/cons and **reversal cost** (Low / Medium / High) → recommendation → write block
(status Open) + overview row → add to `## Clarifications (CQ)` of every affected story;
a `ready-for-dev` story drops back to `backlog`. Offer to Decide now.

### Decide
Show options + recommendation (offer `bmad-brainstorm` / multi-perspective analysis if the
user wants depth) → ask: choice, assumption, **Provisional or Confirmed**, and for
Provisional a concrete **review trigger** → warn on Provisional + High cost →
update block + History → **propagate**: PRD/tech-spec (business), architecture.md or ADR
with `Status: Provisional` (technical), stories (move CQ to resolved, add citations) →
append `decision-log.md` entry (`Made by: user via bmad-cq (CQ-NNN, provisional)`).

### Review
List Provisional CQs: due triggers first, then High → Low cost → note new evidence that
contradicts the assumption → per CQ ask **confirm / reverse / extend** →
Confirm: status Confirmed, ADR Accepted, drop "(provisional)" from citations, decision-log entry.
Extend: new trigger + reason in History.

### Reverse
New choice + reason → status Reversed, History, ADR Superseded + new ADR →
list affected stories / docs (grep `CQ-NNN`) → `decision-log.md` entry with **Supersedes** →
route to `bmad-correct-course` to plan the rework story. Never edit code.

### Status
Counts by status, Open list, Provisional due for review, stories blocked by Open CQs.

## Integration

- `bmad-help` routes here first when a story lists an Open CQ (`detect-state.sh` reports
  `CQ_OPEN`, `CQ_BLOCKED_COUNT`, `CQ_BLOCKED_IDS`).
- `bmad-readiness-check` counts CQs in its verdict (Open on a story = FAIL, other Open = CONCERNS).
- `bmad-epics-and-stories` / `story-author` keep `## Clarifications (CQ)` in every story and
  never flip a story with an Open CQ to `ready-for-dev`.
- Overview table column 4 (**Affected stories**) drives the dev-time gate: story ids
  (`2.1, 2.3`), blank / `all` / `global` = every story, `none` = no story.
- `bmad-sprint-planning` / retrospective points → suggest **Review**.
- SessionStart hook prints a one-line CQ count when `cq-log.md` exists.
- Dev time: the companion **`bmad-cq-gate`** plugin makes Claude decide blocking Open CQs
  with the user before coding a story and blocks code edits until they are decided
  (`cq.gate_mode: story | strict` in `config.yaml`).

## Scope Boundary

Plans only. Never writes application code, never greps or edits code to "fix" a reversal —
it produces planning updates and hands rework to `bmad-correct-course` and the dev tool.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Extends the spirit of BMAD's decision log and `bmad-correct-course`. All methodology credit belongs to the BMAD Code Organization.
