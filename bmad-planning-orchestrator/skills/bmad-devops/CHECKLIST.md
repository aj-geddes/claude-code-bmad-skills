# BMAD DevOps — Planning Coverage Checklist

Used by the Validate and Assess intents. Each item asks whether the **plan decides it**,
not whether anything has been built or checked on a live system.

Mark each item **Decided** (cite the section), **Gap** (add a decision, CQ or work item),
or **N/A** (give the reason). Items marked ★ are blockers when the project has a
production environment.

Adapted from the infrastructure checklist in
`bmad-module-infrastructure-devops` (MIT) — see `ATTRIBUTION.md` at the plugin root.

## Targets, tools, parity and artifacts

- [ ] ★ Every environment has a deployment target, with its profile questions answered
- [ ] One tool per concern, matching the ADRs
- [ ] ★ Application artifact, service versions and deployment method match from staging to production, or the difference is registered
- [ ] ★ Every material difference from production has a mitigation or a user-accepted CQ
- [ ] Simulation level is chosen, with what it will not reveal
- [ ] Every required file is in the artifact catalog with requirements, acceptance criteria and one owner
- [ ] Restricted or air-gapped targets have a delivery path for images, packages and updates

## Core domains

### 1. Security and compliance
- [ ] ★ Who can access each environment, with least privilege for people and services
- [ ] ★ Where secrets live, who reads them, how they rotate
- [ ] ★ Encryption in transit and at rest, backups included
- [ ] Network exposure: what is public, what is private, and why
- [ ] Security scanning points in the pipeline
- [ ] Regulatory and privacy requirements, with the evidence each one needs
- [ ] Audit logging of access and releases

### 2. Infrastructure definition
- [ ] IaC approach and tool, or a recorded reason for manual setup
- [ ] Where IaC state is kept, protected and backed up
- [ ] How manual drift is prevented or detected
- [ ] Naming and tagging conventions
- [ ] Infrastructure changes are tried outside production first

### 3. Resilience and availability
- [ ] Availability target per critical component
- [ ] Single points of failure, each mitigated or accepted with a reason
- [ ] Health checks, scaling policy, and behavior when a dependency is down
- [ ] Timeouts and retries for external services

### 4. Backup and disaster recovery
- [ ] ★ Backup scope, frequency, retention and access
- [ ] ★ RPO and RTO per service or data tier
- [ ] ★ Restore procedure and restore drill cadence
- [ ] Disaster scenario covered (zone, region, provider, bad data) and who declares it

### 5. Observability
- [ ] ★ Alerts for user-visible failure, with recipient and escalation path
- [ ] Logs, metrics, traces: what is collected and how long it is kept
- [ ] Dashboards for the key scenarios
- [ ] Incident response and on-call expectation

### 6. Performance and cost
- [ ] Initial sizing and the load assumption behind it
- [ ] Performance targets from the PRD and how they will be measured
- [ ] Cost estimate per environment, budget limit and cost alert
- [ ] Cleanup of idle or temporary resources

### 7. Release and CI/CD
- [ ] ★ Promotion path between environments and who approves
- [ ] ★ Rollback trigger, owner and data impact
- [ ] Artifact storage and versioning
- [ ] Post-release verification and release notifications
- [ ] Release windows, progressive rollout or feature flags where needed

### 8. Networking
- [ ] Domains, DNS, TLS certificates and their renewal
- [ ] Inbound and outbound traffic flows, firewall rules
- [ ] Load balancing and connections to external or private systems

### 9. Developer experience and alignment
- [ ] ★ A new developer or agent can get a local system running from the plan alone
- [ ] Local and CI environments support the testing strategy in the stories
- [ ] Every operability NFR maps to a section or work item
- [ ] The plan agrees with architecture ADRs
- [ ] Operations ownership and runbook handover are named

## Conditional domains

Apply only when the architecture chooses the technology. Otherwise mark the whole domain
N/A; never add the technology just to satisfy the checklist.

### 10. Container platform / cluster
- [ ] Cluster access control, network policy and secrets integration
- [ ] Resource requests, limits, quotas and autoscaling
- [ ] Image scanning and admission policy
- [ ] Upgrade path, and backup of cluster state

### 11. GitOps
- [ ] Repository layout and per-environment overrides
- [ ] Sync, pruning and drift policy; promotion and rollback through Git
- [ ] Who can change desired state, and how secrets are handled

### 12. Service mesh
- [ ] The requirement that justifies a mesh
- [ ] Service identity, mTLS and authorization policy
- [ ] Traffic rules, and the added operational and resource cost

### 13. Internal developer platform
- [ ] What developers can provision themselves, with limits and cleanup
- [ ] Templates offered, their owner and how they are updated

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
