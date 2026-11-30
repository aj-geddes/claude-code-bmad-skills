#!/usr/bin/env sh
# BMAD Planning & Orchestrator — Brownfield Check
# ------------------------------------------------------------------------------
# Checks that no story plans a change to a protected (legacy) path without a
# decided CQ. Reads `brownfield:` from <output>/config.yaml:
#
#   brownfield:
#     enabled: true
#     legacy_code: ["src/**"]
#     legacy_docs: ["specs/**", "plans/**"]
#     new_code:    ["src/modules/billing-v2/**"]   # carve-outs, win over legacy
#
# (block lists with "- item" lines work too)
#
# A story path that touches legacy_code / legacy_docs passes only when the story
# lists it under "## Legacy Touchpoints":
#
#   - `src/app/router.ts` — CQ-004 — register the new route
#
# and CQ-004 in cq-log.md is Provisional or Confirmed AND its block names that
# same path. Stories with status done are skipped.
#
# Patterns are a file or a directory, optionally ending in /** or /*. Any other
# wildcard is widened to the directory before it for legacy paths (fail-closed)
# and rejected in new_code.
#
# LIMIT: checks declared story scope only. It cannot see what a dev tool edits.
#
# SCOPE: planning only. Read-only. Never writes code, runs tests, or builds.
#
# Usage:
#   sh "${CLAUDE_PLUGIN_ROOT}/scripts/brownfield-check.sh" [output-folder]
#
# Exit codes: 0 ok or brownfield disabled, 1 usage/config error, 2 violations

set -u

case "${1:-}" in
  -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  -*) printf 'Unknown option: %s\n' "$1" >&2; exit 1 ;;
esac

OUT="${1:-bmad-output}"
OUT="${OUT%/}"
CONFIG="${OUT}/config.yaml"

if [ ! -f "$CONFIG" ]; then
  printf 'BROWNFIELD: disabled (no %s)\n' "$CONFIG"
  exit 0
fi

