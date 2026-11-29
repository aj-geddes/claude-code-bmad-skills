# BMAD DevOps — Reference

Planning heuristics for `devops-plan.md`. Targets, tools and parity are in `guides/`. These guide decisions; nothing here is executed.

## Environment roles

| Environment | Purpose | Typical data | Typical release trigger |
|-------------|---------|--------------|-------------------------|
| **local** | One developer or agent works in isolation | Synthetic seed | Manual |
| **dev** | Shared integration of merged work | Synthetic | Merge to main branch |
| **staging** | Release rehearsal, production-shaped | Anonymized or synthetic | Release candidate |
| **production** | Real users | Real | Approved promotion |

Staging is optional for small, low-risk products. If dropped, record why and what replaces
the rehearsal. Preview (per pull request) environments are an optional extra.

## Local environment

- State prerequisites with versions, and how they are pinned.
- Decide per dependency: run locally, containerize, emulate, or use a shared sandbox.
- Describe the path from clean clone to running system as ordered steps.
- **Parallel agents:** several worktrees may run at once on one machine. Decide how
  ports, database names and volumes are kept distinct (for example, an offset variable).

## Config and secrets

- One naming convention, one example file as the contract, one owning work item.
- Per variable: name, purpose, secret or not, source in each environment, owner.
- Secrets: storage, access, rotation, and what happens if one leaks. Names only.

## CI/CD design

- Describe stages, trigger, gate and failure behavior; leave tool syntax to the story.
- One artifact is produced once and promoted; only configuration differs per environment.
- Production promotion names who approves.

## Release and rollback

| Strategy | Fits when | Cost |
|----------|-----------|------|
| Recreate | Downtime acceptable, single instance | Lowest |
| Rolling | Stateless service, versions can coexist | Low |
| Blue-Green | Fast switch-back needed | Double capacity |
| Canary | Large user base, good metrics | Needs traffic control and monitoring |

- Schema changes: prefer expand → migrate → contract so the previous version still runs.
- If a change cannot be rolled back, say so and plan the forward fix.
- Rollback trigger is measurable (error rate, latency, failed health check).

## Operations

- Observability: logs, metrics, traces, health checks; each alert has a threshold,
  recipient and first action.
- Backup: scope, frequency, retention, RPO, RTO, restore drill cadence.
- Runbook outlines: deploy, rollback, restore, incident, secret rotation.

## Default principles

Defaults, not laws: record the reason when a project departs from one.

- Production resources are defined as code.
- Least privilege for every identity.
- Decide how something is observed before optimizing it.
- Every change has a known blast radius.
- Prefer proven technology unless a requirement forces otherwise.
- Restore and recovery are rehearsed on a schedule (quarterly is a common starting point).
- Right-size: no cluster, GitOps or mesh without a requirement that needs it.

## Slicing work items into stories

- One work item fits one agent session.
- Foundation items (local setup, env example, pipeline skeleton) go in the first wave.
- Owned scopes of same-wave items are disjoint.
- Actions only a human can do (accounts, billing, DNS, granting access) are listed
  separately as manual prerequisites with an owner; they are not agent stories.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
