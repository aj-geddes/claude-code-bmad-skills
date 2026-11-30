# bmad-threat-model — Reference

Detail behind `SKILL.md`. Planning only: everything here is applied to the **designed**
system described in the planning documents, never to code.

---

## 1. Assets

List what an attacker wants before listing threats. Typical classes:

| Class | Examples |
|-------|----------|
| Credentials & secrets | passwords, API keys, signing keys, OAuth tokens, session cookies |
| Personal data (PII) | names, emails, addresses, IDs, health, location |
| Financial | card data (PCI), balances, payouts, refunds |
| Tenant / customer data | anything one tenant must never see of another |
| Privileged capabilities | admin actions, role changes, money movement, data export, deletion |
| Availability | the service itself, quotas, queues, third-party rate limits |
| Integrity of records | audit logs, ledgers, orders, approvals |

Each asset gets a sensitivity (High / Medium / Low) and the components that store or process it.

## 2. Trust boundaries and data flows

A trust boundary exists wherever the level of trust changes: internet ↔ edge, client ↔ API,
service ↔ service with different privileges, app ↔ database, app ↔ third party, tenant ↔
tenant, user ↔ admin, CI/CD ↔ production. Number boundaries `TB-NN` and flows `DF-NN`
(source → destination, data carried, protocol, authn on the flow).

Mermaid is encouraged:

```mermaid
flowchart LR
  U[User browser] -- DF-01 HTTPS login --> API
  subgraph TB-01 [Edge / public]
    API[API gateway]
  end
  API -- DF-02 internal gRPC --> SVC[Order service]
  SVC -- DF-03 SQL --> DB[(Orders DB)]
  SVC -- DF-04 HTTPS webhook --> PSP[Payment provider]
```

Only flows that cross a boundary need STRIDE; internal same-trust calls may be grouped.

## 3. STRIDE prompts by element

| Element | S | T | R | I | D | E |
|---------|---|---|---|---|---|---|
| **External actor / client** | credential stuffing, session theft, impersonation | — | denies having acted | — | — | — |
| **Process / service** | spoofed caller, forged service identity | parameter / message tampering | missing audit trail | verbose errors, leaked internals | resource exhaustion, unbounded work | broken access control, IDOR, missing authz on an endpoint |
| **Data store** | — | unauthorized writes, injection reaching the store | no write attribution | unencrypted at rest, over-broad reads, backups | storage exhaustion, lock contention | direct DB access bypassing the service |
| **Data flow** | spoofed endpoint, no mTLS / cert checks | MITM, replay, unsigned webhook | — | plaintext transport, tokens in URLs/logs | flooding, slow-loris | — |
| **Third party** | fake callback, compromised provider | altered responses | — | data shared beyond need | provider outage, rate limits | provider over-privileged in our system |

OWASP Top 10 categories are a useful completeness cross-check for web/API components: note
which category each THR falls under.

Each credible threat: `THR-NNN`, STRIDE letter, element (component or DF-ID), a one-line
attack narrative ("An unauthenticated caller enumerates order IDs on GET /orders/{id} and reads
other tenants' orders"), affected assets.

## 4. DREAD rubric (each factor 1–3; sum 5–15)

| Factor | 1 | 2 | 3 |
|--------|---|---|---|
| **D**amage | minor, contained, cosmetic | one user's data or a feature degraded | many users' data, money, full compromise, legal exposure |
| **R**eproducibility | rare race / narrow conditions | reproducible with some setup | every time |
| **E**xploitability | needs insider access or advanced skill | needs an account or moderate skill | anonymous, scriptable, public tooling |
| **A**ffected users | single user / internal only | a segment or one tenant | all users / all tenants |
| **D**iscoverability | requires source or insider knowledge | findable with probing | obvious / publicly known pattern |

Priority: **13–15 Critical · 10–12 High · 7–9 Medium · 5–6 Low.**

Score the threat **before** mitigation (inherent risk). Do not mix scales in one file;
`dread-score.sh` rejects values outside 1–3.

## 5. Response rules

| Response | Use when | Must record |
|----------|----------|-------------|
| **Mitigate** | a control reduces likelihood or impact | control, owning architecture component, NFR-###, SWI-NN |
| **Avoid** | the design itself should change | route to `bmad-architecture` Update + ADR; THR keeps its ID, response points to the ADR |
| **Transfer** | a named third party carries it (PSP for card data, IdP for passwords) | provider, contract/standard relied on, remaining obligations as SWI |
| **Accept** | cost of control > risk, and the **user** agrees | accepted by, rationale, compensating controls, review trigger, D-ID |

Rules:
- Critical and High may be Accept only by explicit user decision, logged as a strategic D-ID.
- One SWI may cover several THRs; every Mitigate THR points to at least one SWI.
- Controls are stated as requirements ("All tenant-scoped queries filter by tenant_id derived from the session, never from request input"), not as code.

## 6. Security work items (SWI)

| Column | Content |
|--------|---------|
| SWI-NN | stable ID |
| Requirement | the control, as a verifiable requirement |
| Acceptance criteria | 1–3 testable criteria, including an abuse case ("a request with another tenant's ID returns 404") |
| Component | owning architecture component (→ story Owned File/Module Scope) |
| Covers | THR-IDs |
| NFR | NFR-### it realizes |
| Suggested wave | foundation (early) / with feature / hardening |

`bmad-epics-and-stories` either creates a story per SWI or folds the SWI into the story that
owns the component, citing `[Source: threat-model.md#SWI-NN]`.

## 7. Validate checklist

- [ ] Assets listed with sensitivity and holding components
- [ ] Every trust boundary has at least one data flow; every boundary-crossing flow has a DF-ID
- [ ] Every component and boundary-crossing flow has STRIDE coverage (threats or "N/A — reason")
- [ ] Every THR has a narrative, element, assets, DREAD scores (1–3 each) and correct sum/priority
- [ ] Every THR has a response; Mitigate → component + NFR + SWI; Avoid → ADR; Transfer → provider
- [ ] Every Accept names the user, rationale, compensating controls, review trigger, D-ID
- [ ] No Critical/High THR is left without Mitigate/Avoid/Transfer or an explicit Accept
- [ ] Every SWI has testable acceptance criteria and a component
- [ ] Security NFRs referenced exist in prd.md (or a PRD Update is proposed)
- [ ] Open questions are CQs, not "TBD"
- [ ] Decision-log entries exist for strategic security decisions
- [ ] `dread-score.sh` exits 0

## 8. Readiness integration

`bmad-readiness-check` should treat:
- Enterprise track with no `threat-model.md` → **FAIL**; BMad Method with sensitive-data FRs and none → **CONCERNS**.
- A Critical/High THR not covered by an SWI, Avoid/Transfer, or accepted residual risk → **FAIL**.
- An SWI not traced to any story (`threat-model.md#SWI-NN` not cited in a story) → **CONCERNS**.
- `dread-score.sh` non-zero exit → **CONCERNS**.

---

> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Adapts threat-modeling ideas from the security role of the community `bmad-swarm` project (MIT). All methodology credit belongs to the BMAD Code Organization.
