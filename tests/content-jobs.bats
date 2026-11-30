#!/usr/bin/env bats
# shellcheck disable=SC2016,SC2030,SC2031  # CHECK strings expand inside the sourced job, per test
load helpers

JOBS="social-pipeline content-recycle weekly-report leadership-report kb-health os-health"
# Captured before setup_repo points HOME at a temp dir, so the private denylist is still found.
REAL_DENYLIST="$HOME/.config/gtm-os/leak-denylist.txt"

setup() {
  setup_repo
}

# source_job <job> [run-date] [store-mode] -> sources job.sh in a clean bash from the repo root with the
# runner's exports, then runs the checks in $CHECK.
source_job() {
  GTM_PRODUCT=acme-api GTM_STORE_MODE="${3:-files}" GTM_RUN_DATE="${2:-2026-12-07}" \
    bash -c 'set -eu; cd "$GTM_ROOT"; . "jobs/$1/job.sh"; eval "$CHECK"' _ "$1"
}

# A draft in outputs/drafts/ with front matter. Usage: draft <name> <publish_date> <published>
draft() {
  mkdir -p "$GTM_ROOT/outputs/drafts"
  printf -- '---\ntitle: %s post\npublish_date: %s\npublished: %s\n---\nBody.\n' "$1" "$2" "$3" > "$GTM_ROOT/outputs/drafts/$1.md"
}

@test "every job folder has the four files" {
  for j in $JOBS; do
    for f in job.sh SKILL.md expectations.md README.md; do
      [ -s "$GTM_ROOT/jobs/$j/$f" ] || { echo "missing jobs/$j/$f"; return 1; }
    done
  done
}

@test "every job.sh sources cleanly and defines SCHEDULE plus a session or NO_SESSION work" {
  export CHECK='[ -n "$SCHEDULE" ] || exit 1
    if [ "${NO_SESSION:-0}" = 1 ]; then declare -F WORK >/dev/null
    else [ -n "$PROMPT" ] && [ "${#ALLOWED_TOOLS[@]}" -gt 0 ]; fi'
  for mode in files quiver; do
    for j in $JOBS; do
      run source_job "$j" 2026-12-07 "$mode"
      [ "$status" -eq 0 ] || { echo "$j ($mode): $output"; return 1; }
    done
  done
}

@test "schedules match the plan" {
  export CHECK='echo "$SCHEDULE"'
  run source_job social-pipeline;   [ "$output" = "weekly 4 09:40" ]
  run source_job content-recycle;   [ "$output" = "weekly 5 09:25" ]
  run source_job weekly-report;     [ "$output" = "weekly 1 09:45" ]
  run source_job leadership-report; [ "$output" = "weekly 1 09:50" ]
  run source_job kb-health;         [ "$output" = "weekly 1 09:20" ]
  run source_job os-health;         [ "$output" = "weekly 1 09:30" ]
}

@test "every PROMPT loads job-conventions and its own skill and ends with Decisions" {
  export CHECK='echo "$PROMPT"'
  for j in $JOBS; do
    run source_job "$j" 2026-12-07 quiver
    [[ "$output" == *"job-conventions skill"* ]] || { echo "$j: no job-conventions"; return 1; }
    [[ "$output" == *"the $j skill"* ]] || { echo "$j: no own skill"; return 1; }
    [[ "$output" == *"Decisions block"* ]] || { echo "$j: no Decisions block"; return 1; }
  done
}

@test "every PRE runs" {
  export CHECK='if declare -F PRE >/dev/null; then PRE; else WORK; fi'
  for j in $JOBS; do
    run source_job "$j" 2026-12-07 quiver
    [ "$status" -eq 0 ] || { echo "$j: $output"; return 1; }
  done
}

