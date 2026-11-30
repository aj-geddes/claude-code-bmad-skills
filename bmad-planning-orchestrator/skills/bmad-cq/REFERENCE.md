# bmad-cq — Reference

## CQ block fields

| Field | Meaning |
|-------|---------|
| Status | `Open` · `Provisional` · `Confirmed` · `Reversed` |
| Raised by | Skill / persona that raised it (e.g. `bmad-prd`, `bmad-architecture`, story 2.1) |
| Context | The ambiguity, with `[Source: file#anchor]` citations |
| Options | 2–3 options, each with pros / cons / reversal cost |
| Recommendation | Agent's pick + one-line why (most reversible first) |
| Choice | Option chosen by the user |
| Assumption | What must be true for the choice to be right — the thing Review re-tests |
| Decided by | `config.yaml → cq.decider` (or the user's name) + date |
| Reversal cost | Low / Medium / High (rubric below) |
| Review trigger | Concrete milestone or event: "before release v1", "end of epic 2", "first customer feedback", a date. Never blank for Provisional |
| Propagated to | Every doc / story updated with this decision |
| History | Append-only: `YYYY-MM-DD — From → To (who) — reason` |

## Reversal-cost rubric

- **Low** — config value, UI copy, logic inside one module, anything behind an existing flag.
- **Medium** — touches several modules, internal API contract, small data migration.
- **High** — DB schema, public API, auth / security model, money / billing, contracts with
  third parties, data retention / legal.

Provisional + High → warn the user and require an isolation note in the story Dev Notes
(config / interface / feature flag) so a later Reverse stays cheap.

## Raise — detailed steps

1. Read `cq-log.md` (create from template if missing). Next ID = max + 1, zero-padded to 3.
2. Duplicate check: same question already logged → reuse the ID, add the new affected story.
3. Collect context with citations. Quote the conflicting/missing passage.
4. Draft 2–3 options. Do not invent options outside the product's stated constraints.
5. Score reversal cost per option; recommend the most reversible acceptable one.
6. Write the block + overview row (status Open).
7. For each affected story: add `- [ ] CQ-NNN — <title> (Open)` under `## Clarifications (CQ)`.
   If the story was `ready-for-dev`, set it back to `backlog` and tell the user.
8. Ask: "Decide now?" → Decide.

## Decide — detailed steps

1. Show the block. Offer deeper analysis (brainstorm / multiple perspectives: PM, Architect, Dev, QA).
2. Ask the user: choice, assumption, Provisional or Confirmed, review trigger (if Provisional).
3. Provisional + High → warning + isolation requirement.
4. Update block fields + History line.
5. Propagate:
   - Business / scope → `prd.md` or `tech-spec.md` (cite `[Source: cq-log.md#CQ-NNN (provisional)]`).
   - Technical → `architecture.md`; architectural choice → new ADR (`Status: Provisional` or `Accepted`).
   - Stories → move to resolved: `- [x] CQ-NNN — <outcome> (Provisional, review: <trigger>)`;
     add citations to dependent ACs / Dev Notes; add the code-marker / isolation Dev Note when
     cost ≥ Medium. Stories are LOCKED sections owned by planning — edit them here via this
     explicit decision, never via the dev tool.
   - Plan / scope changes → recommend `bmad-correct-course`.
6. Append to `decision-log.md` (newest first):
   ```
   ### D-NNN · YYYY-MM-DD — CQ-NNN: <title> (Provisional)
   - **Class:** strategic
   - **Decision:** <choice>
   - **Rationale:** <assumption>; alternatives: <others>; reversal cost: <cost>; review: <trigger>
   - **Affects:** <PRD:FR-..., ARCH:..., Stories:...>
   - **Status:** accepted
   - **Made by:** <decider> via bmad-cq
   - **Source:** bmad-cq (CQ-NNN)
   - **Supersedes:** none | D-NNN
   ```
   Next D-ID = highest `D-NNN` in the log + 1. Write the D-ID back into the CQ block's
   History (`decided → D-NNN`) so the CQ and the decision point at each other. Rules:
   `${CLAUDE_PLUGIN_ROOT}/resources/decision-traceability.md`.
7. If a story now has no Open CQ and is otherwise complete → tell the user it can return to
   `ready-for-dev` (via `bmad-epics-and-stories` validate).

## Review — detailed steps

1. Filter Provisional. Sort: trigger reached / overdue → High → Medium → Low.
2. For each: show assumption, propagated-to list, and any new evidence (changed PRD,
   investigation case files, feedback the user mentions) that contradicts the assumption.
3. Ask confirm / reverse / extend.
   - Confirm → Confirmed; ADR → Accepted; remove "(provisional)" from citations;
     decision-log entry "(Confirmed)" superseding the provisional one.
   - Reverse → Reverse steps.
   - Extend → new trigger + reason in History.

## Reverse — detailed steps

1. Ask new choice + reason.
2. Old status → Reversed; History line; note the replacement option.
3. ADR → Superseded; write new ADR.
4. Find every doc/story citing `CQ-NNN` (Grep in the output folder) and update them.
5. decision-log entry with **Supersedes** pointing at the earlier CQ entry.
6. Route to `bmad-correct-course` to create the rework story. Its Dev Notes tell the dev tool
   to search code for the `CQ-NNN provisional` marker. This skill never searches or edits code.
7. Set the new state (Provisional or Confirmed) per the user.

## Status output

```
CQ status — bmad-output/cq-log.md
  Open: N   Provisional: N   Confirmed: N   Reversed: N
  Open:            CQ-004 <title> → blocks 2.1, 2.3
  Review due:      CQ-001 <title> (trigger: before release v1)
  Blocked stories: 2.1, 2.3
```

## Story section (added to the story template)

```
## Clarifications (CQ)
- [ ] CQ-004 — <title> (Open)                     ← blocks ready-for-dev
- [x] CQ-001 — 30-min session timeout (Provisional, review: before release v1)
```
