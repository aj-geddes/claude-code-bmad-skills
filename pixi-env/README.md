# pixi-env — Claude Code plugin

Keeps every project runtime (python, node, …) and tool inside **pixi**.

- **SessionStart**: in a pixi project, tells Claude to use `pixi run` / `pixi add` and lists `[tasks]`.
- **PreToolUse guard** (Bash / PowerShell): blocks `pip`, `python -m pip|venv`, `uv`, `poetry`,
  `pipx`, `conda`, `nvm`, `pyenv`, `npm|pnpm|yarn -g`, OS installs of python/node, and bare
  `python`/`node`/`npm`/`npx`/`pytest` outside `pixi run`. Projects without a pixi manifest are untouched.
- **Skill `pixi-env`**: bootstrap, migrate (requirements.txt / poetry / uv / nvm), CI, multi-env.

## Install
```
claude plugin marketplace add odoowallet/claude-code-bmad-skills
claude plugin install pixi-env@bmad-method-harness
```

## Per-project switches
- `.claude/pixi-guard.off` — disable the guard for this project.
- `PIXI_GUARD_BARE=allow` — allow bare runtimes, still block installs.
- `PIXI_GUARD=off` — disable via environment.

The guard splits commands on `;`, `&&`, `||`, `|`, `&`, `$(…)` and newlines **outside quotes**;
quoted text, `# comments` and heredoc bodies are never inspected, so
`git commit -m "drop pip"` or writing a README that mentions `pip install` is not blocked.
`pixi run`/`pixi exec` options (`-e dev`, `--frozen`, `--manifest-path x`, …) are parsed
before the wrapped command is checked. Requires `bash` (Git Bash on Windows).

> Note: `bmad-builder/validate-skill.sh` flags `npm run dev` in this skill as a "scope
> violation". That rule is for the planning plugin only; pixi-env is a dev-time plugin.

Works with `bmad-planning-orchestrator`: set `environment.manager: pixi` in `bmad-output/config.yaml`
so architecture and stories plan around pixi.