@test "leadership-report skips non-first Monday" {
  export CHECK='echo "NO_SESSION=${NO_SESSION:-0}"; if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else echo "$PROMPT"; PRE; fi'
  run source_job leadership-report 2026-12-14
  [ "$status" -eq 0 ]
  [[ "$output" == *"NO_SESSION=1"* ]]
  [[ "$output" == *"leadership-report acme-api: not the first Monday"* ]]

  run source_job leadership-report 2026-12-07
  [ "$status" -eq 0 ]
  [[ "$output" == *"NO_SESSION=0"* ]]
  [[ "$output" == *"Reporting period: November 2026"* ]]

  LEADERSHIP_RUN_ANYWAY=1 run source_job leadership-report 2026-12-14
  [[ "$output" == *"NO_SESSION=0"* ]]

  run source_job leadership-report not-a-date
  [[ "$output" == *"NO_SESSION=1"* ]]
  [[ "$output" == *"failure:"* ]]
}

@test "weekly-report asks for numbers when template empty" {
  export CHECK='PRE'
  [ ! -e "$GTM_ROOT/outputs/weekly-numbers.md" ]
  run source_job weekly-report 2026-12-07
  [ "$status" -eq 0 ]
  [[ "$output" == *"This week (last full Mon to Sun): 2026-11-30 to 2026-12-06."* ]]
  [[ "$output" == *"created it from the template"* ]]
  [[ "$output" == *"Raise the fill-in decision"* ]]
  cmp -s "$GTM_ROOT/outputs/weekly-numbers.md" "$GTM_ROOT/jobs/weekly-report/weekly-numbers.template.md"

  # Still the template: empty for this week.
  run source_job weekly-report 2026-12-07
  [[ "$output" == *"is empty for the week of 2026-11-30"* ]]
  [[ "$output" == *"Raise the fill-in decision"* ]]

  # Filled in: no fill-in decision.
  printf '## Week of 2026-11-30\n\n| Metric | Value | Source |\n|---|---|---|\n| Signups | 42 | billing export |\n' \
    >> "$GTM_ROOT/outputs/weekly-numbers.md"
  run source_job weekly-report 2026-12-07
  [[ "$output" == *"has numbers for the week of 2026-11-30"* ]]
  [[ "$output" != *"Raise the fill-in decision"* ]]

  # The skill carries the rule.
  grep -q 'Fill in outputs/weekly-numbers.md for the week of' "$GTM_ROOT/jobs/weekly-report/SKILL.md"
}

@test "connector tools are added only when listed in os.conf" {
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  run source_job weekly-report
  [[ "$output" != *mcp__analytics__query* ]]
  TOOLS_weekly_report="mcp__analytics__query" run source_job weekly-report
  [[ "$output" == *mcp__analytics__query* ]]
}

@test "social-pipeline is silent without drafts and lists drafts in the window" {
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else PRE; fi'
  run source_job social-pipeline 2026-12-03
  [ "$output" = "social-pipeline acme-api: nothing new (threshold 1)." ]

  draft inwindow 2026-11-26 true
  draft tooold 2026-10-01 true
  run source_job social-pipeline 2026-12-03
  [[ "$output" == *"Window: 2026-11-23"*"2026-12-06"* ]]
  [[ "$output" == *"inwindow post"* ]]
  [[ "$output" != *"tooold"* ]]

  # Quiver mode never skips: the calendar lives in Quiver.
  rm -rf "$GTM_ROOT/outputs/drafts"
  run source_job social-pipeline 2026-12-03 quiver
  [[ "$output" == *"get_content_calendar"* ]]
}

