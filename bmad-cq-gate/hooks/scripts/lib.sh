#!/usr/bin/env bash
# bmad-cq-gate — shared helpers (sourced). Planning files are only READ here.
#
# json_str KEY        → value of the first JSON string field KEY on stdin (escapes decoded)
# in_project PATH     → true when PATH (abs or relative) is inside the project root
# is_planning PATH    → true for files that stay editable while CQs are Open
# blocking_cqs        → prints "CQ-NNN|title|stories" for every Open CQ that blocks coding
#     mode "story" (default): Open CQs affecting an in-progress/review story, or global ones
#                             (Affected stories blank, "-", "*", "all", "global")
#     mode "strict":          every Open CQ
#     "none" in Affected stories = affects no story → blocks only in strict mode
# Mode: env CQ_GATE_MODE, else `cq.gate_mode` (or legacy `cq_gate_mode`) in config.yaml

ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
ROOT="${ROOT%/}"; ROOT="${ROOT%\\}"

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

# normalise a path: backslashes → /, /c/x → c:/x, lower-case (Windows is case-insensitive)
norm_path() {
  printf '%s' "$1" | sed -E 's#\\#/#g; s#^/([A-Za-z])/#\1:/#; s#/+#/#g; s#/$##' | tr '[:upper:]' '[:lower:]'
}

# --- locate config.yaml and the output folder ----------------------------------------
CFG=""
if [ -f "$ROOT/bmad-output/config.yaml" ]; then
  CFG="$ROOT/bmad-output/config.yaml"
else
  for c in "$ROOT"/*/config.yaml; do
    [ -f "$c" ] && grep -q '^bmad_version:' "$c" 2>/dev/null && { CFG="$c"; break; }
  done
fi

cfg_val() {  # cfg_val key → value of the first "key:" line in config.yaml (flat grep)
  [ -n "$CFG" ] || return 0
  grep -m1 -E "^[[:space:]]*$1:" "$CFG" \
    | sed -E "s/^[[:space:]]*$1:[[:space:]]*//; s/[[:space:]]+#.*$//; s/^[\"']//; s/[\"'][[:space:]]*$//; s/[[:space:]]+$//"
}

OUT="bmad-output"
if [ -n "$CFG" ]; then
  v=$(cfg_val output_folder)
  case "$v" in ""|*"{{"*) OUT=$(basename "$(dirname "$CFG")") ;; *) OUT="$v" ;; esac
fi
OUT="${OUT%/}"

find_log() {
  for p in "$(cfg_val cq_log)" "$OUT/cq-log.md" "docs/cq-log.md"; do
    [ -n "$p" ] || continue
    case "$p" in /*|[A-Za-z]:*) f="$p" ;; *) f="$ROOT/$p" ;; esac
    [ -f "$f" ] && { echo "$f"; return; }
  done
}

in_project() {
  case "$1" in
    /*|[A-Za-z]:*) ;;            # absolute → compare below
    *) return 0 ;;               # relative → resolved against the project root
  esac
  p=$(norm_path "$1"); r=$(norm_path "$ROOT")
  case "$p" in "$r"/*) return 0 ;; esac
  return 1
}

is_planning() {
  p=$(norm_path "$1"); o=$(norm_path "$OUT")
  case "/$p" in
    */"$o"/*|*/docs/*|*/.claude/*|*.md|*.mdx) return 0 ;;
  esac
  return 1
}

active_stories() {  # story ids (e.g. 2.1) currently in-progress or review
  sf=$(cfg_val stories_folder); [ -z "$sf" ] && sf="$OUT/stories"
  case "$sf" in /*|[A-Za-z]:*) sd="$sf" ;; *) sd="$ROOT/$sf" ;; esac
  if [ -d "$sd" ]; then
    for f in "$sd"/*.md; do
      [ -f "$f" ] || continue
      grep -qiE '^\*\*Status:\*\*[[:space:]]*(in-progress|review)|^status:[[:space:]]*"?(in-progress|review)' "$f" \
        && basename "$f" | grep -oE '^[0-9]+\.[0-9]+'
    done
  fi
  for s in "$ROOT/$OUT/sprint-status.yaml" "$ROOT/$OUT/implementation-artifacts/sprint-status.yaml"; do
    [ -f "$s" ] && grep -E ':[[:space:]]*"?(in-progress|review)' "$s" \
      | sed -E 's/^[[:space:]]*-?[[:space:]]*"?([0-9]+)[-.]([0-9]+).*/\1.\2/' | grep -E '^[0-9]+\.[0-9]+$'
  done
}

blocking_cqs() {
  log=$(find_log); [ -z "$log" ] && return 0
  mode="${CQ_GATE_MODE:-}"
  [ -z "$mode" ] && mode=$(cfg_val gate_mode)
  [ -z "$mode" ] && mode=$(cfg_val cq_gate_mode)
  mode="${mode:-story}"
  active=" $(active_stories | sort -u | tr '\n' ' ') "
  awk -v mode="$mode" -v active="$active" '
    { sub(/\r$/, "") }
    /<!--/ && !/-->/ { c = 1; next }
    c { if (/-->/) c = 0; next }
    /^\| *CQ-[0-9]+ *\|/ {                       # overview row → affected stories (column 4)
      split($0, col, "|"); rid = col[2]; gsub(/[ \t]/, "", rid); aff[rid] = col[5]; inrow[rid] = 1
    }
    /^##+ *CQ-[0-9]+/ {
      line = $0; sub(/^##+ */, "", line)
      id = line; sub(/[: \t].*$/, "", id)
      t = line; sub(/^CQ-[0-9]+:? */, "", t); title[id] = t; order[++k] = id
    }
    /^- \*\*Status:\*\*/ && id != "" && !(id in st) {
      s = $0; sub(/^- \*\*Status:\*\*[ \t]*/, "", s); split(s, w, /[ \t]/); st[id] = w[1]
    }
    END {
      for (i = 1; i <= k; i++) {
        id = order[i]; if (st[id] != "Open") continue
        a = aff[id]; gsub(/^[ \t]+|[ \t]+$/, "", a); la = tolower(a)
        if (mode == "strict") hit = 1
        else if (la == "none") hit = 0
        else if (la == "" || la == "-" || la == "*" || la == "all" || la == "global" || la == "(global)") hit = 1
        else {
          hit = 0; m = split(a, ss, /[ ,;]+/)
          for (j = 1; j <= m; j++) { x = ss[j]; sub(/^story-?/, "", x); if (x != "" && index(active, " " x " ")) hit = 1 }
        }
        if (hit) print id "|" title[id] "|" (la == "" || la == "-" ? "(global)" : a)
      }
    }' "$log"
}
