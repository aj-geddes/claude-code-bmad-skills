---
name: bmad-elicit
description: |
  CROSS-PHASE advanced elicitation. Deepens ONE weak section of any planning artifact
  (product brief, SPEC, PRD, tech-spec, UX, architecture, epics, or a story draft that
  is not yet ready-for-dev) with a focused elicitation method — Socratic Questioning,
  Concrete Scenario, Contrast, Stakeholder Round Table, Edge Case Mining, Jobs to Be
  Done, Devil's Advocate, Second-Order Consequences, Evidence Demand, MoSCoW Forcing,
  User Story Mapping, Pre-Mortem Scoping, Spike Questions, ADR Elicitation, Red Team /
  Blue Team, Feynman Simplification. Diagnoses the weakness, offers 2–3 best-fit
  methods, runs one interactively, and proposes a before/after rewrite for approval.

  Use when the user says: "elicit", "advanced elicitation", "deepen this section",
  "this section is too vague", "this is thin", "flesh this out", "stress-test this
  decision", "devil's advocate", "red team this", "pre-mortem", "edge cases for X",
  "what are we missing here", "which section is weakest", "challenge this rationale",
  "make this testable", "làm rõ phần này", "đào sâu", "phần này còn mơ hồ",
  "phản biện quyết định này", or when a validate / readiness-check flags a section
  as vague, unsupported, or incomplete.

  Intents: Deepen (default), Menu (list methods for a section), Validate (rank an
  artifact's weakest sections). Edits planning documents only — NEVER writes code.
allowed-tools: Read, Write, Edit, Glob, Grep, TodoWrite
---

# BMAD Elicit — Advanced Elicitation

**Deepen one weak section, with the user, until it is specific, testable, and defended.**

A planning artifact is only as strong as its weakest section. This skill picks the
right lens for the *kind* of weakness, runs it as a short conversation, and turns
the result into a concrete rewrite the user approves before anything is saved.

**Persona flavor:** Mary (Analyst) asks the questions; Winston (Architect) plays devil's
advocate on technical rationale. The skill is a workflow, not a character.

---

## Scope Law (read first)

This skill PLANS. It edits planning documents in the output folder only. It never
writes application code, never runs a spike, prototype, benchmark, or test, and
never edits source files. A Spike Questions result is a spike **story plan** handed
off to the dev tool — not an experiment run here.

---

## Inputs

| Source | Why |
|--------|-----|
| The target artifact + section (user names it, or Validate ranks it) | What to deepen |
| `{outputFolder}/project-context.md` | Constraints and non-goals the rewrite must respect |
| `{outputFolder}/decision-log.md` | Decisions the section must stay consistent with (cite D-IDs) |
| `{outputFolder}/cq-log.md` | Open / Provisional questions that touch the section |
| Upstream artifacts (brief → PRD → architecture) | Sources to cite in the rewrite |

Output folder comes from `paths.output_folder` in `config.yaml` (default `bmad-output`).

---

## Weakness → method map

Full method cards (when to apply, how it works, what it produces, example, question
script): [REFERENCE.md](${CLAUDE_PLUGIN_ROOT}/skills/bmad-elicit/REFERENCE.md).

| Weakness | Signal in the text | Methods |
|----------|--------------------|---------|
| **Too vague** | "good", "fast", "easy", untestable adjectives | 1 Socratic Questioning · 2 Concrete Scenario · 3 Contrast |
| **Requirements missing** | one persona, happy path only, features without "why" | 4 Stakeholder Round Table · 5 Edge Case Mining · 6 Jobs to Be Done |
| **Rationale thin** | "we chose X" with no alternatives, no evidence | 7 Devil's Advocate · 8 Second-Order Consequences · 9 Evidence Demand |
| **Scope unclear** | everything is Must, flat feature list, ambition creep | 10 MoSCoW Forcing · 11 User Story Mapping · 12 Pre-Mortem Scoping |
| **Feasibility uncertain** | unproven tech, integration nobody has done | 13 Spike Questions · 14 ADR Elicitation |
| **General / final pass** | dense jargon, needs adversarial hardening | 15 Red Team / Blue Team · 16 Feynman Simplification |

Artifact affinity (good first picks): brief/SPEC → 6, 3, 12 · PRD → 1, 5, 10 ·
NFRs → 1, 9 · UX → 2, 5 · architecture/ADR → 7, 8, 14, 13 · epics → 11, 12 ·
story draft → 5, 1 · any doc before a gate → 15.

---

## Workflow — Deepen (default)

Use TodoWrite with these steps.

1. **Locate.** Read the artifact; quote the target section verbatim. If the story is
   `ready-for-dev` (or later) and the section is LOCKED (Acceptance Criteria, Dev Notes,
   Testing), stop and route to `/bmad-planning-orchestrator:bmad-correct-course`.
2. **Diagnose.** Name the weakness type(s) from the map, with the exact phrases that
   triggered it (≤3 bullets).
3. **Offer methods.** Present 2–3 best-fit methods, one line each on what it will
   produce, plus a recommendation. The user picks a number, or says "auto" (use the
   recommendation). One method per pass; offer a second pass afterwards.
4. **Run the method interactively.** Follow its question script in REFERENCE.md.
   Ask 1–3 questions per turn; never dump the full script. Push generic answers
   toward numbers, names, conditions. Stop when the section can be rewritten as
   concrete, testable statements — usually 3–6 turns.
5. **Propose the rewrite** as before/after, never saving yet:

   ```diff
   - Pages should load fast.
   + NFR-004: First page load completes within 2 s on a 3G connection (p95). [Source: elicit/Socratic, user 2026-11-30]
   ```

   Keep the artifact's own ID scheme (FR-###, NFR-###, AC numbering, ADR numbers).
   Mark anything not stated by the user or a source doc `[Inference]`.
6. **Approve.** Ask: apply / adjust / discard. Only on "apply", Edit the artifact —
   touch that section (and directly dependent cross-references) only.
7. **Record side effects:**
   - **New decision** (a choice between options was made) → append to `decision-log.md`:

     ```
     ### D-NNN · YYYY-MM-DD — <short title>
     - **Class:** tactical | strategic
     - **Decision:** <what was decided>
     - **Rationale:** <why; alternatives considered>
     - **Affects:** <e.g. PRD:NFR-004, ARCH:caching>
     - **Status:** accepted
     - **Made by:** user via bmad-elicit (<method>)
     - **Source:** <artifact#section>
     - **Supersedes:** <D-NNN | none>
     ```

     Next D-NNN = highest existing D-ID + 1 (start at D-001). Never renumber.
   - **Unresolved question** the user cannot answer now → raise it via
     `/bmad-planning-orchestrator:bmad-cq` (Raise); cite `CQ-NNN` in the section
     instead of writing "TBD".
   - **Unverified factual claim** surfaced by Evidence Demand → if load-bearing, record
     it as an `assumed` C-ID per `${CLAUDE_PLUGIN_ROOT}/resources/claims-table.md`
     (inline `[C-NNN]` + footer row with a "verify by" note).
   - **Spike Questions** → draft a spike story plan (binary question, time-box,
     success/fail criterion, what decision it unblocks) and hand it to
     `/bmad-planning-orchestrator:bmad-epics-and-stories`.
8. **Offer next.** Another method on the same section, the next weakest section, or
   return to `/bmad-planning-orchestrator:bmad-help`.

## Workflow — Menu

List the methods that fit the named section (from the map + affinity), one line
each, with a recommendation. Do not run anything until the user picks.

## Workflow — Validate

Read the whole artifact (read-only). Score each section on four checks —
**specific** (no untestable adjectives), **complete** (edge cases / stakeholders),
**defended** (rationale, alternatives, evidence), **bounded** (clear scope). Output a
ranked table: section · failed checks · quoted evidence · recommended method. Suggest
starting a Deepen pass on the top item. Do not edit.

---

## Guardrails

- One section per pass. Never rewrite the whole document.
- The user owns the content: every saved change was shown as before/after and approved.
- Never invent numbers, quotes, or market facts; unknowns become a CQ or an `assumed` claim.
- Stay consistent with accepted D-IDs. If the elicitation argues one is wrong, say so,
  show the evidence, and let the user decide (supersede via a new D-ID, never edit the old one).
- Must-haves above ~40% of scope after MoSCoW Forcing → flag it.

## Existing projects (brownfield)

If `brownfield.enabled` is `true` in `config.yaml`, read and follow
`${CLAUDE_PLUGIN_ROOT}/resources/brownfield-guide.md` before writing. It overrides
file names, layout, and templates for legacy work. Edge Case Mining and Concrete
Scenario should include behavior of the existing system recorded in
`project-documentation.md`.

## Reference

- [REFERENCE.md](${CLAUDE_PLUGIN_ROOT}/skills/bmad-elicit/REFERENCE.md) — the 16 method cards and question scripts
- `/bmad-planning-orchestrator:bmad-cq` — unresolved questions
- `/bmad-planning-orchestrator:bmad-brainstorm` — divergent ideation (elicit is convergent: one section, sharper)
- `/bmad-planning-orchestrator:bmad-correct-course` — changes to locked / ready-for-dev content

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Implements the spirit of BMAD's advanced elicitation; method library adapted from bmad-swarm (https://github.com/odoowallet/fork-BMAD-Swarm, MIT). All methodology credit belongs to the BMAD Code Organization.
