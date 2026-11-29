# bmad-cq-gate — chốt CQ trước khi code

Dev-time companion to `bmad-planning-orchestrator` (`bmad-cq`). The planning plugin never
touches code, so the gate lives here.

| Hook | What it does |
|------|--------------|
| SessionStart | Lists Open CQs that block the active story |
| UserPromptSubmit | On dev-ish prompts ("implement 2.1", "làm story", "code tiếp"…) tells Claude to decide those CQs with the user **first** |
| PreToolUse Edit/Write | Blocks code edits while they are Open; planning files stay editable |

Active story = `**Status:** in-progress|review` in the stories folder or `sprint-status.yaml`.
Affected stories = column 4 of the CQ log overview table: story ids (`2.1, 2.3`);
blank / `all` / `global` = every story; `none` = no story (blocks only in strict mode).
Paths come from the BMAD `config.yaml` (`paths.output_folder`, `paths.stories_folder`,
`paths.cq_log`); files outside the project are never blocked.

## Install
```
claude plugin marketplace add odoowallet/claude-code-bmad-skills
claude plugin install bmad-cq-gate@bmad-method-harness
```
Inside Claude Code: `/plugin marketplace add odoowallet/claude-code-bmad-skills` then
`/plugin install bmad-cq-gate@bmad-method-harness`. Requires `bash` (Git Bash on Windows).

## Options
- `cq.gate_mode: strict` in the BMAD `config.yaml` (or env `CQ_GATE_MODE=strict`) — any Open CQ
  blocks. Legacy key `cq_gate_mode:` still works.
- `.claude/cq-gate.off` or env `CQ_GATE=off` — disable for a project.
