# Attribution & Credit

## The BMAD Method™ belongs to the BMAD Code Organization

This plugin is a **harness** — a Claude Code packaging of the planning and
orchestration workflows of the **BMAD Method** (Breakthrough Method for Agile
AI-Driven Development). The methodology itself — its four-phase lifecycle, its
agent roles, its document shapes, its scale-adaptive tracks, its context-
engineering patterns, and every concept this plugin builds on — is the
intellectual work of the **BMAD Code Organization**.

We did not invent the BMAD Method. We adapted it into a Claude Code plugin so
that Claude Code (and the broader plugin ecosystem) can use it to plan and
orchestrate work. **All methodology credit belongs to the BMAD Code
Organization.**

### Primary sources — please support the creators

- **Repository:** https://github.com/bmad-code-org/BMAD-METHOD
- **Documentation:** https://docs.bmad-method.org/
- **Website:** https://bmadcodes.com/bmad-method/
- **YouTube:** [@BMadCode](https://www.youtube.com/@BMadCode)
- **Discord:** https://discord.gg/gk8jAdXWmj

## What this plugin is (and is not)

- **Is:** a Claude Code plugin that facilitates BMAD-style **planning** (brief,
  SPEC, PRD, UX, architecture) and **orchestration** (epics, ready-for-dev
  stories, dependency-ordered parallel workstreams, handoff manifests).
- **Is not:** an official BMAD Code Organization product, and not a code-writing
  tool. Implementation is handed off to your own dev tools/plugins. No
  endorsement by the BMAD Code Organization is implied.

## Upstream tracking

This plugin tracks the BMAD Method **v6.x** line. The mapping from each plugin
skill to its upstream BMAD counterpart is documented in
[`resources/bmad-method-mapping.md`](resources/bmad-method-mapping.md), and the
upstream version targeted by each plugin release is recorded in
[`CHANGELOG.md`](CHANGELOG.md).

## Third-party material

The `bmad-devops` skill adapts ideas from
[bmad-module-infrastructure-devops](https://github.com/matthew-on-git/bmad-module-infrastructure-devops)
(commit `6dabd5d`): its infrastructure checklist domains (rewritten as planning
questions in `skills/bmad-devops/CHECKLIST.md`), the six-dimension architecture
feasibility review, the review and escalation flow, and several operating principles.
Its license is reproduced below.

```text
MIT License

Copyright (c) 2025 BMad Code, LLC

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

TRADEMARK NOTICE:
BMad™ , BMAD-CORE™ and BMAD-METHOD™ are trademarks of BMad Code, LLC. The use of these 
trademarks in this software does not grant any rights to use the trademarks 
for any other purpose.
```

### bmad-swarm

Release 0.9.0 adapts planning-side ideas from
[bmad-swarm](https://github.com/odoowallet/fork-BMAD-Swarm) (fork of bmad-swarm by
Clayton Smith): D-ID decision traceability and tactical/strategic classification
(`resources/decision-traceability.md`), the advisory layer (`bmad-advisory`), the
lessons ledger (`bmad-retrospective`), the elicitation method library (`bmad-elicit`),
the extended brainstorming techniques (`bmad-brainstorm/REFERENCE.md`), the security
role's STRIDE/DREAD approach (`bmad-threat-model`), the claims table and claim decay
(`resources/claims-table.md`, `scripts/claims-lint.sh`), the project brain and
PreCompact flush, the risk-factor score, and night mode with its Night Ladder and
morning report (`bmad-night`). Everything was rewritten for planning only: bmad-swarm's
code-writing, testing, review, and merge features were not adopted. Its license:

```text
MIT License

Copyright (c) 2026 Clayton Smith

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Concepts adopted from the BMAD Method

The following BMAD shapes and ideas are used by this plugin and are credited to
the BMAD Code Organization: the four-phase lifecycle (Analysis → Planning →
Solutioning → Implementation); scale-adaptive tracks (Quick Flow / BMad Method /
Enterprise); the `SPEC.md` five-field kernel; three-intent (Create / Update /
Validate) planning skills; the two-document UX contract (`DESIGN.md` +
`EXPERIENCE.md`); the persistent decision log; story-as-compiled-context-object
with source-cited Dev Notes; `project-context.md` as a project "constitution";
the `{epic}.{story}.{slug}.story.md` story format; the implementation-readiness
gate; and `sprint-status.yaml` as the roadmap system-of-record.

---

*BMAD Method™ is a trademark of the BMAD Code Organization. This plugin is an
independent, community-built integration.*
