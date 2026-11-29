# Changelog

All notable changes to the **BMAD Planning & Orchestrator** plugin are recorded
here. The plugin tracks the **BMAD Method v6.x** by the BMAD Code Organization;
each release notes the upstream line it follows.

## [0.7.0] — 2026-11-29

Tracks upstream **BMAD Method v6.x**.

### Added
- **`bmad-devops`** — deployment planning for local, dev, staging and production
  (`devops-plan.md` template, Create / Update / Validate). Plans only.
  Adds an architecture feasibility gate, a planning coverage checklist
  (`CHECKLIST.md`) with READY / CONDITIONAL / NOT READY verdict, and a brownfield
  Assess intent. Adapted from `matthew-on-git/bmad-module-infrastructure-devops`
  (MIT, see `ATTRIBUTION.md`).
- `bmad-devops` guides: deployment targets (local / cloud / on-prem / hybrid),
  tool selection (incl. Argo CD vs Flux), per-tool artifact specifications, and
  environment parity with simulation levels and a difference register. Plan
  template gains an artifact catalog (`ART-NN`) that `bmad-epics-and-stories`
  carries into stories.
- `bmad-help` detects `devops-plan.md` and routes Enterprise projects to
  `bmad-devops` before epics and stories.

## [0.6.0] — 2026-11-29

Tracks upstream **BMAD Method v6.x**.

### Added
- **`bmad-cq`** — cross-phase clarification questions with Provisional decisions
  (Raise / Decide / Review / Reverse / Status), `cq-log.md` template and
  `cq-count.sh` helper.
- `bmad-init` seeds `cq-log.md`; `config.yaml` gains `paths.cq_log` and
  `cq.decider` / `cq.gate_mode`.
- Story template gains `## Clarifications (CQ)`; `story-author` reports Open CQs.
- `bmad-help` routes to `bmad-cq` when a story lists an Open CQ
  (`detect-state.sh` emits `CQ_OPEN`, `CQ_PROVISIONAL`, `CQ_BLOCKED_COUNT`, `CQ_BLOCKED_IDS`).
- `bmad-readiness-check` counts CQs: Open CQ on a story = FAIL, other Open = CONCERNS.
- SessionStart hook prints a one-line CQ summary.
- PRD / tech-spec / architecture / UX / epics-and-stories / correct-course raise
  CQs instead of guessing or writing "TBD".
- Marketplace now also lists the dev-time companions **`bmad-cq-gate`** and **`pixi-env`**.

### Fixed
- `detect-state.sh` never recognised the template's `**Status:**` line, and read
  the lifecycle comment as the status — story counts / ready-for-dev routing were wrong.
- `readiness-check.sh` exited silently (no verdict) when the requirements doc had no
  `FR-NNN` labels (`set -o pipefail` + empty `grep`).
- SessionStart hook now reads `config.yaml` written by `bmad-init` (custom output folder).

## [0.5.0] — 2026-06-19

Initial public preview of the Claude Code **plugin** (pre-1.0). Tracks upstream
**BMAD Method v6.x** (skills-centric architecture, scale-adaptive tracks,
three-intent planning, decision log, two-document UX, SPEC kernel).

### Added
- Plugin packaging: `.claude-plugin/plugin.json` + marketplace
  (`bmad-method-harness`); install via `/plugin marketplace add` →
  `/plugin install`.
- **Orchestration spine:** `bmad-help` (next-step router), `bmad-init` (track
  selection, workspace, `decision-log.md`, `project-context.md`).
- **Analysis:** `bmad-brainstorm`, `bmad-research`, `bmad-product-brief`
  (Create/Update/Validate), `bmad-prfaq`, `bmad-spec`.
- **Planning:** `bmad-prd` (Create/Update/Validate; `prd.md` + `addendum.md` +
  `decision-log.md`), `bmad-tech-spec`.
- **Solutioning:** `bmad-ux` (two-document `DESIGN.md` + `EXPERIENCE.md`),
  `bmad-architecture` (ADRs, NFR coverage, semantic-conflict prevention),
  `bmad-epics-and-stories` (compiled-context stories with Owned File/Module
  Scope), `bmad-readiness-check` (PASS/CONCERNS/FAIL gate).
- **Orchestration & handoff:** `bmad-sprint-planning` (sequencing-only
  `sprint-status.yaml`), `bmad-parallel-plan` (dependency DAG → conflict-free
  waves), `bmad-handoff` (tool-agnostic `handoff-manifest.json`).
- **Cross-phase & meta:** `bmad-correct-course`, `bmad-investigate`,
  `bmad-document-project`, `bmad-builder`.
- Planning subagents (`story-author`, `epic-scoper`, `readiness-auditor`),
  next-step hooks, shared scripts (incl. `scope-conflict-check.sh`), and resource
  guides (`story-sizing-guide`, `track-selection-guide`,
  `conflict-avoidance-guide`, `bmad-method-mapping`).

### Changed
- Refocused the project to **planning and orchestration only**. Right-sizing now
  uses **tracks** (Quick Flow / BMad Method / Enterprise) instead of numbered
  Levels 0–4.
- Story sizing is **one-dev-day decomposition** with **count-based delivery**.

### Removed
- All **development execution**: the `developer` skill, the `/dev-story`
  workflow, and lint/coverage/pre-commit helpers. Implementation is handed off
  to external dev tools.
- **Fibonacci story points, velocity, and burndown** tracking.
- The `install-v6.sh` / `install-v6.ps1` installers (replaced by marketplace
  install) and the dual `bmad-v6/` + `bmad-skills/` source trees (collapsed into
  one plugin).

See [`../MIGRATION.md`](../MIGRATION.md) for upgrade steps.
