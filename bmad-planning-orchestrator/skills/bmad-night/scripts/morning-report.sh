#!/usr/bin/env bash
# BMAD Planning & Orchestrator — Morning Report (deterministic part)
#
#   morning-report.sh [charter-file]
#
# Builds <output>/night/morning-report-<date>.md ONLY from durable files, so the
# same queue comes out even if the session that ran the night died:
#   1 ANSWER THESE   Open CQs + parked briefs (night/parked/*.md)
#   2 PICK ONE       forks (night/forks/<slug>/)
#   3 APPROVE THESE  proposed D-IDs + stories drafted or changed overnight
#   4 PROPOSALS      open R-records (advisory-log.md)
#   5 PARKED / TRIPWIRED   charter queue items not done
#   6 NIGHT LEDGER   files changed overnight + floor denials
# bmad-night adds a short dawn narrative on top. Never decides anything.
#
# PLANNING ONLY. Reads planning files; writes one report file.

set -u
. "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/hooks/scripts/lib-night.sh"

CH="${1:-}"
if [ -z "$CH" ]; then
  CH=$(ls -1t "$NIGHT_DIR"/charter-*.md 2>/dev/null | head -1)
fi
[ -n "$CH" ] && [ -f "$CH" ] || { echo "No night charter found under ${OUT}/night/." >&2; exit 1; }

DATE=$(fm_val "$CH" date)
REPORT="$NIGHT_DIR/morning-report-${DATE}.md"
O="$ROOT/$OUT"

changed_files() {  # planning files modified after the charter was written
  find "$O" -type f -newer "$CH" ! -path "*/night/*" 2>/dev/null | sed "s#^$ROOT/##" | sort
}

{
  echo "# Morning report — night of ${DATE}"
  echo ""
  echo "Charter: \`${CH#$ROOT/}\` · wake set for $(fm_val "$CH" ends) · initiative $(fm_val "$CH" initiative)"
  echo ""
  echo "Work top-down: stopping after section 1 still captures most of the value. Nothing below was"
  echo "made ready-for-dev or handed off — each item needs your call."
  echo ""
  echo "<!-- DAWN NARRATIVE: bmad-night writes ≤5 sentences here + the one item it most believes in. -->"
  echo ""

  echo "## 1. ANSWER THESE (parked decisions)"
  echo ""
  n=0
  if [ -f "$O/cq-log.md" ]; then
    while IFS= read -r l; do echo "- $l"; n=$((n+1)); done < <(awk '
      /<!--/ { c=1 } /-->/ { c=0; next }
      !c && /^## CQ-[0-9]+/ { id=$0; sub(/^## /, "", id) }
      !c && /^- \*\*Status:\*\*[ \t]*Open/ && id != "" { print id " — cq-log.md"; id="" }' "$O/cq-log.md")
  fi
  for f in "$NIGHT_DIR"/parked/*.md; do
    [ -f "$f" ] || continue
    echo "- $(head -1 "$f" | sed 's/^#* *//') — ${f#$ROOT/}"; n=$((n+1))
  done
  [ "$n" -eq 0 ] && echo "_(none)_"
  echo ""

  echo "## 2. PICK ONE (forked alternatives)"
  echo ""
  n=0
  for d in "$NIGHT_DIR"/forks/*/; do
    [ -d "$d" ] || continue
    echo "- **$(basename "$d")**: $(ls -1 "$d" | tr '\n' ' ')— ${d#$ROOT/}"; n=$((n+1))
  done
  [ "$n" -eq 0 ] && echo "_(none)_"
  echo ""

  echo "## 3. APPROVE THESE (drafted overnight, waiting for you)"
  echo ""
  n=0
  if [ -f "$O/decision-log.md" ]; then
    while IFS= read -r l; do echo "- proposed decision $l"; n=$((n+1)); done < <(awk '
      /^### D-[0-9]+/ { h=$0; sub(/^### /, "", h) }
      /\*\*Status:\*\*[ \t]*proposed/ && h != "" { print h; h="" }' "$O/decision-log.md")
  fi
  while IFS= read -r f; do
    case "$f" in *.story.md) echo "- story drafted/updated: \`$f\` ($(grep -m1 -oE '\*\*Status:\*\*[[:space:]]*[a-z-]+' "$ROOT/$f" | sed 's/\*\*Status:\*\*[[:space:]]*//'))"; n=$((n+1)) ;; esac
  done < <(changed_files)
  [ "$n" -eq 0 ] && echo "_(none)_"
  echo ""

  echo "## 4. PROPOSALS (open recommendations)"
  echo ""
  n=0
  if [ -f "$O/advisory-log.md" ]; then
    while IFS= read -r l; do echo "- $l — advisory-log.md"; n=$((n+1)); done < <(awk '
      /<!--/ { c=1 } /-->/ { c=0; next }
      !c && /^## R-[0-9]+/ { id=$0; sub(/^## /, "", id) }
      !c && /^- \*\*Status:\*\*[ \t]*(open|reopened)/ && id != "" { print id; id="" }' "$O/advisory-log.md")
  fi
  [ "$n" -eq 0 ] && echo "_(none)_"
  echo ""

  echo "## 5. PARKED / TRIPWIRED (queue items not finished)"
  echo ""
  if grep -qE '^[0-9]+\. \[ \]' "$CH"; then grep -E '^[0-9]+\. \[ \]' "$CH" | sed 's/^/- /'
  else echo "_(none — queue finished or empty)_"; fi
  echo ""

  echo "## 6. NIGHT LEDGER"
  echo ""
  echo "**Planning files changed overnight:**"
  echo ""
  files=$(changed_files)
  if [ -n "$files" ]; then printf '%s\n' "$files" | sed 's/^/- `/; s/$/`/'; else echo "_(none)_"; fi
  echo ""
  echo "**Floor denials** (attempts the night floor blocked):"
  echo ""
  if [ -s "$NIGHT_DIR/floor-denials.log" ]; then
    awk -F'\t' -v since="$(fm_val "$CH" opened_at)" '$1 >= since { printf "- %s · %s · %s\n", $1, $2, $3 }' "$NIGHT_DIR/floor-denials.log"
  else
    echo "_(none)_"
  fi
} > "$REPORT"

echo "Morning report → ${REPORT#$ROOT/}"
