# Environment Parity and Local Simulation

Environments will not be identical. Keep them the same where differences cause failures,
and record every other difference with its risk.

## Required parity (default)

| Must match | May differ |
|------------|------------|
| Application artifact: same digest across dev, staging, production | Machine count and size |
| Runtime, database, queue and cache versions | Data |
| Configuration contract (same variable names) | Values and secrets |
| Migrations and their order | Domains, certificates |
| Deployment method: same chart, manifests or scripts with overrides | Redundancy, backup frequency |

Local may rebuild while someone is working, from the same build definition. Note CPU
architecture differences. A departure from "must match" is a difference to register.

## Simulation levels

Choose the lowest level that exposes the risks that matter, per dependency if needed.

| Level | Example tools | Does not reveal |
|-------|---------------|-----------------|
| L1 Pinned toolchain | Dev Containers, pixi | Networking and deployment faults |
| L2 Full stack in containers | Docker Compose | Orchestrator behavior |
| L3 Local cluster, optionally with the GitOps tool | kind, k3d, minikube | Real scale, multi-host networking, real storage |
| L4 Emulated external services | LocalStack, Azurite, Mailpit, WireMock | Real permissions, quotas, service-specific behavior |

- **Cloud:** same IaC modules for every shared environment, separate variables and state.
  Short-lived per-pull-request environments are optional.
- **On-prem:** staging on virtual machines with the same OS, versions and install
  scripts. If production is offline, staging installs offline too.

## Difference register

One row per difference from production:
`Difference | Environment | Risk | Mitigation | Owner`.
A row with a material risk and no mitigation is a gap: mitigate it, or have the user
accept it through a CQ.

## Risks simulation cannot remove

Plan the relevant mitigations: migration rehearsal on anonymized production-like data
with timing; load testing with the scale ratio stated; progressive release or feature
flags; scheduled rollback and restore drills; post-release verification with a rollback
threshold; scheduled drift detection (IaC plan review or the GitOps tool's drift report).

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
