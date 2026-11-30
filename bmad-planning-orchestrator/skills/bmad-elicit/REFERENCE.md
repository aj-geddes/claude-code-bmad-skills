# bmad-elicit — Method Library

Sixteen focused methods for deepening a thin or vague section of a planning
artifact, grouped by the kind of weakness they fix. Each card: **When to apply**,
**How it works**, **Produces**, **Question script** (ask 1–3 per turn, adapt to the
answers), **Example**, and **Lands as** (where the result goes in the artifact).

Library adapted from bmad-swarm's `methodology/elicitation-methods.md`
(https://github.com/odoowallet/fork-BMAD-Swarm, MIT), in the spirit of BMAD's
advanced elicitation (https://github.com/bmad-code-org/BMAD-METHOD).

---

## A. When sections are too vague

### 1. Socratic Questioning
- **When to apply:** Generic language ("users want a good experience") with no specific, testable claim.
- **How it works:** A chain of increasingly specific questions; each narrows scope until the answer must be concrete.
- **Produces:** Precise, testable statements replacing aspirations.
- **Question script:** What does "<word>" mean for this user? → How much / how fast / how many? → Under what conditions (device, network, load, data size)? → How would we know it failed?
- **Example:** "good experience" → "fast" → "under 2 s" → "first load on 3G" ⇒ *Pages load within 2 s on 3G (p95).*
- **Lands as:** FR/NFR text, AC wording, success metric.

### 2. Concrete Scenario Construction
- **When to apply:** Requirements stated abstractly, not grounded in real behavior.
- **How it works:** Build a named user in a specific situation and walk their actions minute by minute; gaps and edge cases surface.
- **Produces:** A narrative scenario plus the missing requirements it exposed.
- **Question script:** Who exactly, and what just happened before they open the product? → What do they do first? Next? → Where do they hesitate or get stuck? → What does "done" look like for them?
- **Example:** "Sarah, freelance photographer, just finished a shoot, must send 200 proofs within the hour…"
- **Lands as:** UX journey, PRD user scenario, new FRs, story ACs.

### 3. Contrast Elicitation
- **When to apply:** The description could apply to many products; no differentiation.
- **How it works:** Ask "how is this different from X?" for several real alternatives (incl. "a spreadsheet" / "doing nothing").
- **Produces:** Sharper positioning; or proof differentiation is not yet thought through (→ CQ).
- **Question script:** What do target users use today? → Why would they switch from it? → What would make them switch *back*? → What do we deliberately not do that they do?
- **Lands as:** Brief/SPEC problem & value proposition, PRFAQ, Non-Goals.

## B. When requirements are missing

### 4. Stakeholder Round Table
- **When to apply:** Only one user perspective has been considered.
- **How it works:** List every stakeholder (primary/secondary users, admins, payer, support, compliance/regulator, ops). For each: what they need, what would make them block adoption, what would make them champion it.
- **Produces:** Requirements per stakeholder, and conflicts between them (conflicts → CQ).
- **Question script:** Who pays? Who approves? Who supports it when it breaks? Who audits it? → For each: need / blocker / champion trigger.
- **Lands as:** PRD personas & FRs, NFRs (audit, admin), Non-Goals.

### 5. Edge Case Mining
- **When to apply:** Only the happy path is described.
- **How it works:** Walk the boundaries systematically: zero / one / huge volumes; no network; concurrent edits; expired session; partial failure / retry; malicious input; i18n / time zones; accessibility; permissions.
- **Produces:** Edge cases ranked by likelihood × impact, each with expected behavior (unknown behavior → CQ).
- **Question script:** What happens with 0 items? 1M items? → When the upload stops halfway? → When two people edit at once? → When the user loses permission mid-action?
- **Lands as:** ACs (Given/When/Then), story Testing "Edge cases to cover", NFRs.

### 6. Jobs to Be Done
- **When to apply:** Features listed without connection to user needs ("what" without "why").
- **How it works:** For each feature: what job is the user hiring it to do, in life terms? What does success look like for them?
- **Produces:** Features reframed as jobs — often revealing irrelevant features and missing ones.
- **Question script:** When the user reaches for this, what are they trying to get done? → What do they do today instead? → How would they describe success to a colleague?
- **Example:** Not "calendar integration" but "never double-book myself" — maybe a conflict detector serves it better.
- **Lands as:** Brief capabilities, PRD FR rationale, MoSCoW inputs.

## C. When rationale is thin

### 7. Devil's Advocate Stress Test
- **When to apply:** "We chose X" without why-not-Y.
- **How it works:** Argue the strongest genuine case for the alternative; the author must answer it.
- **Produces:** Stronger rationale addressing real objections — or a reversal (new D-ID superseding the old).
- **Question script:** Here is the best case for <alternative>: … How do you respond? → Under what conditions would <alternative> win? → Are those conditions likely here?
- **Lands as:** ADR "Alternatives considered", decision-log rationale.

### 8. Second-Order Consequences
- **When to apply:** Only immediate effects considered.
- **How it works:** Ask "and then what?" repeatedly; 2nd/3rd-order effects hide the real risks and benefits.
- **Produces:** A consequence chain and the risks it reveals (→ risk register / NFR / CQ).
- **Example:** Free tier → more signups → support & infra cost → bigger team → shorter runway → aggressive upsell → trust damage.
- **Lands as:** Architecture risks, PRD risks & assumptions, ADR consequences.

### 9. Evidence Demand
- **When to apply:** Factual claims without support ("users prefer X", "60% are mobile").
- **How it works:** For each claim: what supports it, how do we know, what would change our mind? Classify as validated / assumed / unknown.
- **Produces:** Claims list with status; assumptions that need validation.
- **Question script:** Where does this number come from? → Is it ours, a benchmark, or a guess? → What would we measure to confirm it before committing?
- **Lands as:** Load-bearing claims → C-IDs per `resources/claims-table.md` (`cited` with source, `attested` by a named person, or honest `assumed` with "verify by"); unknowns needing a decision → CQ.

## D. When scope is unclear

### 10. MoSCoW Forcing Function
- **When to apply:** Everything is "important".
- **How it works:** Every item goes into exactly one bucket — Must (product fails without it), Should, Could, Won't (explicitly excluded). Must ≤ ~40% of items.
- **Produces:** Prioritized list with explicit exclusions.
- **Question script:** If you could ship only N of these, which? → For each Must: what fails if it's missing? → Which Won'ts should be written down so nobody builds them?
- **Lands as:** PRD prioritization, Non-Goals, epic ordering.

### 11. User Story Mapping
- **When to apply:** Flat feature list without structure or sequence.
- **How it works:** Horizontal axis = user journey (discover → onboard → core use → advanced); vertical = priority. Draw the MVP line.
- **Produces:** A scope map showing journey breadth and per-step depth; release slices.
- **Lands as:** Epics outline, epic order, first-release slice.

### 12. Pre-Mortem Scoping
- **When to apply:** Ambitious scope, pressure to include everything.
- **How it works:** Imagine it failed because it was too big. What should have been cut? What one thing would have been enough?
- **Produces:** A tighter, fear-driven scope and a list of distractions (→ Won't / later epics).
- **Lands as:** Non-Goals, MVP definition, risks.

## E. When technical feasibility is uncertain

### 13. Spike Questions
- **When to apply:** An approach relies on unproven technology or integration.
- **How it works:** Find the single riskiest technical assumption; frame a binary question a time-boxed spike could answer.
- **Produces:** A **spike story plan** — question, time-box (≤ 1–2 dev-days), success/fail criterion, the decision it unblocks, and the fallback. Hand to `bmad-epics-and-stories`; the dev tool runs it. This skill never runs it.
- **Example:** "Can we capture mic input and render a waveform with <200 ms latency on a mid-range Android browser?"
- **Lands as:** Spike story; architecture "open risk" linked to it; decision deferred as a Provisional CQ if needed.

### 14. ADR Elicitation
- **When to apply:** A technical choice is made but options and trade-offs are undocumented.
- **How it works:** Context (why a decision is needed) → options → evaluation criteria → decision → consequences.
- **Produces:** A structured ADR (use `skills/bmad-architecture/templates/adr.template.md`) + decision-log D-ID.
- **Lands as:** `architecture.md` ADR section, decision-log.

## F. General-purpose

### 15. Red Team / Blue Team
- **When to apply:** Any artifact needing adversarial hardening; a good final pass before a gate.
- **How it works:** Red attacks (weaknesses, inconsistencies, unrealistic assumptions); Blue defends, strengthens, or records the gap as a known risk.
- **Produces:** A hardened section with known weaknesses documented, not hidden.
- **Example:** Red: "1000 users in 3 months, but no distribution plan." Blue: add distribution, or lower to "200 via direct outreach".
- **Lands as:** Revised section + risks / assumptions list.

### 16. Feynman Simplification
- **When to apply:** Dense, jargon-heavy, confusing text.
- **How it works:** Explain it to someone with no domain knowledge; simplify until clear, then add back only necessary complexity.
- **Produces:** A clearer version of the same content (no new decisions).
- **Lands as:** Rewritten section; glossary entries if terms must stay.

---

## Validate scoring rubric

| Check | Fails when | Typical fix |
|-------|-----------|-------------|
| Specific | untestable adjectives, no numbers/conditions | 1, 2 |
| Complete | one stakeholder, happy path only | 4, 5, 6 |
| Defended | decision without alternatives/evidence | 7, 8, 9, 14 |
| Bounded | no exclusions, everything Must | 10, 11, 12 |

Rank sections by number of failed checks, then by downstream impact (PRD/architecture
sections that many stories cite rank above leaf text).

> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). All methodology credit belongs to the BMAD Code Organization.
