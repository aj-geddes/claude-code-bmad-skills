#!/usr/bin/env bash
# BMAD Planning & Orchestrator — shared helpers for night mode + project brain (sourced).
#
# ROOT, OUT          project root and output folder (relative to ROOT)
# json_str KEY       value of the first JSON string field KEY on stdin (escapes decoded)
# night_state        sets NIGHT_ACTIVE (true|false), CHARTER (path), ENDS_EPOCH, NONCE
#                    Active = a charter pointer exists AND no human-wake marker carrying
#                    the charter's nonce AND now < ends + grace. A pointer to a missing or
#                    unparseable charter FAILS CLOSED (active).
#
# Planning only: reads planning files; the hooks that source this never run code.

ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
ROOT="${ROOT%/}"

CFG=""
if [ -f "$ROOT/bmad-output/config.yaml" ]; then
  CFG="$ROOT/bmad-output/config.yaml"
else
  for c in "$ROOT"/*/config.yaml; do
    [ -f "$c" ] && grep -q '^bmad_version:' "$c" 2>/dev/null && { CFG="$c"; break; }
  done
fi

OUT="bmad-output"
if [ -n "$CFG" ]; then
  v=$(grep -m1 -E '^[[:space:]]*output_folder:' "$CFG" | sed -E "s/^[^:]*:[[:space:]]*//; s/[[:space:]]+#.*$//; s/[\"'[:space:]]//g")
  case "$v" in ""|*"{{"*) OUT=$(basename "$(dirname "$CFG")") ;; *) OUT="$v" ;; esac
fi
OUT="${OUT%/}"
NIGHT_DIR="$ROOT/$OUT/night"
POINTER="$NIGHT_DIR/.active"
WAKE_MARKER="$NIGHT_DIR/.human-wake"

json_str() {
  awk -v k="\"$1\"" 'BEGIN { RS = "\001" }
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
      if (c == "\\") {
        j++; e = substr(t, j, 1)
        if (e == "n") out = out "\n"; else if (e == "t") out = out "\t"
        else if (e == "r") { } else if (e == "u") { out = out "?"; j += 4 }
        else out = out e
        continue
      }
      if (c == "\"") break
      out = out c
    }
    printf "%s", out
    exit
  }'
}

# frontmatter value of KEY in FILE ("  key: value" under night_charter:)
fm_val() {
  awk -v k="$2" '
    /^---[[:space:]]*$/ { n++; if (n == 2) exit; next }
    n == 1 {
      line = $0; sub(/^[[:space:]]+/, "", line)
      if (index(line, k ":") == 1) {
        v = substr(line, length(k) + 2); sub(/^[[:space:]]+/, "", v); sub(/[[:space:]]+#.*$/, "", v)
        gsub(/^["\x27]|["\x27]$/, "", v); print v; exit
      }
    }' "$1"
}

night_state() {
  NIGHT_ACTIVE=false; CHARTER=""; ENDS_EPOCH=""; NONCE=""
  [ -f "$POINTER" ] || return 0
  CHARTER="$NIGHT_DIR/$(head -1 "$POINTER" | tr -d '\r\n')"
  if [ ! -f "$CHARTER" ]; then NIGHT_ACTIVE=true; return 0; fi        # fail closed
  ENDS_EPOCH=$(fm_val "$CHARTER" ends_epoch)
  NONCE=$(fm_val "$CHARTER" wake_nonce)
  local grace; grace=$(fm_val "$CHARTER" grace_seconds); grace=${grace:-7200}
  case "$ENDS_EPOCH" in ''|*[!0-9]*) NIGHT_ACTIVE=true; return 0 ;; esac   # fail closed
  if [ -n "$NONCE" ] && [ -f "$WAKE_MARKER" ] && grep -q "$NONCE" "$WAKE_MARKER" 2>/dev/null; then
    return 0                                                          # human woke up
  fi
  local now; now=$(date +%s)
  [ "$now" -lt $((ENDS_EPOCH + grace)) ] && NIGHT_ACTIVE=true
  return 0
}

# true when PATH (absolute or relative to ROOT) is inside ROOT/OUT
in_output() {
  local p="$1"
  case "$p" in /*) ;; *) p="$ROOT/$p" ;; esac
  case "$p" in *"/../"*|*"/.."|"..") return 1 ;; esac
  case "$p" in "$ROOT/$OUT"/*) return 0 ;; esac
  return 1
}

# true for night-mode control files the agent must not touch while the floor is armed
is_night_control() {
  case "$1" in
    *"/night/.active"|*"/night/.human-wake"|*"/night/.stop-state"|*"/night/charter-"*|*"/config.yaml") return 0 ;;
  esac
  return 1
}
