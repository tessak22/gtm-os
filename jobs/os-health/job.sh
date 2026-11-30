# shellcheck shell=bash disable=SC2034  # SCHEDULE, PROMPT, ALLOWED_TOOLS, NO_SESSION are read by system/run-job
# os-health: weekly check of the OS itself. kb-health owns knowledge; this job owns the machinery.
# Sourced by system/run-job from the repo root, with GTM_PRODUCT, GTM_STORE_MODE, and GTM_RUN_DATE exported.
# Runs once per week for the first product in PRODUCTS (it checks the whole OS); other products print one line.
# PRE gathers the facts: system/doctor, failed runs (system/memory recent --kind run, plus failure items in the
# decision day files), check failures per job week over week, jobs changed since the last os-health run,
# decision-queue noise per job, and secrets enabled jobs need. The session judges them and proposes fixes.
# Two keys: a proposed change to a job or skill lands only after system/review and the checks pass AND the
# person says yes in /morning. This job never edits jobs, skills, system/, or AGENTS.md itself.
# Writes: one saved report through the store; state/os-health/job-hashes.tsv (POST, after a successful run).

SCHEDULE="weekly 1 09:30"

OH_DATE="${GTM_RUN_DATE:-$(date +%F)}"
OH_PRODUCT="${GTM_PRODUCT:-all}"
OH_STATE="${GTM_STATE_ROOT:-state}"
OH_HASHES="$OH_STATE/os-health/job-hashes.tsv"

# _oh_date DATE OFFSET FORMAT: DATE (YYYY-MM-DD) moved by OFFSET days (+N or -N), printed with FORMAT.
# BSD date (macOS) first, then GNU date (Linux).
_oh_date() {
  date -j -v"$2"d -f %Y-%m-%d "$1" "+$3" 2>/dev/null || date -d "$1 $2 days" "+$3" 2>/dev/null
}

_oh_first=""
for _oh_p in ${PRODUCTS:-}; do _oh_first="$_oh_p"; break; done
unset _oh_p

if [ -n "$_oh_first" ] && [ "$_oh_first" != "$OH_PRODUCT" ]; then
  NO_SESSION=1
  WORK() { echo "os-health $OH_PRODUCT: runs once a week, with the first product ($_oh_first)."; }
