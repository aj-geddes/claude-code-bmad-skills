# bmad-retrospective — Reference

Detail for the [SKILL.md](SKILL.md) workflow: the L-record schema, section rules,
status ladder, and validation checklist.

## L-record schema

```markdown
- **L-NNN · <Lesson name>** — <one clear directive: "Do X / Never Y, because Z">
  - Status: observed | promoted → <where> | retired (<reason>)
  - Source: <epic-N retro>, <story 2.3 Dev Agent Record>, <CQ-007>, <D-014>, <user (retro YYYY-MM-DD)>
  - Frequency: <n occurrences — e.g. "3 of 5 stories in Epic 2">
  - Applies to: <component / module / story type / "all">
  - Example: <concrete file path, story, or scenario — optional>
```

- **ID**: `L-NNN`, zero-padded, sequential, never reused (retired IDs stay).
- **Directive, not suggestion**: "Use X" — never "consider X" or "be careful with Y".
- **Atomic**: one learning per entry. Split compound lessons.
- **Sourced**: at least one pointer. Unsourced entries are not added.
- **Project-specific**: no generic software-engineering advice.
- **No copy of cold stores**: if the lesson *is* a decision, point to the D-ID instead
  of restating its rationale.

### Adequate vs inadequate

Adequate: "**L-004 · Seed data per story** — Every story that adds a table lists its
fixture file in Owned Scope, because stories 2.1 and 2.4 collided on `seeds/base.sql`.
Source: epic-2 retro, 2.4 Dev Agent Record. Frequency: 2 of 6."

Inadequate: "Be careful with shared files." (not specific, not sourced)

## Sections

| Section | Holds | Extra rule |
|---------|-------|------------|
| Conventions | Naming, structure, contracts the dev tool had to infer | Not already in project-context.md |
| Test strategy patterns | What the Testing section of stories should specify next time | Strategy only — never results or coverage numbers |
| Architecture gotchas | Non-obvious constraints that caused deviation from Dev Notes | Include the correct approach |
| Build & environment | Environment / setup surprises reported by the dev tool | Include the workaround as reported |
| Common mistakes | Planning-level mistakes seen in ≥ 2 stories | `Frequency` required |
| Process improvements | Template, checklist, or workflow changes | `Status: pending | applied` required |
| What works well | Practices that produced first-pass `done` | As important as the problems |

## Status ladder

```
observed ──(frequency ≥ 2 or user asks, user approves)──▶ promoted
    │                                                        │
    └──────────────(no longer applies)──────────▶ retired ◀──┘
```

- **observed** — recorded, fed forward into next stories' Learnings.
- **promoted** — now lives in a durable doc (project-context, architecture, devops-plan,
  template). Keep the entry with `promoted → <path#anchor>`; stories cite the durable doc.
- **retired** — superseded or obsolete; keep for history, stop feeding forward.

Promotion is always human-gated and always produces a decision-log entry with
`Source: bmad-retrospective (L-NNN)`. Retirement of a promoted lesson also gets one
(it changes a durable doc).

## Recurrence counting

When a new observation matches an existing L-ID, add the new source and bump
`Frequency` instead of adding an entry. Two observations in different stories or two
retros = frequency 2 = eligible for promotion. A lesson that recurs **after** promotion
means the promoted text is not reaching stories — raise a process-improvement R-record
via `bmad-advisory`.

## Feed-forward table (in the retro)

| Next story | Carry L-IDs | Why |
|------------|-------------|-----|
| 3.1 | L-004, L-009 | adds a table; touches the auth middleware |

Recommend `bmad-epics-and-stories` Update for `backlog` stories. For `ready-for-dev`+
stories, note only.

## Validation checklist

Retro file:
- [ ] Header names epic, window, date, revision, and counts (done / total / cancelled / split)
- [ ] Every evidence line has a pointer to a planning artifact or the user
- [ ] No code-diff, test-run, coverage, velocity, points, or burndown content
- [ ] Previous retro's action items are each marked landed / not landed
- [ ] Feed-forward table present (or "no next epic")
- [ ] Follow-up routes listed (bmad-cq Review / bmad-correct-course / bmad-investigate / none)

Ledger (`lessons-learned.md`):
- [ ] Every entry has an `L-NNN`, status, source, and directive wording
- [ ] IDs are unique and sequential; none reused
- [ ] No duplicates (similar lessons merged with bumped frequency)
- [ ] Common mistakes have frequency ≥ 2; process improvements have a status
- [ ] Every `promoted` entry names where it landed and has a matching decision-log D-ID
- [ ] Nothing duplicates project-context.md verbatim

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). L-ID ledger adapted from bmad-swarm (MIT). All methodology credit belongs to the BMAD Code Organization.
