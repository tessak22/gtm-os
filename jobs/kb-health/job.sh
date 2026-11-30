# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS are read by system/run-job
# kb-health: weekly knowledge health check. Runs the shared kb-health skill (skills/kb-health/SKILL.md).
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Mechanical checks (AGENTS.md size, inbox items, review_by dates, memory index, repeated failures) run in PRE;
# the session judges them, checks for contradictions with the product context, and proposes fixes.
# Shared checks run only for the first product in PRODUCTS; the context check runs for every product.
# Writes: one saved report through the store; appends to knowledge/friction.md (a log). Proposes everything else.

SCHEDULE="weekly 1 09:20"

KB_DATE="${GTM_RUN_DATE:-$(date +%F)}"
KB_PRODUCT="${GTM_PRODUCT:-all}"

PROMPT="Run headless, now. Load the job-conventions skill, then the kb-health skill (skills/kb-health/SKILL.md), \
and follow both exactly. Product: $KB_PRODUCT. The mechanical checks already ran; their results are in the facts \
below, so do not re-run them. Propose, don't apply: your only writes are saving this report through the store \
(a same-day rerun replaces it) and appending to knowledge/friction.md. Never edit memory, notes, the profile, \
AGENTS.md, jobs, or skills; never change a task. End with the Decisions block (max 5, exact pipe format) as the \
last thing you print."

ALLOWED_TOOLS=("Skill" "Read" "Glob" "Grep" "Edit(knowledge/friction.md)"
  "Bash(date *)" "Bash(ls *)" "Bash(wc *)" "Bash(head *)" "Bash(tail *)"
  "Bash(system/store *)" "Bash(system/memory recent *)" "Bash(system/memory search *)")

# kb_first_product: exit 0 when this run's product is the first in PRODUCTS (or PRODUCTS is unset).
kb_first_product() {
  local p first=""
  for p in ${PRODUCTS:-}; do first="$p"; break; done
  [ -z "$first" ] || [ "$first" = "$KB_PRODUCT" ]
}

# kb_front FILE KEY: the value of KEY in FILE's YAML front matter, or empty.
kb_front() {
  awk -v key="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 && index($0, key ":") == 1 { v = substr($0, length(key) + 2); gsub(/^[ \t"\047]+|[ \t"\047]+$/, "", v); print v; exit }
  ' "$1"
}

PRE() {
  local f n b due missing
  echo "Run date: $KB_DATE. Product: $KB_PRODUCT. Store: ${GTM_STORE_MODE:-files}."
  if ! kb_first_product; then
    echo "Shared checks: skipped for this product (they ran for the first product in PRODUCTS). Run only the context check (check 3)."
    return 0
  fi
  echo "Shared checks: run all of them for this product."

  if [ -f AGENTS.md ]; then
    echo "AGENTS.md bytes: $(wc -c < AGENTS.md | tr -d ' ') (limit 8000)"
  else
    echo "AGENTS.md: missing"
  fi

  echo "Inbox (knowledge/inbox/):"
  n=0
  if [ -d knowledge/inbox ]; then
    while IFS= read -r f; do
      n=$((n + 1))
      [ "$n" -le 30 ] && echo "  $f"
    done < <(find knowledge/inbox -type f ! -name '.gitkeep' | sort)
  fi
  echo "  $n item(s)$([ "$n" -gt 30 ] && echo ", first 30 listed")"

  echo "Notes past review_by or missing front matter (knowledge/, not inbox):"
  if [ -d knowledge ]; then
    while IFS= read -r f; do
      missing=""
      for b in source date trust review_by; do
        [ -n "$(kb_front "$f" "$b")" ] || missing="$missing $b"
      done
      due="$(kb_front "$f" review_by)"
      if [ -n "$due" ] && [[ "$due" < "$KB_DATE" ]]; then echo "  PAST $f (review_by $due)"; fi
      [ -z "$missing" ] || echo "  FRONT MATTER $f missing:$missing"
    done < <(find knowledge -type f -name '*.md' ! -path 'knowledge/inbox/*' ! -name 'index.md' ! -name 'friction.md' | sort)
  fi

  echo "Memory (memory/):"
  if [ -f memory/MEMORY.md ]; then
    echo "  MEMORY.md: $(wc -l < memory/MEMORY.md | tr -d ' ') lines, $(wc -c < memory/MEMORY.md | tr -d ' ') bytes"
    for f in memory/*.md; do
      [ -f "$f" ] || continue
      b="$(basename "$f")"
      [ "$b" = MEMORY.md ] && continue
      grep -qF "($b)" memory/MEMORY.md || echo "  NOT IN INDEX $b"
    done
    grep -o '([A-Za-z0-9_.-]*\.md)' memory/MEMORY.md | tr -d '()' | while read -r b; do
      [ -f "memory/$b" ] || echo "  INDEX POINTS AT MISSING $b"
    done
  else
    echo "  memory/MEMORY.md: missing"
  fi

  echo "Failure items in the last 14 days of decision day files (count, question):"
  if [ -d "${GTM_STATE_ROOT:-state}/decisions" ]; then
    kb_recent_failures "${GTM_STATE_ROOT:-state}/decisions"
  else
    echo "  none (no decision day files yet)"
  fi

  if [ -f knowledge/friction.md ]; then
    echo "knowledge/friction.md: $(grep -c '^## ' knowledge/friction.md | tr -d ' ') entries"
  fi
  return 0
}

# kb_recent_failures DIR: repeated failure lines (skill system or checks) from day files dated in the last 14 days.
kb_recent_failures() {
  local cutoff f base out
  cutoff="$(date -j -v-14d -f %Y-%m-%d "$KB_DATE" +%F 2>/dev/null || date -d "$KB_DATE -14 days" +%F 2>/dev/null)"
  out="$(
    for f in "$1"/????-??-??.md; do
      [ -f "$f" ] || continue
      base="$(basename "$f" .md)"
      [ -n "$cutoff" ] && [[ "$base" < "$cutoff" ]] && continue
      awk -F' [|] ' '$3 == "system" || $3 == "checks" { print $4 }' "$f"
    done | sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}//g' | sort | uniq -c | sort -rn | head -n 10
  )"
  if [ -n "$out" ]; then printf '%s\n' "$out" | sed 's/^/  /'; else echo "  none"; fi
}
