#!/usr/bin/env bash
# pixi-env — SessionStart: tell Claude this is a pixi project and list its tasks.
# Silent when the project has no pixi manifest.
root="${CLAUDE_PROJECT_DIR:-$PWD}"
m=""
[ -f "$root/pixi.toml" ] && m="$root/pixi.toml"
[ -z "$m" ] && [ -f "$root/pyproject.toml" ] && grep -q '^\[tool\.pixi' "$root/pyproject.toml" && m="$root/pyproject.toml"
[ -z "$m" ] && exit 0

tasks=$(awk '
  { sub(/\r$/, "") }
  /^\[(tool\.pixi\.)?tasks\]/ { t=1; f=""; next }
  /^\[(tool\.pixi\.)?feature\.[^].]+\.tasks\]/ { t=1; f=$0; sub(/^\[(tool\.pixi\.)?feature\./, "", f); sub(/\.tasks\].*/, "", f); next }
  /^\[/ { t=0 }
  t && /^[A-Za-z0-9_.-]+[[:space:]]*=/ { sub(/[[:space:]]*=.*/, ""); printf "%s%s%s", sep, $0, (f != "" ? " (" f ")" : ""); sep=", " }
' "$m")

echo "pixi project ($(basename "$m")): all runtimes/tools live in pixi. Run commands as \`pixi run <cmd>\`, add deps with \`pixi add <pkg>\` (\`--pypi\` only if not on conda-forge). Never pip/uv/poetry/npm -g/nvm/pyenv. Tasks: ${tasks:-none defined}."
exit 0
