---
name: bmad-threat-model
description: |
  Security PLANNING for the Solutioning phase: threat-model.md built from the architecture — trust boundaries and data flows, assets, STRIDE threats per component and flow (THR-NNN), DREAD risk scoring and priority, mitigations mapped to an architecture component and an NFR, explicitly accepted residual risks, and Security work items that bmad-epics-and-stories turns into stories and acceptance criteria. Use when the user says "threat model", "/threat-model", "STRIDE", "DREAD", "security planning", "security design", "attack surface", "trust boundaries", "data flow security", "security requirements", "security addendum", "what could go wrong security-wise", "mô hình mối đe dọa", "bảo mật kiến trúc", "kế hoạch bảo mật", "phân tích rủi ro bảo mật". Required on the Enterprise track; recommended when the PRD touches auth, PII, payments, multi-tenancy or external integrations. Create, Update, Validate. PLANS only - never audits code, scans dependencies for CVEs, pen-tests, or runs security tools.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, WebSearch, WebFetch, TodoWrite
---

# BMAD Threat Model (Security Planning)

**Track phase:** Solutioning, after `bmad-architecture` (and `bmad-devops` if present), before `bmad-epics-and-stories`.

**Function:** Find, in ONE `threat-model.md`, what can go wrong at every trust boundary of the planned system, decide how bad each threat is, and turn every accepted mitigation into planned work — so parallel dev agents build the same security controls instead of each improvising their own.

| Track | Threat model |
|-------|--------------|
| **Enterprise** | Required, all sections |
| **BMad Method** | Recommended when the PRD touches auth, PII, payments, multi-tenancy, or external integrations |
| **Quick Flow** | Optional; a "lite" model (boundaries + top threats + work items) |

## Scope Law (PLAN, never audit)

The output is a planning document about the **designed** system. This skill does not:
- Audit application code, scan dependencies or CVE databases, run SAST/DAST, or pen-test.
- Write security code, config, policies-as-code, or infrastructure.
- Hold secret values. It names secrets, their owner and their store only.

If tempted to "check the code for the vulnerability" — STOP. Record the threat, plan the
mitigation, and hand it off as a Security work item. A code security audit belongs to the
external dev / review tool.

## Inputs

1. `architecture.md` — components, data model, APIs, auth design, deployment, ADRs. If missing on BMad/Enterprise, route to `bmad-architecture` first. Quick Flow uses `tech-spec.md`.
2. `prd.md` — security, privacy, compliance, availability NFRs; FRs that handle sensitive data.
3. `ux-design.md` / `EXPERIENCE.md` (if present) — user-facing auth, consent, and error flows.
4. `devops-plan.md` (if present) — environments, secrets storage, CI/CD trust, network exposure.
5. `project-context.md`, `decision-log.md`, `cq-log.md` — constraints, prior decisions, open questions.

Write to `bmad-output/threat-model.md` (honor the configured output folder). Write prose in the
user's language; keep IDs (THR-, SWI-, NFR-, D-, CQ-) as-is.

## Method (summary — full rubric in REFERENCE.md)

1. **Assets** — what an attacker wants: data classes (PII, credentials, payment, tenant data), capabilities (admin actions, money movement), availability.
2. **Trust boundaries & data flows** — every place data crosses a privilege, network, tenant, or ownership line. A Mermaid flowchart is encouraged. Each flow gets an ID `DF-NN`.
3. **STRIDE** per component and per boundary-crossing flow: Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege. Each credible threat gets `THR-NNN`. "Not applicable" is a valid, recorded answer.
4. **DREAD** — score Damage, Reproducibility, Exploitability, Affected users, Discoverability **each 1–3**; sum 5–15 → priority: **13–15 Critical · 10–12 High · 7–9 Medium · 5–6 Low**. Never use another scale in the same file.
5. **Response** per threat: Mitigate (control + architecture component + NFR), Transfer (named third party), Avoid (design change → `bmad-architecture` Update), or Accept (residual risk — user only).
6. **Security work items** `SWI-NN` — one row per planned control: requirement, acceptance criteria, owning component, threats covered, suggested wave.

Score helper (validates and sums the DREAD table; reads the file only):
`bash "${CLAUDE_PLUGIN_ROOT}/skills/bmad-threat-model/scripts/dread-score.sh" bmad-output/threat-model.md`

## Three intents

Ask which applies if ambiguous.

