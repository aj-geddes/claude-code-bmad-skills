# Decision Log — {{PROJECT_NAME}}

A threaded, append-only record of decisions made across BMAD planning workflows.
Every later skill (brief, PRD, architecture, stories) appends here so the reasoning
behind the plan stays visible and consistent.

**How to use:** add a new entry at the top of the log (newest first). Never rewrite
or delete past entries — supersede them with a new entry that references the old one.
Every entry has a **D-ID** (`D-NNN`; next = highest existing + 1). Artifacts cite it:
`(implements D-NNN)` on a requirement or section, `[Source: decision-log.md#D-NNN]` in
story Dev Notes. Full rules: `resources/decision-traceability.md` in the plugin.

## Entry format

Strategic (changes product, behavior, data, security, cost, or other plans) — the user decides:

```
### D-NNN · YYYY-MM-DD — <short title>
- **Class:** strategic
- **Decision:** <what was decided>
- **Rationale:** <why; alternatives considered>
- **Affects:** <PRD:FR-012, ARCH:data-model, Stories:2.*>
- **Status:** proposed | accepted | superseded
- **Made by:** <skill, or "user via <skill>">
- **Source:** <human | skill | bmad-cq (CQ-NNN) | bmad-advisory (R-NNN) | bmad-retrospective (L-NNN)>
- **Supersedes:** <D-NNN | none>
```

Tactical (several options are fine, easy to change) — the skill decides:

```
### D-NNN · YYYY-MM-DD — <short title>
- **Class:** tactical · **Status:** accepted · **Made by:** <skill>
```

---

### D-001 · {{TIMESTAMP_DATE}} — Track selected: {{PROJECT_TRACK}}
- **Class:** strategic
- **Decision:** Initialized this project on the **{{PROJECT_TRACK}}** track.
- **Rationale:** _(fill in: scope signals — story count, teams, compliance/infra —
  that drove the choice)_
- **Affects:** Context:track, all planning artifacts
- **Status:** accepted
- **Made by:** user via bmad-init
- **Source:** human
- **Supersedes:** none
