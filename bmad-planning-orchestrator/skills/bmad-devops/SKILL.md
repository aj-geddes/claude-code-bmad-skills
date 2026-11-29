---
name: bmad-devops
description: |
  DevOps / deployment PLANNING: devops-plan.md for local, dev, staging and production on cloud, on-prem or hybrid - tool selection, artifact catalog (specs for scripts, templates, YAML, IaC), environment parity and local simulation, config and secrets, CI/CD, rollback, operations, work items for stories. Use when the user says "devops", "/devops", "deployment plan", "environments", "local setup", "staging", "production", "CI/CD", "release plan", "rollback", "docker", "kubernetes", "terraform", "ansible", "gitops", "Argo CD", "FluxCD", "on-prem", "environment parity", "kế hoạch deploy", "kế hoạch triển khai", "chạy local", "môi trường dev / production". Required on the Enterprise track, optional elsewhere. Create, Update, Validate, Assess. PLANS only - never writes Dockerfiles, pipeline or IaC files, provisions, or deploys.
allowed-tools: Read, Write, Edit, Glob, Grep, WebSearch, WebFetch, TodoWrite
---

# BMAD DevOps (Deployment Planning)

**Track phase:** Solutioning, after `bmad-architecture` and before `bmad-epics-and-stories`.

**Function:** Decide, in ONE `devops-plan.md`, how the product runs on a developer machine, in shared environments and in production — so parallel dev agents do not each invent their own ports, variable names, setup steps or release process.

| Track | DevOps plan |
|-------|-------------|
| **Enterprise** | Required, all sections |
| **BMad Method** | Recommended when something gets deployed |
| **Quick Flow** | Optional; environments, config and release/rollback only |

## Scope (PLAN, never build)

The output is a planning document. This skill does not:
- Write Dockerfiles, compose files, pipeline definitions, IaC, or deploy scripts.
- Provision infrastructure, run any environment, or deploy anything.
- Hold secret values. It records secret **names**, owners and storage location only, and never copies them from real env or secret files.

Every file or automation the plan calls for becomes a **DevOps work item**, which `bmad-epics-and-stories` turns into a story for the external dev tool.

## Inputs

1. `architecture.md` (§ Deployment Architecture, ADRs) — source of topology and stack. If it is missing on BMad/Enterprise, route to `bmad-architecture` first. Quick Flow uses `tech-spec.md`.
2. `prd.md` — availability, performance, security, compliance and operability NFRs.
3. `project-context.md` and `decision-log.md` — constraints, hosting, budget, team size.
4. Existing repo, read-only: current container, CI and env-example files (brownfield).

Write to `bmad-output/devops-plan.md` (honor the configured output folder). Write it in the user's language; keep IDs and variable names as-is.

## Guides (read only what applies)

| Guide | Read when |
|-------|-----------|
| [guides/targets.md](guides/targets.md) | Choosing local / cloud / on-prem / hybrid per environment |
| [guides/tool-selection.md](guides/tool-selection.md) | A tool is not yet decided |
| [guides/tooling.md](guides/tooling.md) | Specifying artifacts; only the sections for chosen tools |
| [guides/parity.md](guides/parity.md) | Parity, local simulation, difference register |

## Artifact catalog

Every script, template, YAML or IaC file the plan needs is one catalog row: `ART-NN`, path, tool, environments and targets, requirements, acceptance criteria, owning work item. A row is a **specification**, never file content. Each artifact has exactly one owning work item.

## Four intents

Ask which applies if ambiguous.

### Create
1. Read the inputs. Reuse architecture decisions. Then run the **feasibility gate** on the architecture: complexity, operability by this team, resources and quotas, stack compatibility, security controls, maintenance load. A blocker goes back to `bmad-architecture`; do not plan around it.
2. Confirm with the user what the inputs do not settle: hosting target, which environments exist, who may release to production, budget, compliance. Raise real forks as CQs (below).
3. Set the target per environment. Select tools; a choice not already in an ADR goes to `bmad-architecture` to record. Set the simulation level and start the difference register.
4. Fill `${CLAUDE_PLUGIN_ROOT}/skills/bmad-devops/templates/devops-plan.template.md`. Right-size it: mark a section `Not applicable — <reason>` instead of padding it.
5. Cite sources: `[Source: architecture.md#10-deployment-architecture]`.
6. Build the artifact catalog, then DevOps work items with Owned File/Module Scope. Shared files (pipeline config, compose file, env example) get ONE owning item, ordered before the stories that depend on it.
7. Append key decisions to `decision-log.md`. Validate.

### Update
1. Read the existing plan and what changed (architecture, PRD, incident, new environment).
2. Revise affected sections, note the change in the plan's history, re-check work items. If stories already exist and are affected, use `bmad-correct-course`.

### Validate
Walk [CHECKLIST.md](CHECKLIST.md) against the plan: each item is Decided, Gap or N/A with a reason. Also check:
- [ ] Every environment has purpose, config source, data, deploy trigger and approver
- [ ] Every config variable and secret is listed per environment, with no secret values
- [ ] One artifact is promoted between environments
- [ ] Every environment has a target, and each chosen tool matches its ADR
- [ ] Every difference from production is registered with risk, mitigation and owner
- [ ] Every catalog row has requirements, acceptance criteria and one owning work item
- [ ] Every needed file or automation has a work item with owned scope

Give a verdict on the **plan** (never approval to release):
**READY** (no gaps) · **CONDITIONAL** (only non-★ gaps, each with an owner and a due point) · **NOT READY** (any ★ gap). Report gaps; revise the plan only.

### Assess (brownfield)
For an existing project, before Create or Update:
1. Read infrastructure, container, CI and env-example files and docs, read-only. Do not connect to live systems.
2. Walk the checklist. Record what the files and the user show; mark the rest `Unverified`.
3. Rank findings Critical / High / Medium / Low. Architectural ones go to `bmad-architecture`; unclear ones to the user.
4. Write `devops-assessment.md`; accepted findings become work items in the plan.

This is a planning gap analysis, not a review of a diff or sign-off on a change.

How each is decided: [REFERENCE.md](REFERENCE.md).

## Handoff

Next: `bmad-epics-and-stories` turns the work items into stories (usually a first-wave DevOps foundation: local setup, env example, pipeline skeleton), citing `devops-plan.md` in Dev Notes. A story carries its `ART-NN` requirements into Dev Notes, their acceptance criteria into Acceptance Criteria, and their paths into Owned File/Module Scope. Then `bmad-readiness-check`.

## Open questions → CQ

Ambiguous, missing or contradictory requirement — or two+ materially different options
(behavior, data, security, cost)? Do **not** guess and do not write "TBD": raise a CQ with
`bmad-cq` (options, reversal cost, recommendation) and let the user decide, Provisional or
Confirmed. Cite the decision as `[Source: cq-log.md#CQ-NNN (provisional)]`. Small, easily
reversible details with no behavioral impact may be decided inline and labelled `[Inference]`.

## Existing projects (brownfield)

If `brownfield.enabled` is `true` in `config.yaml`, read and follow
`${CLAUDE_PLUGIN_ROOT}/resources/brownfield-guide.md` before writing. It overrides this
skill's file names, layout, and templates for legacy work.

Keep existing delivery files and tools; plan additions. Changing one is a Legacy Touchpoint.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). An extension of this plugin; adapts ideas from the community `bmad-module-infrastructure-devops` (MIT). All methodology credit belongs to the BMAD Code Organization.
