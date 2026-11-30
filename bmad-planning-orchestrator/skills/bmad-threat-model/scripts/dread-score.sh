#!/bin/bash
# BMAD Planning & Orchestrator — DREAD score checker for threat-model.md
#
# Reads the "Risk scoring (DREAD)" table (rows starting with "| THR-") and checks:
#   - each of the five factors is an integer 1-3
#   - Total equals the sum (5-15)
#   - Priority matches: 13-15 Critical, 10-12 High, 7-9 Medium, 5-6 Low
# Also warns when a THR-ID in the threat list has no score row.
#
# Read-only. PLANNING ONLY: it checks a planning document, nothing else.
# Exit: 0 = ok, 1 = problems found, 2 = usage / file error.

set -u

FILE="${1:-}"
if [ -z "$FILE" ] || [ "$FILE" = "-h" ] || [ "$FILE" = "--help" ]; then
  echo "Usage: $(basename "$0") <path/to/threat-model.md>"
  exit 2
fi
[ -f "$FILE" ] || { echo "File not found: $FILE"; exit 2; }

awk '
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function prio(t) { return t >= 13 ? "Critical" : t >= 10 ? "High" : t >= 7 ? "Medium" : "Low" }
BEGIN { insec = 0; errors = 0; rows = 0 }
/^##[ \t]/ {
  low = tolower($0)
  insec = (low ~ /dread/) ? 1 : 0
  inthreats = (low ~ /threats/ && low !~ /dread/) ? 1 : 0
  next
}
# collect THR-IDs declared in the Threats section (first column)
inthreats && /^\|[ \t]*THR-[0-9]+/ {
  split($0, c, "|"); id = trim(c[2]); declared[id] = 1; next
}
insec && /^\|[ \t]*THR-[0-9]+/ {
  n = split($0, c, "|")
  id = trim(c[2]); rows++; scored[id] = 1
  sum = 0; bad = 0
  for (i = 3; i <= 7; i++) {
    v = trim(c[i])
    if (v !~ /^[1-3]$/) { printf("✗ %s: factor %d is \"%s\" (must be 1-3)\n", id, i - 2, v); bad = 1; errors++ }
    else sum += v
  }
  if (bad) next
  tot = trim(c[8]); pr = trim(c[9])
  if (tot != sum) { printf("✗ %s: Total is \"%s\", expected %d\n", id, tot, sum); errors++ }
  if (tolower(pr) != tolower(prio(sum))) { printf("✗ %s: Priority is \"%s\", expected %s (total %d)\n", id, pr, prio(sum), sum); errors++ }
  else printf("✓ %s: %d → %s\n", id, sum, prio(sum))
  if (sum >= 13) crit++; else if (sum >= 10) high++; else if (sum >= 7) med++; else lowc++
}
END {
  for (id in declared) if (!(id in scored)) { printf("⚠ %s is listed as a threat but has no DREAD row\n", id); errors++ }
  if (rows == 0) { print "✗ No DREAD rows found (expected rows starting with \"| THR-\" under a DREAD heading)"; exit 1 }
  printf("\nScored %d threat(s): %d Critical, %d High, %d Medium, %d Low\n", rows, crit + 0, high + 0, med + 0, lowc + 0)
  if (errors > 0) { printf("%d problem(s) found.\n", errors); exit 1 }
  print "DREAD table is consistent."
}
' "$FILE"
