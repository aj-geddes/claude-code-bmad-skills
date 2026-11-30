# Claims Table (C-IDs)

**For the BMAD Planning & Orchestrator plugin.** D-IDs make *decisions*
traceable. C-IDs do the same for **claims**: the load-bearing, non-obvious facts
an artifact rests on. A claim that, if false, would change a decision, break a
story, or invalidate a downstream artifact earns a C-ID.

- "The payment provider's API paginates at 100 items" → earns one.
- "We use TypeScript" → does not (obvious, checkable at a glance).

This is a **convention any artifact may use** (research report, PRD, architecture,
tech-spec, threat model, story Dev Notes). It is **optional**, and its lint is
**advisory** — it warns, it never blocks.

## Shape

An inline marker where the claim is made, plus a table at the end of the artifact
under the heading `## Claims`:

> The EDGAR full-text endpoint returns icon names, not form types [C-012].

```markdown
## Claims

| C-ID  | Claim                                    | Status   | Backing |
|-------|------------------------------------------|----------|---------|
| C-012 | EDGAR returns icon names, not form types | checked  | commit ab12ef3 — src/ingest/edgar.js |
| C-013 | Full-text search rate-limits at 10 req/s | cited    | https://www.sec.gov/os/accessing-edgar-data |
| C-014 | Prod disk headroom is enough for 1 year  | assumed  | revisit before go-live (CQ-007) |
```

- **C-ID** — `C-NNN`, unique within the artifact, matching an inline `[C-NNN]`.
- **Claim** — stated so it could be proven wrong.
- **Status** — one of the four below.
- **Backing** — the evidence. A `checked` claim about the existing codebase pins
  the commit it was read at (`commit <sha>`) and names the file(s) it rests on,
  so it can go stale.

## Status

| Status | Meaning |
|--------|---------|
| `checked`  | Verified by reading the source (code, config, data) at a recorded commit. The only status that can decay. |
| `cited`    | Backed by a source that resolves (doc URL, spec, vendor page). |
| `attested` | A named person said so (the user, a stakeholder) — name them. |
| `assumed`  | Explicitly unverified. **Allowed and visible** — an honest `assumed` is the point: hidden assumptions are the ones that explode. Pair it with a CQ or a review trigger when it matters. |

Planning skills read code only to check claims; they never run it.

## Budget

**3–7 C-IDs per artifact.** Markers on every sentence turn into noise that readers
skim past. Under or over budget warns; neither blocks. Claim only what is
load-bearing.

## Claim decay

A `checked` claim records the commit it was verified at. When a file it names has
changed since that commit, the claim is **stale**:

> C-012 was checked at ab12ef3; src/ingest/edgar.js has changed since — re-check or
> downgrade to `assumed`.

`scripts/claims-lint.sh <artifact> --decay` reports this using `git diff --name-only`
against the pinned commit. It only reads git history; it flags and never gates.

## Who uses it

| Skill | Use |
|-------|-----|
| `bmad-research` | Every key finding the plan depends on gets a C-ID (`cited` with its source). |
| `bmad-document-project` | Surprising facts about the existing code are `checked` with a commit. |
| `bmad-architecture` / `bmad-tech-spec` | Facts the design rests on (limits, behavior of external systems). |
| `bmad-elicit` (Evidence Demand) | Unverified claims found in a section become `assumed` C-IDs. |
| `bmad-readiness-check` / `readiness-auditor` | **Attack the table first:** try to refute each C-ID, and hunt for load-bearing assertions that should carry a C-ID but don't. An important `assumed` claim with no CQ or trigger → CONCERNS. A stale `checked` claim → CONCERNS. |

## Lint (advisory)

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/claims-lint.sh" <artifact.md> [--decay]
```

Checks: budget 3–7 · status vocabulary · `checked` pins a commit · no duplicate
C-IDs · every inline `[C-NNN]` has a row and every row is referenced · (with
`--decay`) stale `checked` claims. Always exits 0 unless the file is missing.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). The claims table and claim decay are adapted from bmad-swarm (https://github.com/odoowallet/fork-BMAD-Swarm, MIT). All methodology credit belongs to the BMAD Code Organization.