# Emit "key<TAB>value" for every setting inside the top-level brownfield: block.
settings=$(tr -d '\r' < "$CONFIG" | awk '
  function clean(v) {
    gsub(/["\047]/, "", v); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v); return v
  }
  function emit(k, v) { v = clean(v); if (v != "") print k "\t" v }
  /^brownfield:/ {
    inside = 1; rest = $0; sub(/^brownfield:/, "", rest); sub(/(^|[ \t])#.*$/, "", rest)
    if (rest ~ /[^ \t]/) print "__inline__\t" clean(rest)
    next
  }
  inside && /^[^ \t#]/ { inside = 0 }
  !inside { next }
  { sub(/(^|[ \t])#.*$/, "") }
  /^[ \t]*-[ \t]+/ { v = $0; sub(/^[ \t]*-[ \t]+/, "", v); emit(key, v); next }
  /^[ \t]+[A-Za-z_]+:/ {
    key = $0; sub(/^[ \t]+/, "", key); sub(/:.*$/, "", key)
    v = $0; sub(/^[^:]*:/, "", v); v = clean(v)
    if (v ~ /^\[.*\]$/) {
      v = substr(v, 2, length(v) - 2); n = split(v, parts, ",")
      for (i = 1; i <= n; i++) emit(key, parts[i])
    } else if (v != "") emit(key, v)
  }
')

values() { printf '%s\n' "$settings" | awk -F '\t' -v k="$1" '$1 == k { print $2 }'; }

# A one-line value (brownfield: {enabled: true, ...}) is not parsed: fail loudly
# instead of reporting "disabled".
if [ -n "$(values __inline__)" ]; then
  printf 'CONFIG ERROR: write brownfield: as an indented block (enabled:, legacy_code:, ...), not on one line\n' >&2
  exit 1
fi

enabled=$(values enabled | head -1 | tr '[:upper:]' '[:lower:]')
case "$enabled" in
  true|yes) ;;
  ""|false|no) printf 'BROWNFIELD: disabled\n'; exit 0 ;;
  *) printf 'CONFIG ERROR: brownfield.enabled must be true or false, got "%s"\n' "$enabled" >&2; exit 1 ;;
esac

LEGACY=$( { values legacy_code; values legacy_docs; } )
NEW=$(values new_code)

if [ -z "$LEGACY" ]; then
  printf 'CONFIG ERROR: brownfield is enabled but legacy_code and legacy_docs are both empty\n' >&2
  exit 1
fi

# Comparable form: forward slashes, lowercase (Windows paths), no ./ , no trailing
# /** /* / , and any remaining wildcard cut back to the directory before it.
# Prints "." for "the whole project".
normalize() {
  printf '%s\n' "$1" | tr '[:upper:]' '[:lower:]' | awk '{
    p = $0; gsub(/\\/, "/", p); sub(/^(\.\/)+/, "", p); sub(/^\/+/, "", p)
    while (sub(/\/(\*\*?)?$/, "", p)) { }
    if (match(p, /[*?\[{]/)) {
      p = substr(p, 1, RSTART - 1)
      if (!sub(/\/[^\/]*$/, "", p)) p = ""
    }
    if (p == "" || p == "**" || p == "*") p = "."
    print p
  }'
}

LEGACY_N=$(printf '%s\n' "$LEGACY" | while IFS= read -r p; do normalize "$p"; done)

NEW_N=""
while IFS= read -r p; do
  [ -n "$p" ] || continue
  stripped=$(printf '%s' "$p" | sed 's|/\*\*$||; s|/\*$||')
  case "$stripped" in
    *'*'*|*'?'*|*'['*|*'{'*)
      printf 'CONFIG ERROR: new_code "%s" — use a file or directory, optionally ending in /**\n' "$p" >&2
      exit 1 ;;
  esac
  n=$(normalize "$p")
  if [ "$n" = "." ]; then
    printf 'CONFIG ERROR: new_code "%s" covers the whole project and would disable protection\n' "$p" >&2
    exit 1
  fi
  NEW_N="${NEW_N}${n}
"
done <<EOF
$NEW
EOF

under() { # is $1 equal to or inside $2 ?
  [ "$2" = "." ] && return 0
  [ "$1" = "$2" ] && return 0
  case "$1" in "$2"/*) return 0 ;; esac
  return 1
}

is_new() {
  while IFS= read -r n; do
    [ -n "$n" ] || continue
    under "$1" "$n" && return 0
  done <<EOF
$NEW_N
EOF
  return 1
}

touches_legacy() { # inside a legacy path, or a parent of one
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    under "$1" "$l" && return 0
    [ "$1" = "." ] && return 0
    under "$l" "$1" && return 0
  done <<EOF
$LEGACY_N
EOF
  return 1
}

# Bullet items of one "## <heading>" section, HTML comments removed.
section() { # $1 file, $2 lowercase heading text
  tr -d '\r' < "$1" | awk -v want="$2" '
    {
      line = $0
      if (comment) { if (!sub(/^.*-->/, "", line)) next; comment = 0 }
      gsub(/<!--([^-]|-[^-]|--[^>])*-->/, "", line)
      if (sub(/<!--.*$/, "", line)) comment = 1
    }
    line ~ /^#+[ \t]/ { inside = (index(tolower(line), want) > 0); next }
    inside && line ~ /^[ \t]*[-*][ \t]+/ { sub(/^[ \t]*[-*][ \t]+/, "", line); print line }
  '
}

# Path of each scope bullet: the first backticked token (later ones are notes,
# e.g. "`new/a.ts` (wraps `src/app/api.ts`)"), otherwise the first word.
scope_paths() {
  section "$1" "owned file" | awk '
    {
      if (index($0, "`")) {
        split($0, parts, "`")
        if (parts[2] != "") { split(parts[2], w, " "); print w[1] }
      } else if (tolower($1) != "none" && tolower($1) != "n/a") print $1
    }'
}

# Repo root in comparable form, both as C:/x and /c/x (Git Bash), lowercase.
ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
ROOT=$(printf '%s' "$ROOT" | tr '[:upper:]\\' '[:lower:]/' | sed 's|/*$||')
case "$ROOT" in
  [a-z]:/*) ROOT_ALT="/$(printf '%s' "$ROOT" | cut -c1)$(printf '%s' "$ROOT" | cut -c3-)" ;;
  /[a-z]/*) ROOT_ALT="$(printf '%s' "$ROOT" | cut -c2):$(printf '%s' "$ROOT" | cut -c3-)" ;;
  *) ROOT_ALT="$ROOT" ;;
esac

# Turn an absolute path inside the repo into a repo-relative one. Prints nothing
# for an absolute path outside the repo (caller treats that as a violation).
relativize() {
  p=$(printf '%s' "$1" | tr '[:upper:]\\' '[:lower:]/')
  for r in "$ROOT" "$ROOT_ALT"; do
    case "$p" in "$r"/*) printf '%s\n' "${p#"$r"/}"; return ;; esac
  done
  case "$p" in
    [a-z]:/*|/*|~*) return ;;
  esac
  printf '%s\n' "$1"
}

# STORIES location: paths.stories_folder, else <output>/stories
STORIES=$(tr -d '\r' < "$CONFIG" | sed -n 's/^[[:space:]]*stories_folder:[[:space:]]*//p' | head -1 | sed "s/[[:space:]]#.*$//; s/[\"']//g; s/[[:space:]]*$//")
[ -n "$STORIES" ] && [ -d "$STORIES" ] || STORIES="${OUT}/stories"
CQ_LOG="${OUT}/cq-log.md"

# The whole "## CQ-NNN" block, template comments removed.
cq_block() {
  [ -f "$CQ_LOG" ] || return 0
  tr -d '\r' < "$CQ_LOG" | awk -v id="$1" '
    /^<!--/ { comment = 1 }
    !comment && /^## / { inside = ($0 ~ ("^## +" id "([^0-9]|$)")) }
    !comment && inside { print }
    /-->/ { comment = 0 }
  '
}

# Does the text on stdin name exactly the path $1 ? Whole-token match, so a CQ
# naming src/app/db.ts does not approve src/app or src/app/db.t. (awk, because
# `grep -iF` aborts on some Git Bash builds.)
names_path() {
  tr '[:upper:]\\' '[:lower:]/' | want="$1" awk '
    BEGIN { want = ENVIRON["want"] }
    {
      n = split($0, tok, /[ \t`"\047,;()<>|]+/)
      for (i = 1; i <= n; i++) {
        t = tok[i]; sub(/[.:!?]+$/, "", t); sub(/^(\.\/)+/, "", t)
        while (sub(/\/(\*\*?)?$/, "", t)) { }
        if (t == want) found = 1
      }
    }
    END { exit !found }
  '
}

VIOLATIONS=0
CHECKED=0
APPROVED=0

violation() {
  printf 'VIOLATION: %s  path=%s  reason=%s\n' "$1" "$2" "$3"
  VIOLATIONS=$((VIOLATIONS + 1))
}

for story in "$STORIES"/*.story.md; do
  [ -e "$story" ] || continue
  if tr -d '\r' < "$story" | grep -qiE '^\*\*status:\*\*[[:space:]]*done'; then
    continue
  fi
  CHECKED=$((CHECKED + 1))
  id=$(basename "$story" .story.md)
  paths=$(scope_paths "$story")
  if [ -z "$paths" ]; then
    violation "$id" "(none)" "no Owned File/Module Scope declared"
    continue
  fi
  touchpoints=$(section "$story" "legacy touchpoints")

  while IFS= read -r path; do
    [ -n "$path" ] || continue
    rel=$(relativize "$path")
    if [ -z "$rel" ]; then
      violation "$id" "$path" "absolute path outside the repo — use a repo-relative path"
      continue
    fi
    norm=$(normalize "$rel")
    case "/$norm/" in
      */../*) violation "$id" "$path" "path contains .."; continue ;;
    esac
    is_new "$norm" && continue
    touches_legacy "$norm" || continue

    # Find a Legacy Touchpoints line naming exactly this path.
    cqs=""
    while IFS= read -r tp; do
      [ -n "$tp" ] || continue
      tp_path=$(printf '%s\n' "$tp" | awk '{ if (index($0, "`")) { split($0, a, "`"); print a[2] } else print $1 }')
      [ -n "$tp_path" ] || continue
      tp_rel=$(relativize "$tp_path")
      [ -n "$tp_rel" ] || continue
      [ "$(normalize "$tp_rel")" = "$norm" ] || continue
      cqs="$cqs $(printf '%s\n' "$tp" | grep -oE 'CQ-[0-9]+' | tr '\n' ' ')"
    done <<EOF
$touchpoints
EOF

    if [ -z "$(printf '%s' "$cqs" | tr -d ' ')" ]; then
      violation "$id" "$path" "protected path without a Legacy Touchpoints entry citing a CQ"
      continue
    fi

    ok=0
    for cq in $cqs; do
      block=$(cq_block "$cq")
      printf '%s\n' "$block" | grep -qE '^- \*\*Status:\*\*[[:space:]]*(Provisional|Confirmed)' || continue
      printf '%s\n' "$block" | names_path "$norm" || continue
      ok=1
      printf 'APPROVED: %s  path=%s  cq=%s\n' "$id" "$path" "$cq"
      APPROVED=$((APPROVED + 1))
      break
    done
    [ "$ok" -eq 1 ] || violation "$id" "$path" "cited CQ is not Provisional/Confirmed, or does not name this path"
  done <<EOF
$paths
EOF
done

printf '[brownfield-check] %d story(ies) checked, %d approved touchpoint(s), %d violation(s)\n' \
  "$CHECKED" "$APPROVED" "$VIOLATIONS"
[ "$VIOLATIONS" -eq 0 ] && exit 0 || exit 2
