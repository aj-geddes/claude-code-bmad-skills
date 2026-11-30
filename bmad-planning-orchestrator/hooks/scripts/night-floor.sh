#!/usr/bin/env bash
# BMAD Planning & Orchestrator — NIGHT FLOOR (PreToolUse)
#
# Dormant (exit 0 immediately) unless a bmad-night charter is open. While it is open,
# the unattended session may only PLAN:
#   - Edit / Write / MultiEdit / NotebookEdit: only files inside the output folder,
#     never the night control files or config.yaml, and never a change that moves a
#     story to ready-for-dev (that is the morning's human gate).
#   - Bash: no git writes, no deletes, no installs, no builds / tests / deploys, no
#     arbitrary interpreters, no redirects or file moves outside the output folder.
#     Plugin scripts under the plugin root may run (they only write planning files).
# A blocked call exits 2 with the reason (Claude sees it) and is logged to
# <output>/night/floor-denials.log for the morning report.
#
# HONEST LABEL: a fail-closed guardrail against direct escapes, not a sandbox.
# The human's prompt (UserPromptSubmit → night-wake.sh) lifts it.

. "$(dirname "$0")/lib-night.sh"
[ -f "$POINTER" ] || exit 0
night_state
[ "$NIGHT_ACTIVE" = true ] || exit 0

input=$(cat)
tool=$(printf '%s' "$input" | json_str tool_name)

deny() {
  mkdir -p "$NIGHT_DIR" 2>/dev/null
  printf '%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$tool" "$1" >> "$NIGHT_DIR/floor-denials.log" 2>/dev/null
  {
    echo "bmad-night floor: blocked — $1"
    echo "A night charter is open: plan only, inside ${OUT}/. Do not retry this another way."
    echo "If the work truly needs it, park it as a morning item (bmad-night: PARK) and move on."
  } >&2
  exit 2
}

count_ready() {  # count status lines that say ready-for-dev in stdin
  grep -cE '(\*\*Status:\*\*|^[[:space:]-]*status:)[[:space:]]*"?ready-for-dev' 2>/dev/null || true
}

