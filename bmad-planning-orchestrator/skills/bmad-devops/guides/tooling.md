# Tool Guides — what to specify per artifact

Read only the sections for tools the project chose. Each lists the **artifacts** a plan
typically names and the **requirements** to put in their specification. The plan
describes them; the external dev tool writes them. Paths are examples — follow the
repo's own layout.

## Containers and Compose
**Artifacts:** `Dockerfile`, `.dockerignore`, `compose.yaml` and per-environment overrides.
**Specify:** pinned base image; multi-stage where useful; non-root user; no secrets in
image layers; health check; target CPU architectures; one image for all shared
environments; service dependencies and readiness; volumes; configurable ports.

## Kubernetes, Helm, Kustomize
**Artifacts:** base manifests or chart, per-environment values or overlays.
**Specify:** choose Helm or Kustomize as the main method; resource requests and limits;
readiness and liveness probes; replicas and disruption budget; network policy; service
account permissions; secret delivery; ingress and TLS; image pinned by digest or fixed
version, never `latest`.

## Terraform / OpenTofu
**Artifacts:** modules, per-environment roots or variable files, backend configuration.
**Specify:** each module's inputs, outputs and owner; separate state per environment with
locking, encryption and access control; pinned tool and provider versions; no secrets in
variable files (state may contain them, so protect it); who applies and after what plan
review; protection against destroying data resources.

## Ansible and host configuration
**Artifacts:** inventory per environment, playbooks, roles.
**Specify:** safe to run repeatedly; supported OS versions; privilege use; secret handling;
preview mode and rollout in batches; behavior on partial failure.

## CI/CD pipelines
**Artifacts:** workflow or pipeline files, shared templates.
**Specify:** triggers; stages and gates; runner location; least-privilege, short-lived
credentials; third-party actions or plugins pinned; caching; artifact registry and
retention; protected environments and approvers; concurrency control for deployments.

## GitOps — Argo CD or Flux
**Artifacts:** application definitions per cluster, environment overlays, bootstrap.
**Specify:** config repo shared with or separate from code, and its layout per
environment; CI updates the version in Git and needs no deploy access to the cluster;
sync, pruning, self-heal and drift policy per environment; who approves promotion; secret
approach; rollback by reverting in Git, with database migration handled separately; who
bootstraps and upgrades the GitOps tool, and rebuild after losing a cluster. Restricted
networks need an internal Git server and registry.

## Scripts (shell, PowerShell)
**Artifacts:** setup, deploy, rollback, backup, restore.
**Specify:** supported shell and OS; inputs and exit codes; safe to rerun; preflight
checks; dry-run for destructive actions; explicit confirmation for production; no
secrets in arguments or logs; offline behavior if required.

## Templates and examples
**Artifacts:** env example file, values example, runbook templates.
**Specify:** names and descriptions only with placeholder values; one owner; updated in
the same story that adds a variable.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
