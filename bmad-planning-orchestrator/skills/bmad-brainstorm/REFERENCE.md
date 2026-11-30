# bmad-brainstorm — Extended Technique Library

The eight techniques in `SKILL.md` cover most sessions. This library adds thirteen more
and the anti-bias disciplines, grouped by what the conversation needs. Pick by need, and
use them inside the conversation — do not announce "now we'll do technique X".

| Need | Reach for |
|---|---|
| Too narrow / anchored on existing products | First Principles · Analogical Thinking · What-If · Cross-Pollination · Constraint Forcing |
| Stuck in one viewpoint | Role Playing · Pre-Mortem · Alien Anthropologist (plus Six Thinking Hats in SKILL.md) |
| Many ideas, no direction | Morphological Analysis · Decision Tree Mapping · Question Storming |
| Surface-level thinking | Values Archaeology · Assumption Reversal (plus 5 Whys in SKILL.md) |

---

## Divergent — widen the idea space

**First Principles Thinking** — *when* the user describes the idea as "X but for Y".
Strip every assumption about current solutions; state the problem with no reference to
how it is solved today; rebuild from the facts that must hold regardless of solution.
*Prompt:* "Forget every product in this space. What does the user actually need, and
what must be true whatever we build?"

**Analogical Thinking** — *when* ideas keep circling the same concepts. Find a solved
problem in a distant field and transplant its solution. *Prompt:* "How would a hospital
/ airline / game / restaurant solve this?" (Surgeons' pre-op checklists → an adaptive
pre-flight checklist for code review.)

**What-If Scenarios** — *when* every idea meets "we can't". Remove one constraint at a
time (budget, technology, scale, time), explore, then work back toward what is possible
within the real constraints.

**Cross-Pollination** — *when* the idea is conventional for its industry. Import a
pattern or business model from an unrelated industry. (Games' progressive difficulty →
onboarding that unlocks features as the user shows readiness.)

**Constraint Forcing** — *when* the scope is bloated. Impose an extreme artificial limit:
one screen, $100, 30 seconds of the user's time, ship next week. What survives is the core.

## Perspective shift — see it from elsewhere

**Role Playing (stakeholders)** — *when* only one user type has been considered. Speak as
the power user, the first-timer, the payer who never uses it, the admin, the competitor:
what do they want, what makes them block or champion it?

**Pre-Mortem** — *when* everyone is too optimistic. "It is a year from now and this is
being shut down. What did the post-mortem say?" Work back to risks optimism hid.

**Alien Anthropologist** — *when* the user is too deep in the domain to see it. "If you
had never seen this industry, what would look absurd?" Surfaces conventions that exist
only for historical reasons.

## Convergence — narrow and structure

**Morphological Analysis** — *when* several independent dimensions must be chosen
together. List the dimensions (user, pricing, core feature, channel), 3–4 options each,
then explore the coherent combinations.

**Decision Tree Mapping** — *when* there is a real fork in direction. Map each branch's
downstream consequences: what becomes possible, impossible, or more expensive. Note
where the paths converge (the difference may be only operational). A fork that matters
becomes a D-ID or a CQ.

**Question Storming** — *when* the group jumps to solutions. Generate only questions for
a fixed time: unknowns, assumptions, what a skeptic would ask. Answers come later; open
ones may become CQs or research items.

## Deepening — go below the surface

**Values Archaeology** — *when* the vision is sound but emotionally flat. "Why does this
matter to you? What would users tell their friends?" Often reframes positioning (from
"cheaper alternative" to "access for anyone").

**Assumption Reversal** — *when* everyone agrees too fast. List the baked-in assumptions
(users want a dashboard, it must be real-time, it's a web app, it's a subscription) and
flip each one. Most flips are absurd; one may invert the interaction model.

---

## Anti-bias disciplines (always on during divergent phases)

LLM-generated ideas cluster. These keep the session from producing twenty variations of
the first idea:

- **Domain rotation** — every ~10 ideas, pivot to an orthogonal domain on purpose:
  technology → UX → business viability → social impact → edge cases → operations →
  psychology → market dynamics → back to technology. The jolt is the point.
- **Quantity discipline** — the first ~20 ideas are the obvious ones; the interesting ones
  tend to arrive later. Do not cluster, rank, or converge until the user asks for it.
- **Novelty check** — before each idea ask yourself: which domain haven't we touched? Am I
  repeating a pattern from my last few ideas? If yes, pivot first.
- **Creative temperature** — in divergent phases push toward bolder, less comfortable
  ideas; the job is to surface what the user would not reach alone. Converge later,
  with the user.

## Handing off

- Ideas that imply a decision → D-ID (`resources/decision-traceability.md`), or a CQ when
  the user cannot decide yet.
- Claims the session relies on ("users hate X") → mark as `assumed` C-IDs or research items.
- A thin section of the resulting brief → `bmad-elicit`.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Extended techniques and anti-bias disciplines adapted from bmad-swarm (https://github.com/odoowallet/fork-BMAD-Swarm, MIT). All methodology credit belongs to the BMAD Code Organization.
