#!/usr/bin/env bash
# pixi-env — PreToolUse guard for Bash / PowerShell
# --------------------------------------------------
# In a pixi project (pixi.toml, or pyproject.toml with [tool.pixi]) it BLOCKS:
#   1. global / out-of-manifest installs: pip, python -m pip, uv, uvx, poetry, pipx,
#      conda, mamba, micromamba, nvm, fnm, volta, pyenv, npm|pnpm|yarn|bun -g/global,
#      winget|choco|scoop|brew|apt install python/node — also when wrapped in `pixi run`
#   2. bare runtimes outside pixi: python, py, node, npm, npx, pnpm, yarn, bun, pytest, tsc
#      → must be `pixi run <cmd>` (allow with PIXI_GUARD_BARE=allow)
# Commands are split on ; && || | & ( ) $( and newlines OUTSIDE quotes; heredoc bodies,
# quoted strings and comments are never treated as commands.
# Exit 2 + stderr = block and tell Claude why. Silent exit 0 otherwise.
# Disable per project: create .claude/pixi-guard.off  (or env PIXI_GUARD=off)

set -f   # never glob-expand words of the inspected command
root="${CLAUDE_PROJECT_DIR:-$PWD}"
[ "${PIXI_GUARD:-on}" = "off" ] && exit 0
[ -f "$root/.claude/pixi-guard.off" ] && exit 0
if [ ! -f "$root/pixi.toml" ]; then
  { [ -f "$root/pyproject.toml" ] && grep -q '^\[tool\.pixi' "$root/pyproject.toml" 2>/dev/null; } || exit 0
fi

