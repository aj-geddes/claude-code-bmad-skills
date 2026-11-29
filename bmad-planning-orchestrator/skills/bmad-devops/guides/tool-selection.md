# Tool Selection

Choose from requirements, team skill and the deployment targets. Reuse what the project
already runs unless a requirement forces a change. Pick **one tool per concern**, so
parallel agents do not mix them. Each significant choice is an ADR owned by
`bmad-architecture`; the DevOps plan cites it. Check current versions, support status and
licensing at planning time.

## Runtime

| Option | Fits when | Main cost |
|--------|-----------|-----------|
| Managed platform / serverless | Small team, standard web or event workloads | Platform limits, lock-in |
| Containers on hosts (Compose) | Few services, one or few hosts, on-prem simplicity | Limited failover and scaling |
| Kubernetes (including lightweight distributions) | Many services, scaling or failover needs, team can operate it | High operational load |
| VMs or bare metal with services | Legacy or licensed software, no containers | Drift, slower releases |

## Infrastructure definition

| Option | Fits when |
|--------|-----------|
| Terraform / OpenTofu | Provisioning resources across providers or virtualization platforms |
| Ansible | Configuring hosts and installing software, common on-prem |
| Provider-native or Pulumi | Single provider, or the team prefers a general-purpose language |
| Documented manual setup | Very small and rarely rebuilt; record the reason and rebuild steps |

## CI/CD

Default to the CI system native to where the code is hosted (GitHub Actions, GitLab CI).
Consider Jenkins or another self-hosted system when it already exists or the network
requires it. Decide where runners live and what they can reach.

## GitOps (Kubernetes only)

| Aspect | Argo CD | Flux |
|--------|---------|------|
| Web UI | Built in | Not bundled |
| Main objects | Application, ApplicationSet, AppProject | GitRepository / OCIRepository, Kustomization, HelmRelease |
| Access control | Own RBAC and projects, plus Kubernetes | Mainly Kubernetes RBAC |
| Secrets | Usually a plugin or external operator | Built-in SOPS decryption |
| Progressive delivery companion | Argo Rollouts | Flagger |
| Often fits | Teams that want a shared visual view | Teams that prefer a lean, Git-and-CLI workflow |

Skipping GitOps is a valid choice: a pipeline push is enough for many small systems.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
