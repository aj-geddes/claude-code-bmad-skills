# BMAD Planning & Orchestrator

> A Claude Code **plugin** that harnesses the **BMAD Method** for planning,
> roadmapping, and conflict-free parallel orchestration — then hands the work
> off to your dev tools. **It plans and orchestrates. It never writes the code.**

[![BMAD Method](https://img.shields.io/badge/method-BMAD%20v6.x-orange.svg)](https://github.com/bmad-code-org/BMAD-METHOD)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

📘 **Hướng dẫn sử dụng (tiếng Việt):** [huong-dan-su-dung.md](https://github.com/odoowallet/claude-code-bmad-skills/blob/main/docs/huong-dan-su-dung.md)

---

## Attribution

The **BMAD Method™** (Breakthrough Method for Agile AI-Driven Development) is
created and maintained by the **[BMAD Code Organization](https://github.com/bmad-code-org/BMAD-METHOD)**.
This plugin is an **independent Claude Code harness** for the method's planning
and orchestration workflows — not an official BMAD product, and no endorsement
is implied. **All methodology credit belongs to the BMAD Code Organization.**
See [ATTRIBUTION.md](ATTRIBUTION.md).

- Method: https://github.com/bmad-code-org/BMAD-METHOD · Docs: https://docs.bmad-method.org/ · Site: https://bmadcodes.com/bmad-method/

---

## Why this exists

Modern coding harnesses (Claude Code, and a growing ecosystem of dev plugins)
are very good at **writing code**. They are much weaker at the part that
actually determines whether parallel AI development succeeds: **planning the
work so that many agents can build at once without colliding.**

That is exactly what the BMAD Method is good at. This plugin focuses BMAD on its
strongest contribution — **upstream planning and orchestration** — and
deliberately stops at the handoff. It produces the artifacts that let *other*
tools do the dev work fast, in parallel, and without conflicts:

- One **architecture** so every agent shares API style, data model, naming, and
  security approach — preventing the *semantic* conflicts that turn parallel
  work into an integration nightmare. (Catching alignment in solutioning is
  ~10× cheaper than discovering it mid-build.)
- **Stories scoped to disjoint files**, dependency-ordered, grouped into
  parallel **waves** — preventing the *file/merge* conflicts that serialize
  teams.
- A **tool-agnostic handoff manifest** any dev runner can consume.

## What it does NOT do

No code generation. No running tests, linting, or coverage. No reviewing
implemented diffs. The last thing it produces is a **`ready-for-dev` story
file** (and a handoff manifest). Implementation is your dev tool's job.

---

## Install

```text
/plugin marketplace add aj-geddes/claude-code-bmad-skills
/plugin install bmad-planning-orchestrator@bmad-method-harness
```

Then `/reload-plugins` (or restart Claude Code). Skills are namespaced
`/bmad-planning-orchestrator:<skill>` and most are auto-invoked by Claude based
on what you're doing.

> **Note:** the marketplace manifest lives at the **repository root**
> (`.claude-plugin/marketplace.json`), so `marketplace add` targets the whole
> repo — not this `bmad-planning-orchestrator/` subdirectory. Add the repo, then
> install the plugin from it.

Local development / testing:

```text
claude --plugin-dir ./bmad-planning-orchestrator
```

Configure at enable time (`userConfig`): output folder (default `bmad-output/`),
default track, and max parallel workstreams.

---

## The flow

BMAD's four phases — **Analysis → Planning → Solutioning → Implementation** —
right-sized by an interactive **track**:

| Track | Scope | Planning it runs |
|-------|-------|------------------|
| **Quick Flow** | 1–15 stories | tech-spec only |
| **BMad Method** | 10–50+ stories | PRD + Architecture (+ optional UX) |
| **Enterprise** | 30+ stories | PRD + Architecture + Security + DevOps |

```
bmad-init ──▶ select track, create workspace + decision-log + project-context
    │
ANALYSIS (optional)   brainstorm · research · product-brief · prfaq · spec
    │
PLANNING              prd  (or tech-spec for Quick Flow)
    │
SOLUTIONING           ux (if UI) · architecture · devops · epics-and-stories · readiness-check
    │                                                   └── "Planning Ends Here"
ORCHESTRATION         sprint-planning · parallel-plan · handoff
    │
    ▼   ready-for-dev story files + handoff-manifest.json  ──▶  YOUR DEV TOOL
```

`bmad-help` is the spine: at any point it reads your artifact state and tells
you which skill to run next.

---

## Skill catalog (27 skills)

**Orchestration spine**
- `bmad-help` — “what do I run next?” router; skips optional phases
- `bmad-init` — interactive track selection; scaffolds workspace, `decision-log.md`, `project-context.md`

**Analysis**
- `bmad-brainstorm` — structured ideation (SCAMPER, SWOT, 5 Whys, … plus 13 more techniques and anti-bias disciplines)
- `bmad-research` — market / domain / technical research (web-sourced, cited)
- `bmad-product-brief` — product brief *(Create / Update / Validate)*
- `bmad-prfaq` — Working-Backwards press release + FAQ
- `bmad-spec` — five-field `SPEC.md` kernel (problem, capabilities, constraints, non-goals, success metrics)

**Planning**
- `bmad-prd` — PRD with FRs/NFRs, epics, MoSCoW *(Create / Update / Validate)*; emits `prd.md` + `addendum.md` + `decision-log.md`
- `bmad-tech-spec` — lightweight tech spec (Quick Flow track)

**Solutioning**
- `bmad-ux` — two-document UX contract: `DESIGN.md` (tokens, WCAG AA) + `EXPERIENCE.md` (journeys)
- `bmad-architecture` — `architecture.md` + ADRs; systematic NFR coverage; **semantic-conflict prevention**
- `bmad-devops` — `devops-plan.md`: local / dev / staging / production on cloud, on-prem or hybrid; tool selection (Docker, Kubernetes, Terraform, Ansible, CI systems, Argo CD / Flux); artifact catalog; parity & local simulation; config & secrets inventory, CI/CD design, rollback, runbooks → DevOps work items
- `bmad-epics-and-stories` — shards into epics + `{epic}.{story}.{slug}.story.md` compiled-context stories with **owned-file scope**
- `bmad-threat-model` — STRIDE/DREAD `threat-model.md` from the architecture → security work items for stories (required on Enterprise; never audits code)
- `bmad-readiness-check` — PASS / CONCERNS / FAIL gate before handoff (also checks D-ID citations, claims, advisories, threats)

**Orchestration & handoff**
- `bmad-sprint-planning` — `sprint-status.yaml` roadmap (sequencing only — no points/velocity/burndown)
- `bmad-parallel-plan` — dependency DAG → conflict-free **waves** with worktree branches + merge order
- `bmad-handoff` — tool-agnostic `handoff-manifest.json` for external dev runners (schema 1.1 adds per-story `risk` and `decisionIds`)

**Cross-phase & meta**
- `bmad-correct-course` — mid-stream scope change → re-plan (never re-code)
- `bmad-investigate` — forensic, evidence-graded triage → a story to hand off
- `bmad-cq` — clarification questions with **provisional** decisions (no Lead/BA needed): Raise / Decide / Review / Reverse; Open CQs block `ready-for-dev`
- `bmad-advisory` — stakes-judged recommendations (R-IDs): silent / inline / pause, never silently overriding an accepted decision; one pitch, re-open only on a stated trigger
- `bmad-elicit` — deepen one weak section of any planning artifact with 16 elicitation methods (Socratic, Edge Case Mining, Pre-Mortem, Evidence Demand, …)
- `bmad-retrospective` — epic retrospective from planning-side evidence → `lessons-learned.md` (L-IDs) fed into the next epic's stories
- `bmad-night` — **night mode**: keep planning unattended (`/sleep`-style) behind a fail-closed floor — plan only, nothing becomes ready-for-dev — then a ranked **morning report** (off by default)
- `bmad-document-project` — brownfield current-state docs, including the existing spec / plan / task conventions (read-only)
- `bmad-builder` — scaffold/validate custom **planning** skills

Plus **planning subagents** (`story-author`, `epic-scoper`, `readiness-auditor`)
for fan-out, and hooks that nudge you to the next step, flush the **project brain**
(`project-brain.md`) before compaction, and run the night floor.

**Traceability across the plan:** every decision gets a **D-ID** (`decision-log.md`) that PRD
requirements, ADRs, and story ACs cite; load-bearing facts get **C-IDs** in a claims table
(`scripts/claims-lint.sh` flags stale ones); stories carry a 5-factor **risk score** that tells
the dev tool how hard to verify the result. See `resources/decision-traceability.md` and
`resources/claims-table.md`.

**Companion plugins in the same marketplace** (dev-time, installed separately):
- `bmad-cq-gate` — before coding a story, Claude must have you decide its Open CQs; code edits
  are blocked until then (planning files stay editable).
- `pixi-env` — keeps every runtime and tool inside pixi (guards pip/uv/poetry/npm -g/bare runtimes).

---

## Existing projects

New work is planned the BMAD way. What already exists keeps its architecture, layout,
and its own spec / plan / task conventions.

1. Commit, so any change can be reverted.
2. Run `bmad-document-project`. It records the existing conventions and proposes zones.
3. Run `bmad-init` with an output folder that holds no existing documents. It stops if
   the folder has files BMAD did not create.
4. Confirm the zones. They go in `config.yaml`:

   ```yaml
   brownfield:
     enabled: true
     legacy_code: ["src/**"]
     legacy_docs: ["specs/**", "plans/**", "tasks/**"]
     new_code: ["src/modules/billing-v2/**"]
   ```

Planning skills then follow [`resources/brownfield-guide.md`](resources/brownfield-guide.md).
A story may change a legacy path only through a **Legacy Touchpoint** backed by a CQ you
decided; `scripts/brownfield-check.sh` verifies this, and `bmad-readiness-check` fails
on a violation.

**Limits:** the script checks the scope stories declare, and a path in no zone is not
flagged. The other rules are instructions to the model. Nothing here restricts what a
dev tool edits, so review diffs. Work recorded in the existing convention is not tracked
by sprint planning, parallel planning, or handoff.

---

## The handoff contract

A story file is marked `status: ready-for-dev` and carries everything an
implementer needs: source-cited Dev Notes, Acceptance Criteria, a Testing
*strategy*, Tasks/Subtasks, a Dependency Map, and an explicit **Owned File/Module
Scope**. Acceptance Criteria, Dev Notes, and Testing are **locked** — your dev
tool implements against them but must not edit them.

`bmad-handoff` emits `handoff-manifest.json` (a stable, versioned schema)
listing each ready story, its scope, its wave/parallel-set, and its
dependencies — so any worktree-based or autonomous runner can pick up the work.

See [`resources/bmad-method-mapping.md`](resources/bmad-method-mapping.md) for
how each skill maps to its upstream BMAD counterpart.

---

*BMAD Method™ is a trademark of the BMAD Code Organization. This is an
independent, community-built integration.*
