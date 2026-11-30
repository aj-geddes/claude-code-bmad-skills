#!/usr/bin/env bash
# BMAD Planning & Orchestrator — Claims Table Lint (advisory)
# Checks the "## Claims" table of a planning artifact (see resources/claims-table.md):
#   budget 3-7, status vocabulary, checked claims pin a commit, no duplicate C-IDs,
#   inline [C-NNN] markers <-> table rows, and (with --decay) stale checked claims.
#
# Usage: claims-lint.sh <artifact.md> [--decay]
# Exit:  0 always (advisory), 1 only when the file is missing / bad usage.
#
# PLANNING ONLY. Reads the artifact and, with --decay, git history (read-only).
# Never runs, builds, or tests anything.

set -u

FILE="${1:-}"
DECAY=false
[ "${2:-}" = "--decay" ] && DECAY=true

if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  echo "Usage: $0 <artifact.md> [--decay]" >&2
  exit 1
fi

WARN=0
warn() { echo "  ⚠ $*"; WARN=$((WARN+1)); }

# Rows of the table under "## Claims": | C-NNN | claim | status | backing |
ROWS=$(awk '
  /^##[[:space:]]+Claims[[:space:]]*$/ { inside=1; next }
  inside && /^##[[:space:]]/ { inside=0 }
  inside && /^\|[[:space:]]*C-[0-9]+[[:space:]]*\|/ { print }
' "$FILE")

if [ -z "$ROWS" ]; then
  if grep -qE '\[C-[0-9]+\]' "$FILE"; then
    echo "claims-lint: $FILE"
    warn "inline [C-NNN] markers found but no '## Claims' table"
    echo "claims-lint: $WARN advisory warning(s)"
  else
    echo "claims-lint: $FILE has no claims table (optional) — nothing to check."
  fi
  exit 0
fi

echo "claims-lint: $FILE"

field() { printf '%s\n' "$1" | awk -F'|' -v n="$2" '{ gsub(/^[ \t]+|[ \t]+$/, "", $n); print $n }'; }

IDS=""
COUNT=0
while IFS= read -r row; do
  [ -n "$row" ] || continue
  COUNT=$((COUNT+1))
  id=$(field "$row" 2)
  status=$(field "$row" 4 | tr '[:upper:]' '[:lower:]')
  backing=$(field "$row" 5)
  IDS="$IDS $id"
  case "$status" in
    checked|cited|attested|assumed) ;;
    *) warn "$id: status '$status' is not checked|cited|attested|assumed" ;;
  esac
  if [ "$status" = "checked" ]; then
    sha=$(printf '%s' "$backing" | grep -oE '(commit|sha|@)[[:space:]]*[0-9a-f]{7,40}' | grep -oE '[0-9a-f]{7,40}' | head -1)
    if [ -z "$sha" ]; then
      warn "$id: 'checked' but Backing pins no commit (commit <sha>)"
    elif [ "$DECAY" = true ]; then
      if ! git rev-parse --verify --quiet "${sha}^{commit}" >/dev/null 2>&1; then
        warn "$id: pinned commit $sha not found in this repository"
      else
        files=$(printf '%s' "$backing" | grep -oE '[A-Za-z0-9_./-]+\.[A-Za-z0-9]+' | grep '/' )
        for f in $files; do
          if [ -n "$(git diff --name-only "$sha" -- "$f" 2>/dev/null)" ]; then
            warn "$id: STALE — $f changed since $sha; re-check or downgrade to 'assumed'"
          fi
        done
      fi
    fi
  fi
done <<EOF
$ROWS
EOF

if [ "$COUNT" -lt 3 ] || [ "$COUNT" -gt 7 ]; then
  warn "$COUNT claims — budget is 3-7 (claim only what is load-bearing)"
fi

DUPS=$(printf '%s\n' $IDS | sort | uniq -d)
[ -n "$DUPS" ] && warn "duplicate C-IDs: $(echo $DUPS)"

INLINE=$(grep -v '^|' "$FILE" | grep -oE '\[C-[0-9]+\]' | tr -d '[]' | sort -u)
for m in $INLINE; do
  printf '%s\n' $IDS | grep -qx "$m" || warn "inline [$m] has no row in the Claims table"
done
for id in $(printf '%s\n' $IDS | sort -u); do
  printf '%s\n' $INLINE | grep -qx "$id" || warn "$id has no inline [$id] marker in the text"
done

if [ "$WARN" -eq 0 ]; then
  echo "  ✓ $COUNT claims, well-formed"
else
  echo "claims-lint: $WARN advisory warning(s) (never blocking)"
fi
exit 0