### Create
Use TodoWrite with these steps.
1. Read the inputs. List assets, components, and boundary-crossing flows; confirm the list with the user (what is in scope, what is a third party).
2. Run STRIDE per component and flow. Draft threats with a one-line attack narrative each.
3. Score DREAD; run `dread-score.sh` to confirm sums and priorities.
4. Choose a response per threat. Critical/High threats must be Mitigate, Avoid or Transfer unless the user explicitly accepts them.
5. Map every mitigation to an architecture component and an NFR (`NFR-###`). A control with no NFR → propose one for `bmad-prd` (Update). A mitigation that changes the design → route to `bmad-architecture` (Update) and record an ADR.
6. Write the Security work items table and the residual-risk register.
7. Fill `${CLAUDE_PLUGIN_ROOT}/skills/bmad-threat-model/templates/threat-model.template.md`. Right-size: mark a section `Not applicable — <reason>` rather than padding it. Cite sources: `[Source: architecture.md#auth]`.
8. Log decisions (below). Offer `bmad-epics-and-stories` next.

### Update
Re-read the changed input (architecture ADR, new FR, new integration). Re-run STRIDE only for touched components/flows; never renumber existing THR/SWI IDs — retire them as `Withdrawn — <reason>`. Bump the document version and log a decision entry.

### Validate
Check the draft against the checklist in REFERENCE.md (every boundary has flows, every flow has STRIDE coverage, every THR has DREAD + response, every Mitigate has component + NFR + SWI, every Accept names the user and a review trigger, DREAD sums correct). Report pass/fail per item; do not edit unless asked.

## Decisions → decision-log.md

Every response choice for a Critical/High threat, every accepted residual risk, and every
security design choice is appended to `decision-log.md`:

```
### D-NNN · YYYY-MM-DD — <title>
- **Class:** strategic | tactical
- **Decision:** <what was decided>
- **Rationale:** <why; alternatives considered>
- **Affects:** ARCH:<section>, PRD:NFR-###, THR-NNN, SWI-NN
- **Status:** proposed | accepted | superseded
- **Made by:** user via bmad-threat-model | bmad-threat-model (tactical)
- **Source:** threat-model.md#THR-NNN
- **Supersedes:** none | D-NNN
```

Next `D-NNN` = highest existing D-ID + 1. Security posture choices (session vs token,
encryption scope, tenant isolation model) are **strategic** — the user decides.

## Residual risk — user only

Accepting a risk is a decision only the user makes. Record: THR-ID, why accepted, who
accepted, compensating controls, and a **review trigger** (e.g. "before public launch",
"when users > 10k"). An unaccepted Critical/High threat with no mitigation → readiness FAIL.

## Open questions → CQ

Ambiguous, missing or contradictory requirement — or two+ materially different options
(behavior, data, security, cost)? Do **not** guess and do not write "TBD": raise a CQ with
`bmad-cq` (options, reversal cost, recommendation) and let the user decide, Provisional or
Confirmed. Cite the decision as `[Source: cq-log.md#CQ-NNN (provisional)]`. Small, easily
reversible details with no behavioral impact may be decided inline and labelled `[Inference]`.

## Handoff

Next: `bmad-epics-and-stories` turns each `SWI-NN` into a story or into ACs on the story that
owns the component (foundation controls — authn, authz middleware, secrets loading, audit
logging — usually land in an early wave). A story carries the SWI requirement into Dev Notes
with `[Source: threat-model.md#SWI-NN]`, its acceptance criteria into Acceptance Criteria, and
the covered THR-IDs into Testing as abuse cases to verify. Then `bmad-readiness-check`, which
expects `threat-model.md` on Enterprise and checks that every Critical/High THR is covered by
an SWI or an accepted residual risk.

## Existing projects (brownfield)

If `brownfield.enabled` is `true` in `config.yaml`, read and follow
`${CLAUDE_PLUGIN_ROOT}/resources/brownfield-guide.md` before writing. It overrides this
skill's file names, layout, and templates for legacy work.

Model the existing system as-is (read-only) plus the planned change. A mitigation that changes
a legacy path is a Legacy Touchpoint backed by a decided CQ.

## Reference

- [REFERENCE.md](REFERENCE.md) — STRIDE prompts per component type, DREAD rubric, response rules, validate checklist
- [templates/threat-model.template.md](templates/threat-model.template.md)
- `/bmad-planning-orchestrator:bmad-architecture` · `bmad-devops` · `bmad-cq` · `bmad-epics-and-stories` · `bmad-readiness-check`

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). An extension of this plugin; adapts threat-modeling ideas from the security role of the community `bmad-swarm` project (MIT). All methodology credit belongs to the BMAD Code Organization.