# --- tool_input.command from the hook JSON (JSON escapes decoded) ---
cmd=$(awk -v k='"command"' 'BEGIN { RS = "\001" }
{
  t = $0; found = 0
  while ((i = index(t, k)) > 0) {
    t = substr(t, i + length(k))
    if (match(t, /^[ \t\r\n]*:[ \t\r\n]*"/)) { t = substr(t, RLENGTH + 1); found = 1; break }
  }
  if (!found) exit
  out = ""; n = length(t)
  for (j = 1; j <= n; j++) {
    c = substr(t, j, 1)
    if (c == "\\") { j++; e = substr(t, j, 1)
      if (e == "n") out = out "\n"; else if (e == "t") out = out "\t"; else if (e == "r") { }
      else if (e == "u") { out = out "?"; j += 4 } else out = out e
      continue }
    if (c == "\"") break
    out = out c
  }
  printf "%s", out; exit
}')
[ -z "$cmd" ] && exit 0

# --- split into simple commands, quote- / comment- / heredoc-aware ---
segs=$(printf '%s\n' "$cmd" | awk -v sq="'" '
  function flush() { gsub(/^[ \t]+|[ \t]+$/, "", cur); if (cur != "") print cur; cur = "" }
  {
    line = $0
    if (hd != "") {                                   # inside a heredoc body: skip it
      x = line; if (hdtab) sub(/^\t+/, "", x)
      if (x == hd) hd = ""
      next
    }
    n = length(line)
    for (i = 1; i <= n; i++) {
      c = substr(line, i, 1); d = substr(line, i, 2)
      if (q == sq)  { if (c == sq) q = ""; cur = cur " "; continue }          # quoted text is opaque
      if (q == "\"") { if (c == "\\") i++; else if (c == "\"") q = ""; cur = cur " "; continue }
      if (c == "\\") { cur = cur substr(line, i, 2); i++; continue }
      if (c == sq || c == "\"") { q = c; cur = cur " "; continue }
      if (c == "#" && (i == 1 || substr(line, i - 1, 1) ~ /[ \t;&|(]/)) break  # comment
      if (d == "<<" && substr(line, i + 2, 1) != "<" && (i == 1 || substr(line, i - 1, 1) != "<")) {
        j = i + 2; hdtab = 0                                                     # heredoc start
        if (substr(line, j, 1) == "-") { hdtab = 1; j++ }
        while (substr(line, j, 1) == " " || substr(line, j, 1) == "\t") j++
        rest = substr(line, j)
        if (match(rest, "^[\"" sq "]?[A-Za-z0-9_.-]+[\"" sq "]?")) {
          pend = substr(rest, 1, RLENGTH); gsub("[\"" sq "]", "", pend)
          i = j + RLENGTH - 1
          continue
        }
      }
      if (d == "&&" || d == "||" || d == "$(") { flush(); i++; continue }
      if (c == ";" || c == "|" || c == "&" || c == "(" || c == ")" || c == "{" || c == "}" || c == "`") { flush(); continue }
      cur = cur c
    }
    if (q == "") flush(); else cur = cur " "
    if (pend != "") { hd = pend; pend = "" }
  }
  END { flush() }')

block() { printf 'pixi-env: blocked `%s`\n%s\n' "$1" "$2" >&2; exit 2; }

# pixi run / pixi exec options that take a value (every other option is a switch)
takes_value() {
  case "$1" in
    -e|--environment|--manifest-path|-m|--color|--executable|--auth-file|--concurrent-solves|\
    --concurrent-downloads|--pypi-keyring-provider|-s|--spec|-w|--with|-c|--channel|-p|--platform) return 0 ;;
  esac
  return 1
}

while IFS= read -r seg; do
  [ -z "$seg" ] && continue
  # shellcheck disable=SC2086
  set -- $seg
  # drop leading VAR=value assignments and transparent prefixes
  while [ $# -gt 0 ]; do
    case "$1" in
      [A-Za-z_]*=*|sudo|env|command|exec|time|nohup|\&) shift ;;
      *) break ;;
    esac
  done
  [ $# -eq 0 ] && continue

  wrapped=false
  if [ "$1" = "pixi" ] || [ "$1" = "pixi.exe" ]; then
    case "${2:-}" in
      run|exec)
        wrapped=true; shift 2
        while [ $# -gt 0 ]; do
          case "$1" in
            --) shift; break ;;
            -*=*) shift ;;
            -*) if takes_value "$1"; then shift; [ $# -gt 0 ] && shift; else shift; fi ;;
            *) break ;;
          esac
        done
        [ $# -eq 0 ] && continue ;;
      *) continue ;;   # pixi add / install / task / shell … are always fine
    esac
  fi

  inner="$*"
  w1=$(basename -- "$1" 2>/dev/null | tr '[:upper:]' '[:lower:]' | sed -E 's/\.(exe|cmd|bat|ps1)$//')
  w2="${2:-}"; w3="${3:-}"
  low=$(printf '%s' "$inner" | tr '[:upper:]' '[:lower:]')

  case "$w1" in
    pip|pip3)
      block "$inner" "Do not use pip. Add Python packages with \`pixi add <pkg>\` (conda-forge) or \`pixi add --pypi <pkg>\`." ;;
    python|python3|py)
      if [ "$w2" = "-m" ]; then
        case "$w3" in pip|ensurepip|venv|virtualenv|uv|poetry|pipx)
          block "$inner" "No pip/venv inside or outside pixi. Use \`pixi add [--pypi] <pkg>\`; pixi already is the environment." ;;
        esac
      fi ;;
    uv|uvx|poetry|pipx|conda|mamba|micromamba|virtualenv|pyenv|nvm|fnm|volta|n)
      block "$inner" "This project manages runtimes and packages with pixi only. Use \`pixi add\` / \`pixi run\` (see pixi.toml)." ;;
    npm|pnpm|yarn|bun)
      if printf '%s' " $low " | grep -qE ' (-g|--global|--location=global) | global '; then
        block "$inner" "No global JS installs. Add the CLI as a project devDependency (\`pixi run npm i -D <pkg>\`) or as a pixi dependency (\`pixi add <pkg>\`)."
      fi ;;
    winget|choco|scoop|brew|apt|apt-get|dnf|yum)
      if printf '%s' "$low" | grep -qE '(install|add).*(python|node|nodejs|pnpm|yarn)'; then
        block "$inner" "Install runtimes through pixi (\`pixi add python nodejs\`), not the OS package manager."
      fi ;;
  esac

  if [ "$wrapped" = false ] && [ "${PIXI_GUARD_BARE:-block}" != "allow" ]; then
    case "$w1" in
      python|python3|py|node|npm|npx|pnpm|yarn|bun|pytest|tsc)
        block "$inner" "Run it inside the pixi environment: \`pixi run $inner\` (or a task: \`pixi run <task>\`, see [tasks] in pixi.toml)." ;;
    esac
  fi
done <<EOF
$segs
EOF
exit 0
