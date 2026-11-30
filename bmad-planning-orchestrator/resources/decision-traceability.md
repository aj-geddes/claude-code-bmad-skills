# Decision Traceability (D-IDs)

**For the BMAD Planning & Orchestrator plugin.** Every planning decision gets a
**Decision ID** (`D-NNN`) in `{outputFolder}/decision-log.md`, and every downstream
planning artifact cites the D-IDs it relies on. The chain "why we decided this →
where the plan uses it" survives context compaction because it lives on disk, not
in the conversation.

```
User says "mobile-first" in the brief
  → D-001 logged in decision-log.md
    → PRD:  "FR-012 … (implements D-001)"
      → architecture.md: "## Frontend strategy (implements D-001)"
        → story 2.1 Dev Notes: "… [Source: decision-log.md#D-001]"
```

All skills that append to the decision log follow this guide.

---

## 1. Classify the decision first

| Class | What it is | Who decides | Record depth |
|-------|------------|-------------|--------------|
| **Tactical** | A planning-level choice where several options are fine and the difference does not change the product, the user experience, or the architecture spine (heading names, file layout of planning docs, the order of two independent stories, naming of a doc section). | The skill decides and logs it. | One-line record (no rationale / affects needed). |
| **Strategic** | Changes product direction, user-visible behavior, business rules, data model, security posture, cost, or anything other plans build on. | **The user.** The skill presents 2–3 options with trade-offs and a recommendation. If the user cannot answer now, raise a CQ (`bmad-cq`). | Full record. |

**When unsure, apply these tests** (any "yes" → strategic):

- **Reversibility** — would changing it later force rework in other artifacts or stories?
- **Stakeholder** — would the user have an opinion? ("I don't care, pick one" → tactical.)
- **Blast radius** — does it ripple beyond the artifact being written?
- **Precedent** — will later work copy the pattern it sets?

Both classes get a D-ID. The class decides documentation depth, not whether the
decision is tracked: ten tactical decisions that all push the same way are a
de-facto strategic decision, and D-IDs make that visible.

---

## 2. Record format

Newest entries go at the **top** of the log, below the header. IDs are sequential,
zero-padded, never reused, never skipped: **next D-ID = highest existing `D-NNN` + 1**
(`D-001` when the log has none).

**Strategic (full record):**

```markdown
### D-007 · 2026-11-30 — Sessions stored server-side, not in JWTs
- **Class:** strategic
- **Decision:** Server-side sessions in Redis; the browser holds an opaque cookie.
- **Rationale:** Instant revocation is a compliance need (NFR-009); JWT revocation lists were the alternative and add a store anyway.
- **Affects:** PRD:NFR-009, ARCH:auth, ARCH:data-model, Stories:1.*
- **Status:** accepted
- **Made by:** user via bmad-architecture
- **Source:** human
- **Supersedes:** none
```

**Tactical (one line under a heading is enough):**

```markdown
### D-008 · 2026-11-30 — Stories 2.3 and 2.4 ordered alphabetically (independent)
- **Class:** tactical · **Status:** accepted · **Made by:** bmad-sprint-planning
```

### Fields

| Field | Required | Values |
|-------|----------|--------|
| **Class** | yes | `strategic` \| `tactical` |
| **Decision** | strategic | What was decided, one or two sentences. |
| **Rationale** | strategic | Why; the alternatives considered and why they lost. |
| **Affects** | strategic | `type:id` list — see §3. |
| **Status** | yes | `proposed` → `accepted` → `superseded` |
| **Made by** | yes | The skill, and `user via <skill>` when the user decided. |
| **Source** | strategic | `human` · `skill` · `bmad-cq (CQ-NNN)` · `bmad-advisory (R-NNN)` · `bmad-retrospective (L-NNN)` · `bmad-threat-model (THR-NNN)` |
| **Supersedes** | strategic | `D-NNN` or `none` |

