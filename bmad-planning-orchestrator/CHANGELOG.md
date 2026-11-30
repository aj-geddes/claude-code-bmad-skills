# Changelog

All notable changes to the **BMAD Planning & Orchestrator** plugin are recorded
here. The plugin tracks the **BMAD Method v6.x** by the BMAD Code Organization;
each release notes the upstream line it follows.

## [0.9.0] — 2026-11-30

Tracks upstream **BMAD Method v6.x**. Adapts planning-side features of
[bmad-swarm](https://github.com/odoowallet/fork-BMAD-Swarm) (MIT); its code-writing,
testing, review, and merge features were left out (planning-only scope).

### Added
- `bmad-night` — night mode for planning: a charter (`night/charter-<date>.md`) arms a
  fail-closed floor hook (edits only inside the output folder; no code, tests, builds,
  installs, git writes, deletes, `ready-for-dev`, or handoff manifest overnight). Night
  Ladder: fork reversible choices, propose low-stakes ones, park high-stakes ones as Open
  CQs. A user prompt lifts the floor; a Stop hook keeps the session on the queue with a
  no-progress tripwire; `morning-report.sh` builds a ranked six-section morning queue from
  durable files. Off by default (`night.enabled` in `config.yaml`).
- `bmad-advisory` — R-NNN recommendations with per-recommendation stakes, three delivery
  modes, a contradiction floor, and re-open triggers (`advisory-log.md`).
- `bmad-retrospective` — epic retrospectives and the `lessons-learned.md` L-ID ledger,
  fed forward into the next epic's stories.
- `bmad-elicit` — 16 elicitation methods to deepen one weak section of any artifact.
- `bmad-threat-model` — STRIDE/DREAD threat model and security work items (required on
  Enterprise) with `scripts/dread-score.sh`.
- **D-ID decision traceability** (`resources/decision-traceability.md`): tactical vs
  strategic decisions, `Affects`, status lifecycle, supersession; `update-status.sh
  decision` assigns the next D-ID; PRD / ADR / story templates cite D-IDs.
- **Claims table** (`resources/claims-table.md`) and `scripts/claims-lint.sh` with claim
  decay (`--decay`, read-only git); research template gains a `## Claims` section.
- **Project brain** (`project-brain.md`, seeded by `bmad-init`) and a PreCompact hook that
  flushes it into the compaction summary; SessionStart asks for a read-back.
- **Risk score** on every story (five factors, 5–15 → standard / elevated / critical).
- `bmad-brainstorm/REFERENCE.md` — 13 more techniques and anti-bias disciplines.

### Changed
- `handoff-manifest.json` schema **1.0 → 1.1**: optional per-story `risk` and `decisionIds`.
- Decision-log template and every skill's entry format use `### D-NNN · date — title`.
- `bmad-help` routes to an open night / pending morning report, pause-tier advisories,
  the Enterprise threat model, and epics that need a retrospective.
- `bmad-readiness-check` and `readiness-auditor` check D-ID citations, claims, advisories,
  threat model, and critical-risk approvals.
- Story `Blocked by` edges need a named reason (stories are independent by default).

## [0.8.0] — 2026-11-30

Tracks upstream **BMAD Method v6.x**.

### Added
- **Existing-project (brownfield) support**: `resources/brownfield-guide.md`, a
  `brownfield:` block in `config.yaml` (legacy and new zones), "Existing Project
  Constraints" in `project-context.md`, and `## Legacy Touchpoints` in the story template.
- `scripts/brownfield-check.sh` — a story may plan a change to a legacy path only
  through a Legacy Touchpoint backed by a decided CQ that names the path.
- `bmad-document-project` records existing spec / plan / task conventions and proposes zones.
- Planning skills and subagents follow the brownfield guide when it is enabled.
- `bmad-readiness-check` fails on brownfield violations; `bmad-handoff` leaves violating
  stories out (and now allows `Bash` to run the check).

### Changed
- `bmad-init` no longer rewrites an existing `config.yaml`; a re-run updates only the
  project name and track.

### Fixed
- `bmad-init` could write into a folder of existing project files. It now stops (exit 3)
  unless the user confirms with `--adopt`, and never replaces a non-BMAD `config.yaml`.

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
