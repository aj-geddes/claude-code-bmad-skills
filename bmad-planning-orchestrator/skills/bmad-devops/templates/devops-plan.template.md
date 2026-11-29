# DevOps Plan — {{project_name}}

**Track:** {{track}}  **Status:** Draft | Accepted  **Date:** {{date}}
**Sources:** architecture.md, prd.md, project-context.md

> Planning document. External dev/ops tools and people carry it out.

## 1. Overview and Hosting

{{hosting_target_constraints_and_budget}}

### Deployment Targets

| Environment | Target (local / cloud / on-prem / hybrid) | Provider or platform | Connectivity (open / proxy / air-gapped) | Target-specific decisions |
|-------------|-------------------------------------------|----------------------|------------------------------------------|---------------------------|
| {{environment}} | {{target}} | {{platform}} | {{connectivity}} | {{target_decisions}} |

### Tool Selection

| Concern | Chosen tool | Why | Rejected | ADR |
|---------|-------------|-----|----------|-----|
| Runtime | {{runtime_tool}} | {{runtime_reason}} | {{runtime_rejected}} | {{runtime_adr}} |
| Infrastructure definition | {{iac_tool}} | {{iac_reason}} | {{iac_rejected}} | {{iac_adr}} |
| Packaging and manifests | {{manifest_tool}} | {{manifest_reason}} | {{manifest_rejected}} | {{manifest_adr}} |
| CI/CD | {{ci_tool}} | {{ci_reason}} | {{ci_rejected}} | {{ci_adr}} |
| GitOps (Kubernetes only, or none) | {{gitops_tool}} | {{gitops_reason}} | {{gitops_rejected}} | {{gitops_adr}} |
| Secrets | {{secrets_tool}} | {{secrets_reason}} | {{secrets_rejected}} | {{secrets_adr}} |

### Feasibility Gate

| Dimension | Finding | Action |
|-----------|---------|--------|
| Implementation complexity | {{complexity_finding}} | {{complexity_action}} |
| Operability by this team | {{operability_finding}} | {{operability_action}} |
| Resources, skills, quotas | {{resources_finding}} | {{resources_action}} |
| Stack compatibility | {{compatibility_finding}} | {{compatibility_action}} |
| Security implementability | {{security_finding}} | {{security_action}} |
| Maintenance load | {{maintenance_finding}} | {{maintenance_action}} |

**Result:** {{approved_concerns_or_blocked}}

## 2. Environment Parity Matrix

| Aspect | local | dev | staging | production |
|--------|-------|-----|---------|------------|
| Purpose | {{local_purpose}} | {{dev_purpose}} | {{staging_purpose}} | {{prod_purpose}} |
| URL / access | {{local_url}} | {{dev_url}} | {{staging_url}} | {{prod_url}} |
| Runtime and topology | {{local_runtime}} | {{dev_runtime}} | {{staging_runtime}} | {{prod_runtime}} |
| Database and data | {{local_data}} | {{dev_data}} | {{staging_data}} | {{prod_data}} |
| External services | {{local_services}} | {{dev_services}} | {{staging_services}} | {{prod_services}} |
| Config source | {{local_config}} | {{dev_config}} | {{staging_config}} | {{prod_config}} |
| Deploy trigger | {{local_trigger}} | {{dev_trigger}} | {{staging_trigger}} | {{prod_trigger}} |
| Approver | {{local_approver}} | {{dev_approver}} | {{staging_approver}} | {{prod_approver}} |

### Local Simulation

| Dependency or concern | Level (L1-L4) | Tool | What it will not reveal |
|-----------------------|---------------|------|-------------------------|
| {{dependency}} | {{level}} | {{simulation_tool}} | {{blind_spot}} |

### Difference Register (vs production)

| Difference | Environment | Risk | Mitigation | Owner |
|------------|-------------|------|------------|-------|
| {{difference}} | {{diff_environment}} | {{risk}} | {{mitigation}} | {{diff_owner}} |

