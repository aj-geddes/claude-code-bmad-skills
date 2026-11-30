# Threat Model — {{PROJECT_NAME}}

**Version:** {{VERSION}}
**Date:** {{DATE}}
**Track:** {{TRACK}}
**Status:** {{STATUS}}   <!-- draft | reviewed | accepted -->
**Inputs:** {{INPUT_DOCS}}   <!-- e.g. architecture.md v1.2, prd.md v1.1, devops-plan.md v1.0 -->

> Planning artifact. Describes threats to the **designed** system and the controls planned
> against them. It is not a code audit. Every control becomes a Security work item (SWI) that
> `bmad-epics-and-stories` turns into stories.

## 1. Scope

- **In scope:** {{IN_SCOPE_COMPONENTS}}
- **Out of scope / third parties:** {{OUT_OF_SCOPE}}
- **Security & compliance drivers:** {{DRIVERS}}   <!-- NFR-###, regulations, customer requirements -->

## 2. Assets

| Asset | Class | Sensitivity | Stored / processed by |
|-------|-------|-------------|-----------------------|
| {{ASSET}} | {{CLASS}} | {{High/Medium/Low}} | {{COMPONENTS}} |

## 3. Trust boundaries & data flows

```mermaid
flowchart LR
  {{DIAGRAM}}
```

| TB-ID | Boundary | Between |
|-------|----------|---------|
| TB-01 | {{BOUNDARY}} | {{SIDE_A}} ↔ {{SIDE_B}} |

| DF-ID | From → To | Data | Protocol | Authn / Authz on the flow | Crosses |
|-------|-----------|------|----------|---------------------------|---------|
| DF-01 | {{FROM}} → {{TO}} | {{DATA}} | {{PROTOCOL}} | {{AUTH}} | TB-01 |

## 4. Threats (STRIDE)

| THR-ID | STRIDE | Element | Threat narrative | Assets | OWASP |
|--------|--------|---------|------------------|--------|-------|
| THR-001 | {{S/T/R/I/D/E}} | {{COMPONENT or DF-NN}} | {{ONE_LINE_ATTACK}} | {{ASSETS}} | {{A01..A10 or -}} |

STRIDE coverage — record "N/A — reason" where a category does not apply:

| Element | S | T | R | I | D | E |
|---------|---|---|---|---|---|---|
| {{ELEMENT}} | {{THR-IDs or N/A}} | | | | | |

## 5. Risk scoring (DREAD, each 1–3)

<!-- Priority: 13–15 Critical · 10–12 High · 7–9 Medium · 5–6 Low. Validate with scripts/dread-score.sh -->

| THR-ID | D | R | E | A | D | Total | Priority |
|--------|---|---|---|---|---|-------|----------|
| THR-001 | {{1-3}} | {{1-3}} | {{1-3}} | {{1-3}} | {{1-3}} | {{SUM}} | {{PRIORITY}} |

## 6. Responses & mitigations

| THR-ID | Response | Control (as a requirement) | Component | NFR | SWI | Decision |
|--------|----------|----------------------------|-----------|-----|-----|----------|
| THR-001 | {{Mitigate/Avoid/Transfer/Accept}} | {{CONTROL}} | {{COMPONENT}} | {{NFR-###}} | {{SWI-NN}} | {{D-NNN or -}} |

## 7. Security work items

| SWI-NN | Requirement | Acceptance criteria | Component | Covers | NFR | Suggested wave |
|--------|-------------|---------------------|-----------|--------|-----|----------------|
| SWI-01 | {{REQUIREMENT}} | {{AC_1}}; {{AC_2}} | {{COMPONENT}} | {{THR-IDs}} | {{NFR-###}} | {{foundation/with feature/hardening}} |

## 8. Residual risk register (accepted by the user)

| THR-ID | Priority | Why accepted | Accepted by | Compensating controls | Review trigger | Decision |
|--------|----------|--------------|-------------|-----------------------|----------------|----------|
| {{THR-ID}} | {{PRIORITY}} | {{RATIONALE}} | {{USER}} | {{CONTROLS}} | {{TRIGGER}} | {{D-NNN}} |

## 9. Open questions

| CQ | Question | Blocks |
|----|----------|--------|
| {{CQ-NNN}} | {{QUESTION}} | {{THR/SWI IDs}} |

## 10. Change log

| Version | Date | Change | Decision |
|---------|------|--------|----------|
| {{VERSION}} | {{DATE}} | Initial threat model | {{D-NNN}} |