@test "content-recycle raises due stages once and records them after the run" {
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else PRE; REPORTS=outputs/reports/r.md POST; fi'
  run source_job content-recycle 2026-12-04
  [ "$output" = "content-recycle acme-api: nothing new (threshold 1)." ]

  draft twoweeks 2026-11-10 true
  draft threemonths 2026-08-01 true
  draft unpublished 2026-08-01 false
  draft fresh 2026-12-01 true
  run source_job content-recycle 2026-12-04
  [ "$status" -eq 0 ]
  [[ "$output" == *$'twoweeks\t2w\tthread'* ]]
  [[ "$output" == *$'threemonths\t3m\tthread'* ]]
  [[ "$output" != *"unpublished"* ]]
  [[ "$output" != *$'fresh\t'* ]]
  grep -q $'^twoweeks\t2w\tthread' "$GTM_STATE_ROOT/content-recycle/acme-api.tsv"

  # Same stage again: nothing due.
  run source_job content-recycle 2026-12-04
  [ "$output" = "content-recycle acme-api: nothing new (threshold 1)." ]

  # Next stage uses the next unused format.
  run source_job content-recycle 2026-12-23
  [[ "$output" == *$'twoweeks\t6w\tcommunity answer'* ]]
}

@test "content-recycle records nothing when the run saved no report or artifact" {
  draft twoweeks 2026-11-10 true
  export CHECK='PRE >/dev/null; REPORTS="" ARTIFACTS="" POST'
  run source_job content-recycle 2026-12-04
  [ "$status" -eq 0 ]
  [[ "$output" == *"no report or artifact saved; stages not recorded"* ]]
  [ ! -s "$GTM_STATE_ROOT/content-recycle/acme-api.tsv" ]
  export CHECK='PRE >/dev/null; ARTIFACTS="https://acme.quivergtm.dev/artifacts/abc" POST'
  run source_job content-recycle 2026-12-04
  grep -q $'^twoweeks\t2w\tthread' "$GTM_STATE_ROOT/content-recycle/acme-api.tsv"
}

@test "os-health reads each job's real NEEDS_SECRETS, not a text match" {
  mkdir -p "$GTM_ROOT/jobs/needs-key" "$GTM_ROOT/jobs/maybe-key"
  printf 'SCHEDULE="weekly 1 09:00"\nNEEDS_SECRETS=(demo-api-key)\nPROMPT="x"\n' > "$GTM_ROOT/jobs/needs-key/job.sh"
  # A key named in the file that this configuration does not need.
  printf 'SCHEDULE="weekly 1 09:00"\nif [ "${EXTRACT_BACKEND:-web}" = premium ]; then\n  NEEDS_SECRETS=(premium-api-key)\nfi\nPROMPT="x"\n' > "$GTM_ROOT/jobs/maybe-key/job.sh"
  cat > "$GTM_ROOT/system/secret" <<'EOF2'
#!/usr/bin/env bash
[ "$1" = check ] && [ "$2" = demo-api-key ]
EOF2
  chmod +x "$GTM_ROOT/system/secret"
  export CHECK='oh_secrets'
  ENABLED_JOBS="needs-key maybe-key competitor-watch" PRODUCTS="acme-api" EXTRACT_BACKEND=web run source_job os-health
  [ "$status" -eq 0 ]
  [[ "$output" == *"ok needs-key: demo-api-key"* ]]
  [[ "$output" != *"premium-api-key"* ]]
  ENABLED_JOBS="maybe-key" PRODUCTS="acme-api" EXTRACT_BACKEND=premium run source_job os-health
  [[ "$output" == *"MISSING maybe-key: premium-api-key"* ]]
}

@test "kb-health points at the shared kb-health skill" {
  grep -q 'skills/kb-health/SKILL.md' "$GTM_ROOT/jobs/kb-health/SKILL.md"
  export CHECK='echo "$PROMPT"'
  run source_job kb-health
  [[ "$output" == *"skills/kb-health/SKILL.md"* ]]
}

@test "kb-health and os-health shared checks run once across products" {
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else PRE; fi'
  PRODUCTS="other acme-api" run source_job os-health
  [[ "$output" == *"os-health acme-api: runs once a week, with the first product (other)."* ]]
  PRODUCTS="acme-api other" run source_job os-health
  [[ "$output" == *"## 1. Doctor"* ]]
  PRODUCTS="other acme-api" run source_job kb-health
  [[ "$output" == *"Shared checks: skipped"* ]]
  PRODUCTS="acme-api other" run source_job kb-health
  [[ "$output" == *"AGENTS.md bytes:"* ]]
}