## 3. Local Development

**Prerequisites (with versions):** {{prerequisites}}

**Dependencies (local / container / emulator / sandbox, per dependency):** {{local_dependencies}}

**Clean clone to running system (planned steps):**
1. {{setup_step}}

**Ports and isolation for parallel worktrees:** {{isolation}}

**Seed data:** {{seed_data}}
**Done when:** {{observable_success_check}}

## 4. Configuration and Secrets Inventory

Names only — never record values.

| Variable | Purpose | Secret? | local | dev | staging | production | Owner |
|----------|---------|---------|-------|-----|---------|------------|-------|
| {{variable_name}} | {{purpose}} | {{yes_no}} | {{local_source}} | {{dev_source}} | {{staging_source}} | {{prod_source}} | {{owner}} |

**Storage, access, rotation, leak response:** {{secrets_policy}}

## 5. CI/CD Pipeline Design

| Stage | Trigger | What it must achieve | Gate to pass | On failure |
|-------|---------|----------------------|--------------|------------|
| {{stage}} | {{trigger}} | {{outcome}} | {{gate}} | {{failure_action}} |

**Branching and artifact promotion:** {{promotion_model}}

## 6. Infrastructure

- **Resources per environment and sizing assumption:** {{resources}}
- **Networking (domains, DNS, TLS, public vs private, traffic flows):** {{networking}}
- **IaC (tool, state storage, drift control):** {{iac_approach}}
- **Cost estimate per environment, budget limit, cost alert:** {{cost}}
- **Containers / GitOps / mesh / developer platform (only if chosen):** {{conditional_platform}}

## 7. Release, Migration and Rollback

- **Release strategy:** {{strategy_and_reason}}
- **Pre-release checklist:** {{checklist}}
- **Data migration:** {{migration_approach}}
- **Post-release verification:** {{verification}}
- **Rollback:** trigger {{rollback_trigger}}, owner {{rollback_owner}}, steps {{rollback_steps}}, data impact {{data_impact}}

## 8. Observability and Operations

| Signal / alert | Threshold | Recipient | First action |
|----------------|-----------|-----------|--------------|
| {{signal}} | {{threshold}} | {{recipient}} | {{first_action}} |

**Logs, metrics, health checks:** {{observability_approach}}
**Backup and restore:** RPO {{rpo}}, RTO {{rto}}, retention {{retention}}, restore drill {{cadence}}
**Disaster recovery:** scenarios {{dr_scenarios}}, who declares {{dr_owner}}, communication {{dr_communication}}
**Runbooks needed:** deploy, rollback, restore, incident, secret rotation

### Responsibilities

| Area | Does it | Decides / approves |
|------|---------|--------------------|
| {{area}} | {{responsible}} | {{accountable}} |

## 9. Security and Compliance

{{access_control_least_privilege_dependency_and_image_policy_audit}}

## 10. NFR Coverage

| NFR | Covered by (section / work item) |
|-----|----------------------------------|
| {{nfr_id}} | {{coverage}} |

## 11. DevOps Work Items (input to bmad-epics-and-stories)

| ID | Work item | Owned File/Module Scope | Depends on | Wave hint |
|----|-----------|-------------------------|------------|-----------|
| OPS-01 | {{work_item}} | {{paths}} | {{depends_on}} | {{wave}} |

### Artifact Catalog

Specifications only; the external dev tool writes the files.

| ID | Path | Tool | Environments / targets | Requirements | Acceptance criteria | Work item |
|----|------|------|------------------------|--------------|---------------------|-----------|
| ART-01 | {{artifact_path}} | {{artifact_tool}} | {{artifact_envs}} | {{requirements}} | {{acceptance_criteria}} | {{ops_id}} |

## 12. Manual Prerequisites (people only)

| Action | Owner | Needed before |
|--------|-------|---------------|
| {{action}} | {{owner}} | {{needed_before}} |

## 13. Risks and History

{{risks_open_cqs_and_change_history}}
