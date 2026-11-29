---
name: cq-gate
description: |
  Dev-time gate: decide Open CQs (clarification questions) BEFORE writing code. Use when
  starting or continuing implementation of a BMAD story (dev-story, "implement story 2.1",
  "làm story", "code tiếp", "bắt đầu dev"), when a code edit is blocked by bmad-cq-gate,
  or when the user says "chốt CQ trước", "decide CQs before coding".
allowed-tools: Read, Edit, Write, Grep, Glob, AskUserQuestion
---

# CQ gate — chốt trước, code sau

## Before the first code edit of a story
1. Read the story file: `## Clarifications (CQ)`; read the CQ log (`paths.cq_log` in the
   BMAD `config.yaml`, default `bmad-output/cq-log.md`).
2. For every **Open** CQ that lists this story (or no story = global):
   - Show context, options, reversal cost and the recommendation.
   - **Ask the user** — one question per CQ (AskUserQuestion when available; recommended
     option first, labelled "(Recommended)"). Also ask Provisional vs Confirmed and, if
     Provisional, the review trigger. Batch up to 4 CQs per question card.
   - Never pick for the user, even if they are away — wait.
3. Record each decision exactly as the `bmad-cq` Decide step does: CQ block + History,
   overview row, `decision-log.md` entry, story `## Clarifications (CQ)` → resolved,
   citations `[Source: cq-log.md#CQ-NNN (provisional)]` in dependent ACs/Dev Notes.
   (If the planning plugin is installed, follow its `bmad-cq` skill.)
4. Then implement. For code that depends on a Provisional CQ with reversal cost ≥ Medium,
   add a comment `CQ-NNN provisional`; for High, isolate behind config / interface / flag.

## New ambiguity found while coding
Stop, add a new CQ (status Open, this story listed), ask the user to decide, then continue.

## Gate behaviour
- Code edits are blocked while a blocking Open CQ exists; planning files (`bmad-output/`,
  `docs/`, `.claude/`, `*.md`) stay editable so the decision can be recorded.
- Mode `story` (default): blocks on Open CQs that affect an in-progress/review story, or
  list no story (blank / `all` / `global`; `none` = no story). Mode `strict`: any Open CQ.
  Set `cq.gate_mode: strict` in the BMAD `config.yaml` or env `CQ_GATE_MODE`.
- Files outside the project are never blocked.
- Off for a project: `.claude/cq-gate.off` (or env `CQ_GATE=off`).

> ---
> Companion to the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Extends the spirit of BMAD's decision log and `bmad-correct-course`. All methodology credit belongs to the BMAD Code Organization.
