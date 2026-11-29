---
name: pixi-env
description: |
  Manage a project's whole dev environment (python, node, package managers, CLIs) with
  pixi — no global installs, no uv/poetry/venv/nvm/pyenv. Use when setting up a new
  project, adding a dependency or CLI, running scripts/tests/dev servers, migrating a
  project from requirements.txt / poetry / uv / nvm to pixi, writing CI, or when the user
  says "pixi", "môi trường", "cài python/node", "add package", "set up the environment",
  "bootstrap project", "pixi.toml", or a command is blocked by the pixi-env guard.
allowed-tools: Read, Write, Edit, Bash, Glob, Grep
---

# pixi-env — every runtime lives in pixi

## Rules
1. The project's `pixi.toml` (or `[tool.pixi]` in `pyproject.toml`) is the only place runtimes,
   packages and CLIs are declared. Commit `pixi.toml` **and** `pixi.lock`.
2. Add deps: `pixi add <pkg>` (conda-forge first). Only if not on conda-forge:
   `pixi add --pypi <pkg>`. Dev-only: `pixi add --feature dev <pkg>`.
3. Run everything as `pixi run <cmd>` or a named task `pixi run <task>`. Never bare
   `python` / `node` / `npm` / `npx` / `pytest`.
4. Never: `pip`, `python -m pip|venv`, `uv`, `poetry`, `pipx`, `conda`/`mamba`, `nvm`, `fnm`,
   `pyenv`, `npm|pnpm|yarn -g`, or OS package managers for python/node. The pixi-env hook blocks
   these; if blocked, rewrite the command the pixi way — do not try to bypass the hook.
5. JS packages stay in `package.json`/`node_modules` (project-local), installed with
   `pixi run npm install`. Node itself comes from pixi (`nodejs`).
6. Prefer adding a `[tasks]` entry over repeating long commands; cite tasks in stories/docs.

## Bootstrap a new project
```bash
pixi init --platform win-64 --platform osx-arm64   # add linux-64 if CI/containers need it
pixi add python=3.12 nodejs=22                       # pin majors
pixi add ruff pytest                                 # tools as pixi deps
```
Then define tasks in `pixi.toml`:
```toml
[tasks]
dev   = "npm run dev"
test  = "pytest -q"
lint  = "ruff check ."
setup = "npm install"
```
Run `pixi run setup` once, then `pixi run dev` / `pixi run test`.

## Migrate an existing project
| From | To |
|------|----|
| `requirements.txt` | `pixi add <each pkg>`; leftovers `pixi add --pypi <pkg>`; delete the file once green |
| `pyproject.toml` (poetry/uv) | `pixi init --format pyproject` to keep one file; move deps into `[tool.pixi.dependencies]` / `[project.dependencies]`; remove `poetry.lock` / `uv.lock`, `.venv/` |
| `.nvmrc` / `.node-version` | `pixi add nodejs=<major>`; delete the version file |
| global CLIs (`tsc`, `eslint`, `vite`) | project devDependency (`pixi run npm i -D <pkg>`) or `pixi add <pkg>` |
| Makefile / scripts with bare `python` | wrap as pixi tasks |

Check: `pixi list`, `pixi run python -c "import sys; print(sys.executable)"` — path must be in `.pixi/`.

## CI
```bash
pixi install --locked
pixi run test
```
(GitHub Actions: `prefix-dev/setup-pixi` with `locked: true`.)

## Multi-environment (optional)
```toml
[feature.dev.dependencies]
pytest = "*"
[environments]
default = { features = ["dev"] }
prod = []
```

## Escape hatch
A project that must not be guarded: create `.claude/pixi-guard.off`. To allow bare runtimes
but still block installs: set env `PIXI_GUARD_BARE=allow`.