@test "os-health flags noisy jobs and records job hashes after the run" {
  mkdir -p "$GTM_STATE_ROOT/decisions"
  {
    echo "## acme-api"
    for n in 1 2 3; do echo "- $n | skipped | sponsorships | Add sponsor $n? | recommend: yes | evidence: https://example.com/$n | artifact: x"; done
  } > "$GTM_STATE_ROOT/decisions/2026-12-01.md"
  export CHECK='PRE; POST'
  run source_job os-health 2026-12-07
  [ "$status" -eq 0 ]
  [[ "$output" == *"sponsorships: 3 raised, 0 done, 3 skipped, 0 failed, 0 open NOISE"* ]]
  grep -q $'^weekly-report\t' "$GTM_STATE_ROOT/os-health/job-hashes.tsv"
}

@test "every expectations.md has Do, Expect, and Never lines" {
  for j in $JOBS; do
    f="$GTM_ROOT/jobs/$j/expectations.md"
    grep -q '^Do: ' "$f" && grep -q '^Expect: ' "$f" && grep -q '^Never: ' "$f" || { echo "$j"; return 1; }
  done
}

@test "every SKILL.md has name and description front matter" {
  for j in $JOBS; do
    f="$GTM_ROOT/jobs/$j/SKILL.md"
    [ "$(sed -n 1p "$f")" = "---" ] || { echo "$j: no front matter"; return 1; }
    grep -q "^name: $j" "$f" || { echo "$j: name"; return 1; }
    grep -q '^description: ' "$f" || { echo "$j: description"; return 1; }
  done
}

@test "leak scan is clean on the content, reporting, and system jobs" {
  local paths=() j
  for j in $JOBS; do paths+=("jobs/$j"); done
  paths+=("tests/content-jobs.bats")
  cd "$GTM_ROOT"
  if [ -f "$REAL_DENYLIST" ]; then
    run system/checks/leak-scan --denylist "$REAL_DENYLIST" "${paths[@]}"
  else
    run system/checks/leak-scan "${paths[@]}"
  fi
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
}

@test "no em dashes in these jobs" {
  cd "$GTM_ROOT"
  run grep -rn $'\xe2\x80\x94' jobs/social-pipeline jobs/content-recycle jobs/weekly-report jobs/leadership-report jobs/kb-health jobs/os-health tests/content-jobs.bats
  [ "$status" -eq 1 ]
}

@test "kb-health flags notes missing from the notes index and stale lines" {
  export CHECK='PRE'
  printf -- '---\nsource: me\ndate: 2026-12-01\ntrust: verified\nreview_by: 2027-06-01\n---\n# Boiler\nThe plumber said replace the valve.\n' > "$GTM_ROOT/knowledge/2026-12-01.md"
  printf -- '- `gone.md`: a note that was deleted\n' > "$BATS_TEST_TMPDIR/line"
  awk -v add="$(cat "$BATS_TEST_TMPDIR/line")" '{ print } /^- `editorial-principles.md`:/ { print add }' \
    "$GTM_ROOT/knowledge/index.md" > "$BATS_TEST_TMPDIR/idx" && mv "$BATS_TEST_TMPDIR/idx" "$GTM_ROOT/knowledge/index.md"
  PRODUCTS="acme-api" run source_job kb-health
  [[ "$output" == *"NO LINE 2026-12-01.md"* ]]
  [[ "$output" == *"LINE POINTS AT MISSING gone.md"* ]]
  [[ "$output" != *"NO LINE editorial-principles.md"* ]]
}

@test "kb-health notes index is clean on a fresh repo" {
  export CHECK='PRE'
  PRODUCTS="acme-api" run source_job kb-health
  [[ "$output" == *"every note has a line"* ]]
}
