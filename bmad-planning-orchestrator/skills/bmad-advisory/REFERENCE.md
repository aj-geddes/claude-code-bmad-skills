# bmad-advisory — Reference

Detail for [SKILL.md](SKILL.md). Adapted for planning from the advisory layer of
bmad-swarm (MIT). All BMAD methodology credit belongs to the BMAD Code Organization.

## 1. R-record fields

| Field | Required | Notes |
|---|---|---|
| `R-NNN` | yes | Zero-padded, sequential, never reused |
| Title | yes | One line |
| Status | yes | `open` · `accepted` · `rejected` · `reopened` |
| Raised by / at | yes | Skill + artifact/section + date (e.g. `bmad-architecture · ADR-004 · 2026-11-30`) |
| Claim | yes | Refutable statement of what should change and why |
| Changes | yes | What it touches: the ask, `D-NNN`, `PRD:FR-012`, `ARCH:data-model`, `Stories:2.*` |
| Signals | yes | Which stakes signals fired (reversibility, blast radius, security/legal/data, cost delta, contradiction) |
| Escalator | yes | `none` or the D-ID / user statement it crosses |
| Mode | yes | `silent` · `inline` · `pause` |
| Evidence | inline+ | Checkable pointers: URL, research-report §, repo path, `L-NNN`, spike question |
| Cost both ways | pause | Cost to adopt now vs later (story counts / rework scope) |
| Recommended call | yes | The one action proposed |
| Default if declined | pause | What the plan does if the user says "do what I asked" |
| Re-open trigger | rejected | Concrete, observable condition |
| Decision | accepted/rejected | `D-NNN` back-link |
| History | yes | Dated lines for each status change |

## 2. Choosing the mode — decision steps

1. Escalator hit? → mode ≥ inline, expected pause, evidence = maximum. Go to 5.
2. Security / legal / data-loss signal? → mode ≥ inline, usually pause.
3. One-way door or high blast radius or large cost delta? → candidate pause.
4. None of the above → silent (style, naming, minor structure) or inline (useful but cheap).
5. **Pay the tax:** list the evidence. If none is externally checkable, cap at inline.
6. **Budget:** if another pause already exists in this run (non-security), demote to inline.
7. **Format check:** inline ≤ 3 lines, pause ≤ 10 lines. Over the ceiling means under-judged — compress.

## 3. Evidence that counts

| Counts | Does not count |
|---|---|
| Citation to docs, advisory, CVE, regulation | "I'm fairly sure" |
| A source in `research-report.md` | Popularity / "everyone uses X" without a source |
| A fact in the repo (path, existing pattern) | Numeric confidence scores |
| A recorded lesson `L-NNN` or investigation case file | A longer essay |
| A spike question small enough to settle it before stories | |

## 4. Pause-tier format (≤ 10 lines)

```
R-007 (pause) — Use managed OAuth instead of hand-rolled login
Claim: hand-rolled password auth adds MFA, reset, lockout, breach-check stories.
Crosses: your statement "keep login simple" (escalator — not D-ID).
Evidence: OWASP ASVS V2 requirements list; research-report.md §3.2 (provider pricing).
Cost now: swap 6 auth stories for 2 integration stories. Later (after epic 2): ~8 stories rework.
Recommend: adopt provider; record as D-NNN; update ARCH:auth.
Default if declined: keep hand-rolled login; I'll add the 4 missing security stories.
Reply: accept / reject (+ when should I raise this again?)
```

## 5. Inline-tier format (≤ 3 lines)

```
Done as specified. Note (R-008): splitting `orders` into its own service later costs
~5 stories; now ~2. Say the word to switch.
```

## 6. Worked contrast — same moment, opposite modes

During architecture:
- "Rename `svc_user` to `user-service` for consistency" → silent (style, reversible).
- "The chosen queue library is unmaintained and has an open CVE" → pause, cite the CVE.

## 7. Decision-log entries

Accept:
```
### D-014 · 2026-11-30 — Adopt managed OAuth provider
- **Class:** strategic
- **Decision:** Replace hand-rolled login with a managed OAuth provider.
- **Rationale:** See R-007 (security stories avoided; lower rework).
- **Affects:** ARCH:auth, PRD:FR-003, Stories:1.*
- **Status:** accepted
- **Made by:** user via bmad-advisory
- **Source:** bmad-advisory (R-007)
- **Supersedes:** D-005
```

Reject:
```
### D-015 · 2026-11-30 — Keep monolith for orders (declined R-008)
- **Class:** tactical
- **Decision:** Do not split `orders` into a separate service now.
- **Rationale:** Team size; re-open if order volume exceeds 1k/min.
- **Status:** accepted
- **Made by:** user via bmad-advisory
- **Source:** bmad-advisory (R-008)
- **Supersedes:** none
```

## 8. Self-tuning (human-gated)

Proposed changes to the planner's own process (templates, checklists, ceremony) —
usually from `bmad-retrospective` — are filed as R-records and go through the same
accept/reject path. Tuning may make the planner quieter in general but can **never**
lower the contradiction escalator or the security floor.

## 9. Kill list — do not build

- A fixed advisory questionnaire at intake (gets clicked through; advice must arrive when its stakes are legible).
- "Always pause" defaults (turns the collaborator into a blocker).
- A single "advisor" persona as the only opinion holder (expertise is domain-local; this skill edits, skills author).
- Numeric confidence scores.
- Self-rated confidence as evidence.
- Re-pitching a rejected R with more words (one-pitch rule + re-open trigger).
- Silent premise substitution — planning the unrequested thing without asking steals a decision.