**Status lifecycle (planning side).** `proposed` = written down, waiting for the
user. `accepted` = the plan may build on it. `superseded` = replaced by a later
D-ID (see §5). Whether the code matches a decision is checked by the dev tool's
own review, not by this plugin.

---

## 3. The `Affects` notation

| Notation | Means |
|----------|-------|
| `PRD:FR-012` / `PRD:NFR-003` | a specific requirement |
| `SPEC:capabilities` / `TECH-SPEC:<section>` | a section of the SPEC or tech-spec |
| `ARCH:<section-or-ADR>` | an architecture section or `ARCH:ADR-004` |
| `UX:<journey-or-component>` | a UX journey or component |
| `DEVOPS:<section>` / `THREAT:THR-004` | DevOps plan section / a threat |
| `Stories:2.3` / `Stories:2.*` | one story / every story in epic 2 |
| `Context:conventions` | a section of `project-context.md` |

Comma-separate multiple targets.

---

## 4. Citing D-IDs downstream

| Artifact | How |
|----------|-----|
| PRD / tech-spec | Tag the requirement heading: `### FR-012: OAuth sign-in (implements D-003)` |
| architecture.md / ADRs | Tag the section or ADR: `## Authentication (implements D-003, D-007)` |
| UX / DevOps / threat model | Tag the section the same way. |
| Story **Dev Notes** | A citation like any other source: `[Source: decision-log.md#D-007]` |
| Story **Acceptance Criteria** | Append `(D-007)` to an AC that exists because of a decision. |

**Rule:** if a decision matters enough to change what gets built, it has a D-ID —
it never lives only in prose. When a skill writes a requirement, section, or AC
that rests on an accepted decision, it cites the D-ID.

`bmad-readiness-check` and the `readiness-auditor` agent verify the chain:
every strategic D-ID with status `accepted` should be cited somewhere in the
artifacts its `Affects` names, and no artifact should contradict an accepted
D-ID.

---

## 5. Superseding a decision

Never edit or delete an old entry's rationale — history is context.

1. Write the new decision with its own D-ID and `Supersedes: D-OLD`.
2. Change only the old entry's status line to `superseded` and append
   `→ superseded by D-NEW`.
3. Update the artifacts named in the old entry's `Affects` to cite the new D-ID;
   if that changes scope or stories, route to `bmad-correct-course`.

---

## 6. Relation to the other record types

| ID | File | Owner skill | What it records |
|----|------|-------------|-----------------|
| `D-NNN` | `decision-log.md` | every planning skill | a decision that was made |
| `CQ-NNN` | `cq-log.md` | `bmad-cq` | a question the plan cannot answer; its decision becomes a D-ID |
| `R-NNN` | `advisory-log.md` | `bmad-advisory` | a recommendation (decision-in-waiting); accepted → D-ID |
| `L-NNN` | `lessons-learned.md` | `bmad-retrospective` | a lesson from finished work; a promoted lesson → D-ID |
| `C-NNN` | inside each artifact | any skill | a load-bearing factual claim and its evidence (see `claims-table.md`) |
| `THR-NNN` | `threat-model.md` | `bmad-threat-model` | a threat and its planned mitigation |

**Contradiction floor.** A recommendation, lesson, or skill output that would
contradict an **accepted** D-ID (or something the user stated explicitly) is
never applied silently: it is shown to the user with evidence, and the user
decides. If the user keeps the decision, that is recorded — not re-argued.

---

## Existing logs

Logs written before D-IDs existed (entries headed `### YYYY-MM-DD — title`) stay
as they are. Start numbering at `D-001` with the next entry; do not renumber
history. A skill that needs to cite an old entry cites its heading anchor.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Extends BMAD's decision log; the D-ID traceability and tactical/strategic classification are adapted from bmad-swarm (https://github.com/odoowallet/fork-BMAD-Swarm, MIT). All methodology credit belongs to the BMAD Code Organization.