case "$tool" in
  Edit|Write|MultiEdit|NotebookEdit)
    path=$(printf '%s' "$input" | json_str file_path)
    [ -z "$path" ] && path=$(printf '%s' "$input" | json_str notebook_path)
    [ -z "$path" ] && deny "no file path in the edit"
    in_output "$path" || deny "writes outside ${OUT}/ are off-limits at night ($path)"
    is_night_control "$path" && deny "night control files and config.yaml are write-protected while the charter is open ($path)"
    case "$path" in *handoff-manifest.json) deny "handoff manifests are emitted in the morning, not at night" ;; esac
    if [ "$tool" = "Write" ]; then
      new=$(printf '%s' "$input" | json_str content | count_ready)
      abs="$path"; case "$abs" in /*) ;; *) abs="$ROOT/$abs" ;; esac
      old=0; [ -f "$abs" ] && old=$(count_ready < "$abs")
      [ "${new:-0}" -gt "${old:-0}" ] && deny "moving a story to ready-for-dev is a morning (human) gate"
    elif [ "$tool" = "Edit" ]; then
      new=$(printf '%s' "$input" | json_str new_string | count_ready)
      old=$(printf '%s' "$input" | json_str old_string | count_ready)
      [ "${new:-0}" -gt "${old:-0}" ] && deny "moving a story to ready-for-dev is a morning (human) gate"
    fi
    exit 0
    ;;
  Bash)
    cmd=$(printf '%s' "$input" | json_str command)
    [ -z "$cmd" ] && exit 0
    S='(^|[;&|({`]|\$\()[[:space:]]*'   # start of a command segment
    chk() { printf '%s' "$cmd" | grep -qE "$1"; }

    chk 'night/(\.active|\.human-wake|\.stop-state|charter-)' && deny "night control files are off-limits"
    chk "${S}(sudo|su|doas)[[:space:]]" && deny "privilege escalation"
    chk "${S}git([[:space:]]+-[cC][[:space:]]+[^[:space:]]+)*[[:space:]]+(push|pull|merge|rebase|reset|commit|tag|cherry-pick|revert|am|apply|checkout|switch|restore|clean|stash|rm|mv|worktree|branch[[:space:]]+-[dDmM]|filter-branch|gc|prune|update-ref|config)" \
      && deny "git write operations wait for the morning (read-only git is fine)"
    chk "${S}(rm|rmdir|shred|truncate|dd|mkfs)[[:space:]]" && deny "deleting files is not allowed at night"
    chk "(curl|wget)[^|]*\|[[:space:]]*(ba|z|da)?sh" && deny "piping downloads into a shell"
    chk "${S}(npm|pnpm|yarn|bun|pip[0-9]*|pipx|uv|poetry|gem|cargo|go|brew|apt|apt-get|yum|dnf|apk|composer|dotnet|mvn|gradle|make|cmake|bazel|docker|podman|kubectl|helm|terraform|tofu|pulumi|ansible|ansible-playbook|vagrant|serverless|sls|firebase|vercel|netlify|fly|heroku|gh|aws|gcloud|az)([[:space:]]|$)" \
      && deny "installs, builds, tests, deploys and cloud/GitHub calls are out of scope for planning — and never at night"
    chk "${S}(pytest|jest|vitest|mocha|tox|nox|phpunit|rspec|ctest)([[:space:]]|$)" && deny "running tests is out of scope for planning"
    chk "${S}(eval|exec|source|\.)[[:space:]]" && deny "eval / exec / source of arbitrary code"
    chk "${S}(bash|sh|zsh|dash|ksh)[[:space:]]+-c" && deny "inline shell (-c)"
    chk "${S}(python[0-9.]*|node|deno|ruby|perl|php|osascript|lua|Rscript)[[:space:]]+-[ceE]" && deny "inline interpreter code"
    # interpreters / shells may only run this plugin's own scripts
    if chk "${S}(bash|sh|zsh|python[0-9.]*|node|ruby|perl)[[:space:]]+[^-]"; then
      chk '(CLAUDE_PLUGIN_ROOT|bmad-planning-orchestrator/(scripts|skills|hooks)/)' \
        || deny "only the plugin's own planning scripts may run at night"
    fi
    # redirects and in-place edits must stay inside the output folder
    for tgt in $(printf '%s' "$cmd" | grep -oE '(>>?|tee([[:space:]]+-a)?)[[:space:]]*[^[:space:];&|]+' | sed -E 's/^(>>?|tee([[:space:]]+-a)?)[[:space:]]*//'); do
      case "$tgt" in /dev/null|/dev/stderr|/dev/stdout|'&1'|'&2') continue ;; esac
      tgt=$(printf '%s' "$tgt" | tr -d "\"'")
      in_output "$tgt" || deny "redirect writes outside ${OUT}/ ($tgt)"
      is_night_control "$tgt" && deny "night control files are off-limits"
    done
    if chk "${S}(sed|perl)[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-[a-zA-Z]*i" || chk "${S}(mv|cp|ln|touch|mkdir|chmod|chown|install|rsync)[[:space:]]"; then
      for tok in $cmd; do
        case "$tok" in -*|'&&'|'||'|';'|'|'|[\"\']s/*|s/*|y/*) continue ;; esac
        case "$tok" in */*|*.md|*.yaml|*.yml|*.json)
          t=$(printf '%s' "$tok" | tr -d "\"'")
          case "$t" in *CLAUDE_PLUGIN_ROOT*|*bmad-planning-orchestrator/*) continue ;; esac
          in_output "$t" || deny "file changes outside ${OUT}/ ($t)" ;;
        esac
      done
    fi
    exit 0
    ;;
esac
exit 0
