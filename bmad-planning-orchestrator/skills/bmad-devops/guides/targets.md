# Deployment Target Profiles

Pick a target **per environment**; they may differ (for example cloud dev, on-prem
production). Read only the profiles in use. Each question is answered in the plan,
raised as a CQ, or marked N/A with a reason.

## Local
- Which operating systems and CPU architectures do developers and agents use, and does
  production differ?
- What does the machine need (memory, disk), and what is the lighter fallback?
- How do several worktrees avoid colliding on ports, volumes and database names?

## Cloud
- Provider, account or project separation per environment, region.
- Managed service or self-run for each data store, with the lock-in accepted.
- Machine identity: workload identity or short-lived credentials before static keys.
- Quotas, lead times, cost estimate and budget alert.

## On-premises
- Who supplies and patches hardware, hypervisor and operating system; supported versions.
- Capacity headroom and the lead time to add more.
- Connectivity: internet, proxy, or **air-gapped**. If restricted, how images, packages,
  charts and OS updates arrive (internal registry, mirrors, signed offline bundle).
- Load balancing, storage, DNS, internal certificate authority and renewal.
- How releases reach the site (pull from inside, runner inside the network, or a manual
  bundle) and who may carry them out.
- Backup destination off the same hardware, and replacement of a failed host.
- Customer-managed sites: install, upgrade, version skew, diagnostics without remote access.

## Hybrid
- Which component runs where, and why.
- Network link, behavior when it is down, and added latency.
- One identity, secrets, observability and release approach, or the recorded differences.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
