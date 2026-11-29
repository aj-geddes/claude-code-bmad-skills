# Project Context — {{PROJECT_NAME}}

> The project **constitution**. This document is loaded by every BMAD planning skill
> so they all share the same ground truth. Keep it tight, current, and authoritative.
> When a major decision changes scope, update this file and append the change to
> `decision-log.md`.

- **Track:** {{PROJECT_TRACK}}  _(quick-flow | bmad-method | enterprise)_
- **Created:** {{TIMESTAMP}}

---

## Project Goal

_One or two sentences on the outcome this project delivers. What does "done and
successful" look like?_

## Primary Users

_Who is this for? What do they need? What problem are we solving for them?_

## Scope

_The shape of the work at a high level — the major capabilities or epics in play._

## Core Constraints

_Non-negotiables: tech stack mandates, budget, timeline, compliance, platform limits,
existing systems we must integrate with._

## Existing Project Constraints

_Greenfield project: delete this section. Existing project: fill it in; these rules are
binding. Keep the paths in step with `brownfield:` in `config.yaml`._

### Legacy zone
- **Code:** _e.g. `src/**`, except the new zone below_
- **Documents:** _e.g. `specs/**`, `plans/**`, `tasks/**`_
- Keep the existing architecture, folder layout, and file names.
- Do not move, rename, merge, or convert existing documents to BMAD shape.
- Work on legacy behavior is recorded in the existing convention: read at least two
  files of the same kind first, then match their location, name, sections, and numbering.
- Convention unclear, or existing files disagree: ask the user. Do not guess.

### New zone
- **Code:** _e.g. `src/modules/<new-name>/**`_
- Architecture and documents follow BMAD, written in the BMAD output folder.
- Link to legacy documents; do not copy their content.

## Non-Goals

_Explicitly out of scope. Listing these prevents drift later — be specific._

## Key Stakeholders / Roles

_Who decides, who builds, who reviews. One builder or multiple teams?_

## Glossary

_Domain terms and their definitions, so every workflow uses words the same way._

---

## Decision Thread

Running decisions live in [`decision-log.md`](./decision-log.md). The first entry is
the track choice from initialization. Consult it before making decisions that might
contradict earlier ones.

## Planning Status (count-based)

- **Track:** {{PROJECT_TRACK}}
- **Stories defined:** _(updated by sprint-planning / story creation)_
- **Stories remaining:** _(count-based delivery — no points, no velocity)_

_This document plans the work. Implementation is handed to external dev tools via
ready-for-dev story files; the planning plugin never writes or tests application code._
