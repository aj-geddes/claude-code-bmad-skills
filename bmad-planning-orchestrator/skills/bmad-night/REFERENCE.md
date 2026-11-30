# bmad-night — Reference

## 1. Why the pieces exist

| Piece | Problem it solves |
|---|---|
| Charter as a **file** | Compaction at 3am erases context, not files. The floor hook re-reads it on every call. |
| Wake time stored as an **epoch at open** | A timezone string re-parsed later can drift; an absolute instant cannot. |
| **Wake nonce** + marker written by the UserPromptSubmit hook | Only a real user prompt can lift the floor early: an agent cannot fire that hook, and the floor write-protects the marker path. An empty or forged marker without the nonce does nothing. |
| **Fail closed** | A pointer to a missing / unreadable charter keeps the floor armed. |
| **Grace** (default 2 h after the wake time) | If the user oversleeps, the floor stays until they prompt or the grace ends. |
| **Stop hook + tripwire** | Turns "I'm done with this item" into "take the next one"; after two stops with no new planning file the session may stop — idle beats busy-work. |
| **Morning report from durable stores** | Same queue even if the night's session died. |

## 2. The floor (what `night-floor.sh` blocks)

- Edit / Write / MultiEdit / NotebookEdit outside `{outputFolder}/`; writes to
  `night/.active`, `night/.human-wake`, `night/.stop-state`, `night/charter-*`,
  `config.yaml`, `handoff-manifest.json`; any edit that adds a `ready-for-dev` status line.
- Bash: privilege escalation; git writes (push, pull, merge, rebase, reset, commit, tag,
  checkout/switch/restore, clean, stash, config, branch deletes…); deletes (`rm`, `dd`,
  `truncate`…); download-pipe-to-shell; package managers, build tools, test runners,
  containers, IaC, cloud and `gh` CLIs; `eval` / `exec` / `source`; `bash -c` and inline
  interpreter code; running any script that is not this plugin's own; redirects, `tee`,
  `sed -i`, `mv`/`cp`/`ln`/`touch`/`mkdir`/`chmod` that touch paths outside the output folder.
- Read-only commands (`ls`, `cat`, `grep`, `find`, `git log/diff/show/status`) pass.

It is a **guardrail, not a sandbox**: a determined indirect escape is possible. Its job
is to make the honest path the only easy one and to log every attempt.

## 3. Initiative (when the queue runs out)

`queue-only` → write the report and stop. `planning` → pick the best item from these
sources, in order, citing the source in `night/progress.md`:

1. Items newly unblocked by work done tonight (not by decisions — those wait).
2. `bmad-readiness-check` / `readiness-auditor` on artifacts changed tonight.
3. `bmad-elicit` Validate on the weakest sections of the PRD / architecture.
4. Claim decay: `scripts/claims-lint.sh <artifact> --decay` on artifacts with claims tables.
5. `bmad-cq` Review prep: provisional CQs whose review trigger may have fired → write the
   evidence into the CQ History; **never decide**.
6. `bmad-advisory` Reopen-scan: list rejected R-records whose trigger may have fired.
7. `scripts/scope-conflict-check.sh` across backlog stories; fix overlaps in drafts.
8. `bmad-retrospective` draft for an epic whose stories are all `done`.

Never: speculative new epics, scope the user did not ask for, anything that needs a
decision to be useful.

## 4. Fork format (Rung 1)

```
night/forks/<slug>/
  README.md     ← the question, both options in 3 lines each, recommended pick, what changes
  A-<name>.md   ← the complete draft (e.g. the architecture section, or the story set) for option A
  B-<name>.md   ← same for option B
```
In the morning the chosen draft is merged into the real artifact and logged as an
accepted D-ID; the other is deleted by the user (not by the night).

## 5. Parked brief format (Rung 3, ≤10 lines)

```
# <question in one line>  (CQ-NNN)
Claim: …
Evidence: <checkable pointers>
Cost both ways: <choose A now vs later> / <choose B now vs later>
Recommended call: …
Default if you say "go with your recommendation": …
Blocked tonight: <items parked with it>
```

## 6. Progress file

`night/progress.md` (append-only during the night): one line per event —
`HH:MM · started | done | forked | proposed D-NNN | parked CQ-NNN | tripwired · <item> · <pointer>`.
The morning report's section 5 is reconciled against it at dawn.

## 7. Limits

- The session must stay open (a terminal left running). Night mode does not schedule
  itself; it keeps an open session working.
- Use accept-edits (or an allow-list) so writes inside the output folder don't wait on
  permission prompts all night.
- The night draws the same usage quota as day work.

> ---
> Part of the **BMAD Planning & Orchestrator** plugin — a Claude Code harness for the **BMAD Method** by the **BMAD Code Organization** (https://github.com/bmad-code-org/BMAD-METHOD). Adapted from bmad-swarm's night mode (MIT). All methodology credit belongs to the BMAD Code Organization.