else
  PROMPT="Run headless, now. Load the job-conventions skill, then the os-health skill, and follow both exactly. \
The mechanical checks already ran; their results are in the facts below, so do not re-run them. Propose, don't \
apply: your only write is saving this report through the store (a same-day rerun replaces it). Never edit jobs, \
skills, system/, AGENTS.md, or os.conf. Never merge, push, post, or send. End with the Decisions block (exact pipe \
format) as the last thing you print, or no block if nothing merits one."

  ALLOWED_TOOLS=("Skill" "Read" "Glob" "Grep"
    "Bash(date *)" "Bash(ls *)" "Bash(wc *)" "Bash(head *)" "Bash(tail *)"
    "Bash(system/store *)" "Bash(system/memory recent *)" "Bash(system/memory search *)")

  PRE() {
    local cutoff7 cutoff14 cutoff28
    cutoff7="$(_oh_date "$OH_DATE" -7 %F)"
    cutoff14="$(_oh_date "$OH_DATE" -14 %F)"
    cutoff28="$(_oh_date "$OH_DATE" -28 %F)"
    echo "Run date: $OH_DATE. Enabled jobs: ${ENABLED_JOBS:-unknown}. Products: ${PRODUCTS:-unknown}."

    echo
    echo "## 1. Doctor"
    if [ -x system/doctor ]; then
      system/doctor 2>&1 | head -n 80
    else
      echo "system/doctor not present."
    fi

    echo
    echo "## 2. Runs (system/memory recent --kind run --limit 100)"
    if [ -x system/memory ]; then
      system/memory recent --kind run --limit 100 2>&1 | head -n 100
    else
      echo "system/memory not present."
    fi

    echo
    echo "## 3. Failure items in decision day files since $cutoff14 (count, job and reason)"
    oh_day_lines "$cutoff14" "" | awk -F' [|] ' '$3 == "system" || $3 == "checks" { print $4 }' \
      | sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}//g' | sort | uniq -c | sort -rn | head -n 15 | sed 's/^/  /'

    echo
    echo "## 4. Check failures per job, last 7 days vs the 7 before (CHANGED = job folder changed since the last os-health run)"
    oh_check_trend "$cutoff14" "$cutoff7"

    echo
    echo "## 5. Decision queue since $cutoff28, per job (raised, done, skipped, failed, open; NOISE = 3+ raised and over half skipped)"
    oh_noise "$cutoff28"

    echo
    echo "## 6. Secrets enabled jobs need (NEEDS_SECRETS)"
    oh_secrets
    return 0
  }

  # oh_day_lines FROM TO: decision lines from day files dated FROM..TO (TO empty = no upper bound), oldest first.
  oh_day_lines() {
    local f base
    for f in "$OH_STATE"/decisions/????-??-??.md; do
      [ -f "$f" ] || continue
      base="$(basename "$f" .md)"
      [[ "$base" < "$1" ]] && continue
      [ -n "$2" ] && [[ "$base" > "$2" ]] && continue
      grep -E '^- [0-9]+ [|] ' "$f"
    done
  }

  # oh_job_hash JOB: sha256 of every file in jobs/JOB, in name order.
  oh_job_hash() {
    local sum
    if command -v shasum >/dev/null 2>&1; then sum="shasum -a 256"; else sum="sha256sum"; fi
    find "jobs/$1" -type f | LC_ALL=C sort | while IFS= read -r f; do cat "$f"; done | $sum | cut -c1-16
  }

  # oh_check_trend FROM MID: per job, check-failure items dated FROM..MID vs after MID, and whether the job changed.
  oh_check_trend() {
    local j d prev last changed old new any=0
    for d in jobs/*/; do
      j="$(basename "$d")"
      prev="$(oh_day_lines "$1" "$2" | awk -F' [|] ' -v j="$j" '$3 == "checks" && index($4, j) { n++ } END { print n + 0 }')"
      last="$(oh_day_lines "$2" "" | awk -F' [|] ' -v j="$j" '$3 == "checks" && index($4, j) { n++ } END { print n + 0 }')"
      new="$(oh_job_hash "$j")"
      old=""
      [ -f "$OH_HASHES" ] && old="$(awk -F'\t' -v j="$j" '$1 == j { h = $2 } END { print h }' "$OH_HASHES")"
      changed=""
      if [ -n "$old" ] && [ "$old" != "$new" ]; then changed=" CHANGED"; fi
      if [ "$prev" -gt 0 ] || [ "$last" -gt 0 ] || [ -n "$changed" ]; then
        any=1
        if [ "$last" -gt "$prev" ]; then
          echo "  UP $j: $prev -> $last$changed"
        else
          echo "  $j: $prev -> $last$changed"
        fi
      fi
    done
    [ "$any" -eq 1 ] || echo "  none"
    [ -f "$OH_HASHES" ] || echo "  (first os-health run: no earlier job hashes to compare)"
  }

  # oh_noise FROM: per job, the latest status of each distinct item since FROM.
  oh_noise() {
    local out
    out="$(oh_day_lines "$1" "" | awk -F' [|] ' '
      { key = $3 "|" $4; st[key] = $2; sk[key] = $3 }
      END {
        for (k in st) { s = sk[k]; raised[s]++; c[s "," st[k]]++ }
        for (s in raised) {
          flag = (raised[s] >= 3 && c[s ",skipped"] * 2 > raised[s]) ? " NOISE" : ""
          printf "  %s: %d raised, %d done, %d skipped, %d failed, %d open%s\n", s, raised[s], c[s ",done"], c[s ",skipped"], c[s ",failed"], c[s ",open"], flag
        }
      }' | sort)"
    if [ -n "$out" ]; then printf '%s\n' "$out"; else echo "  none (no decision day files yet)"; fi
  }

  # oh_secrets: each handle named by an enabled job's NEEDS_SECRETS, and whether system/secret can read it.
  # The value is never printed.
  oh_secrets() {
    local j handles h any=0
    for j in ${ENABLED_JOBS:-}; do
      [ -f "jobs/$j/job.sh" ] || continue
      handles="$(sed -n 's/^[[:space:]]*NEEDS_SECRETS=(\(.*\)).*/\1/p' "jobs/$j/job.sh" | tr -d '"'"'")"
      for h in $handles; do
        any=1
        if [ -x system/secret ] && system/secret get "$h" >/dev/null 2>&1; then
          echo "  ok $j: $h"
        else
          echo "  MISSING $j: $h (set it with: system/secret set $h)"
        fi
      done
    done
    [ "$any" -eq 1 ] || echo "  none"
  }

  # Record job hashes only after the session succeeded, so next week's run compares against this one.
  POST() {
    local d j
    mkdir -p "$(dirname "$OH_HASHES")"
    : > "$OH_HASHES.tmp"
    for d in jobs/*/; do
      j="$(basename "$d")"
      printf '%s\t%s\t%s\n' "$j" "$(oh_job_hash "$j")" "$OH_DATE" >> "$OH_HASHES.tmp"
    done
    mv "$OH_HASHES.tmp" "$OH_HASHES"
  }
fi
