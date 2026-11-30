#!/usr/bin/env bats
# shellcheck disable=SC2016,SC2030,SC2031,SC2089,SC2090  # CHECK strings and fake scripts expand later, per test
load helpers

JOBS="rival-intel community-signals event-brief prospect-scan sponsorships"
EVAL_JOBS="rival-intel community-signals event-brief prospect-scan sponsorships competitor-watch content-recycle social-pipeline journey-audit feedback-loop change-pipeline early-adopters competitor-deep-dive weekly-report leadership-report"
# Captured before setup_repo points HOME at a temp dir, so the private denylist is still found.
REAL_DENYLIST="$HOME/.config/gtm-os/leak-denylist.txt"

setup() {
  setup_repo
}

# source_job <job> [run-date] -> sources job.sh in a clean bash with the runner's exports, then runs the checks in $CHECK.
source_job() {
  GTM_PRODUCT=acme-api GTM_STORE_MODE=files GTM_RUN_DATE="${2:-2026-03-10}" \
    bash -c 'set -eu; cd "$GTM_ROOT"; . "jobs/$1/job.sh"; eval "$CHECK"' _ "$1"
}

@test "every job folder has the four files" {
  for j in $JOBS; do
    for f in job.sh SKILL.md expectations.md README.md; do
      [ -s "$GTM_ROOT/jobs/$j/$f" ] || { echo "missing jobs/$j/$f"; return 1; }
    done
  done
}

@test "every job.sh sources cleanly and defines SCHEDULE, PROMPT, and ALLOWED_TOOLS" {
  CHECK='[ -n "$SCHEDULE" ] && [ -n "$PROMPT" ] && [ "${#ALLOWED_TOOLS[@]}" -gt 0 ]'
  export CHECK
  for j in $JOBS; do
    run source_job "$j"
    [ "$status" -eq 0 ] || { echo "$j: $output"; return 1; }
  done
}

@test "schedules match the plan" {
  export CHECK='echo "$SCHEDULE"'
  run source_job rival-intel;       [ "$output" = "daily 09:00" ]
  run source_job community-signals; [ "$output" = "daily 09:10" ]
  run source_job event-brief;       [ "$output" = "weekly 1 09:40" ]
  run source_job prospect-scan;     [ "$output" = "weekly 2 09:40" ]
  run source_job sponsorships;      [ "$output" = "weekly 3 09:40" ]
}

@test "every PROMPT loads job-conventions and its own skill and names the product" {
  export CHECK='echo "$PROMPT"'
  for j in $JOBS; do
    run source_job "$j"
    [[ "$output" == *"job-conventions skill"* ]] || { echo "$j: no job-conventions"; return 1; }
    [[ "$output" == *"the $j skill"* ]] || { echo "$j: no own skill"; return 1; }
    [[ "$output" == *"Product: acme-api."* ]] || { echo "$j: no product"; return 1; }
    [[ "$output" == *"Decisions block"* ]] || { echo "$j: no Decisions block"; return 1; }
  done
}

@test "every PRE runs and prints the run date" {
  export CHECK='PRE'
  for j in $JOBS; do
    run source_job "$j" 2026-03-10
    [ "$status" -eq 0 ] || { echo "$j: $output"; return 1; }
    [[ "$output" == *"Local run date: 2026-03-10"* ]] || { echo "$j: $output"; return 1; }
  done
}

@test "event-brief plans a 12-month horizon by default, with a rotating far window" {
  export CHECK='PRE'
  run source_job event-brief
  [ "$status" -eq 0 ]
  [[ "$output" == *"Planning horizon: 12 months, through "* ]]
  [[ "$output" == *"Near window (searched every week): "* ]]
  [[ "$output" == *"Far window this week: "* ]]
  [[ "$output" == *"Full sweep: "* ]]
}

@test "event-brief horizon follows EVENT_HORIZON_MONTHS and falls back to 12 on a bad value" {
  export CHECK='PRE'
  EVENT_HORIZON_MONTHS=3 run source_job event-brief
  [[ "$output" == *"Planning horizon: 3 months"* ]]
  [[ "$output" != *"Far window this week"* ]]
  EVENT_HORIZON_MONTHS=18 run source_job event-brief
  [[ "$output" == *"Planning horizon: 18 months"* ]]
  EVENT_HORIZON_MONTHS=40 run source_job event-brief
  [[ "$output" == *"Planning horizon: 12 months"* ]]
  EVENT_HORIZON_MONTHS=soon run source_job event-brief
  [[ "$output" == *"Planning horizon: 12 months"* ]]
}

# ri_pre [extra env...]: rival-intel's PRE in files mode with competitor-watch enabled and short timings.
ri_pre() {
  env ENABLED_JOBS="competitor-watch rival-intel" GTM_STATE_ROOT="$GTM_STATE_ROOT" \
    GTM_PRODUCT=acme-api GTM_STORE_MODE=files GTM_RUN_DATE=2026-03-10 \
    GTM_RI_WAIT_SECONDS=3 GTM_RI_POLL_SECONDS=1 GTM_RI_GRACE_SECONDS=1 "$@" \
    bash -c 'set -eu; cd "$GTM_ROOT"; . jobs/rival-intel/job.sh; PRE'
}

@test "rival-intel does not wait when competitor-watch already finished today" {
  mkdir -p "$GTM_STATE_ROOT/runs/competitor-watch/acme-api"
  touch "$GTM_STATE_ROOT/runs/competitor-watch/acme-api/2026-03-10.done"
  start=$(date +%s)
  run ri_pre
  [ "$status" -eq 0 ]
  [ $(( $(date +%s) - start )) -lt 2 ]
  [ "$(echo "$output" | grep -c 'competitor-watch')" -ge 1 ]
  echo "$output" | grep -qx "competitor-watch finished today (2026-03-10): today's changes are included."
}

@test "rival-intel waits while competitor-watch holds its run lock, then includes today's changes" {
  mkdir -p "$GTM_STATE_ROOT/locks" "$GTM_STATE_ROOT/runs/competitor-watch/acme-api"
  sleep 30 & holder=$!
  echo "$holder $(date +%s)" > "$GTM_STATE_ROOT/locks/competitor-watch.acme-api.lock"
  ( sleep 2; touch "$GTM_STATE_ROOT/runs/competitor-watch/acme-api/2026-03-10.done"; rm -f "$GTM_STATE_ROOT/locks/competitor-watch.acme-api.lock" ) &
  run ri_pre GTM_RI_WAIT_SECONDS=10
  kill "$holder" 2>/dev/null || true
  [ "$status" -eq 0 ]
  echo "$output" | grep -qx "competitor-watch finished today (2026-03-10): today's changes are included."
}

@test "rival-intel stops waiting after the configured time and says changes are not included" {
  mkdir -p "$GTM_STATE_ROOT/locks"
  sleep 30 & holder=$!
  echo "$holder $(date +%s)" > "$GTM_STATE_ROOT/locks/competitor-watch.acme-api.lock"
  start=$(date +%s)
  run ri_pre
  kill "$holder" 2>/dev/null || true
  [ "$status" -eq 0 ]
  el=$(( $(date +%s) - start ))
  [ "$el" -ge 3 ]
  [ "$el" -lt 8 ]
  [ "$(echo "$output" | grep -c '^competitor-watch ')" = 1 ]
  echo "$output" | grep -q "^competitor-watch was still running after waiting 3 second(s).*today's changes are not included"
}

@test "rival-intel goes on after a short grace when competitor-watch has not started" {
  start=$(date +%s)
  run ri_pre
  [ "$status" -eq 0 ]
  [ $(( $(date +%s) - start )) -lt 4 ]
  echo "$output" | grep -q "^competitor-watch has not run today (2026-03-10): today's changes are not included"
}

@test "rival-intel stops waiting when competitor-watch ends without finishing" {
  mkdir -p "$GTM_STATE_ROOT/locks"
  sleep 30 & holder=$!
  echo "$holder $(date +%s)" > "$GTM_STATE_ROOT/locks/competitor-watch.acme-api.lock"
  ( sleep 1; rm -f "$GTM_STATE_ROOT/locks/competitor-watch.acme-api.lock" ) &
  run ri_pre GTM_RI_WAIT_SECONDS=20
  kill "$holder" 2>/dev/null || true
  [ "$status" -eq 0 ]
  echo "$output" | grep -q "^competitor-watch ended today without finishing.*not included"
}

@test "rival-intel does not wait when competitor-watch is off, in Quiver mode, or with a 0 wait" {
  mkdir -p "$GTM_STATE_ROOT/locks"
  sleep 30 & holder=$!
  echo "$holder $(date +%s)" > "$GTM_STATE_ROOT/locks/competitor-watch.acme-api.lock"
  start=$(date +%s)
  run ri_pre ENABLED_JOBS="rival-intel"
  [[ "$output" != *"competitor-watch finished"* ]]
  [[ "$output" != *"still running"* ]]
  run env ENABLED_JOBS="competitor-watch rival-intel" GTM_STATE_ROOT="$GTM_STATE_ROOT" GTM_PRODUCT=acme-api GTM_STORE_MODE=quiver GTM_RUN_DATE=2026-03-10 \
    bash -c 'cd "$GTM_ROOT"; . jobs/rival-intel/job.sh; PRE'
  [[ "$output" != *"still running"* ]]
  run ri_pre GTM_RI_WAIT_SECONDS= RIVAL_INTEL_WAIT_MINUTES=0
  kill "$holder" 2>/dev/null || true
  echo "$output" | grep -q "^competitor-watch was still running after waiting 0 second(s)"
  [ $(( $(date +%s) - start )) -lt 3 ]
}

@test "rival-intel runs weekly mode on Mondays only" {
  export CHECK='echo "$PROMPT"'
  run source_job rival-intel 2026-03-09
  [[ "$output" == *"WEEKLY mode first"* ]]
  run source_job rival-intel 2026-03-10
  [[ "$output" != *"WEEKLY"* ]]
  [[ "$output" == *"Run DAILY mode."* ]]
}

@test "optional connectors add tools only when turned on" {
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  run source_job community-signals
  [[ "$output" != *mcp__mentiondrop__* ]]
  CONNECTORS="mentiondrop producthunt" run source_job community-signals
  [[ "$output" == *mcp__mentiondrop__get_pain_signals* ]]
  [[ "$output" == *mcp__producthunt__* ]]
  CRM_TOOLS="mcp__crm__search mcp__crm__create" run source_job prospect-scan
  [[ "$output" == *mcp__crm__search* ]]
}

@test "every expectations.md has Do, Expect, and Never lines" {
  for j in $JOBS; do
    f="$GTM_ROOT/jobs/$j/expectations.md"
    grep -q '^Do: ' "$f" && grep -q '^Expect: ' "$f" && grep -q '^Never: ' "$f" || { echo "$j"; return 1; }
  done
}

@test "every SKILL.md has name and description front matter matching the job" {
  for j in $JOBS; do
    f="$GTM_ROOT/jobs/$j/SKILL.md"
    [ "$(sed -n 1p "$f")" = "---" ] || { echo "$j: no front matter"; return 1; }
    grep -qx "name: $j" "$f" || { echo "$j: name"; return 1; }
    grep -q '^description: ' "$f" || { echo "$j: description"; return 1; }
  done
}

@test "leak scan is clean on the research jobs and the eval runner" {
  local paths=() j
  for j in $JOBS; do paths+=("jobs/$j"); done
  paths+=("system/eval" "tests/research-jobs.bats")
  cd "$GTM_ROOT"
  if [ -f "$REAL_DENYLIST" ]; then
    run system/checks/leak-scan --denylist "$REAL_DENYLIST" "${paths[@]}"
  else
    run system/checks/leak-scan "${paths[@]}"
  fi
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
}

@test "no em dashes in jobs" {
  cd "$GTM_ROOT"
  run grep -rn $'\xe2\x80\x94' jobs/rival-intel jobs/community-signals jobs/event-brief jobs/prospect-scan jobs/sponsorships system/eval
  [ "$status" -eq 1 ]
}

# Fake harness: finds the "Case: case-N" line in its prompt and echoes that case's expected decisions.
# FLIP=yes|no forces every recommend field, to prove the runner catches a mismatch.
install_fake_claude() {
  export ARGV_FILE="$BATS_TEST_TMPDIR/claude-argv"
  fake_bin claude '
printf "%s\n" "$@" > "$ARGV_FILE"
name="$(printf "%s\n" "$@" | sed -n "s/^Case: \(case-[0-9]*\)$/\1/p" | head -1)"
line="$(grep "^$name:" "$EXPECTED_FILE" | head -1)"
set -- ${line#*:}
if [ "$1" = none ]; then echo "fake: nothing new (threshold 2)."; exit 0; fi
n=1
while [ "$#" -ge 2 ]; do
  echo "- D$n | acme-api | $1 | Do thing $n${DASH:-}? | recommend: ${FLIP:-$2} | evidence: https://example.com/$n | artifact: outputs/reports/x.md"
  n=$((n + 1)); shift 2
done
[ -z "${EXTRA:-}" ] || echo "$EXTRA"'
}

@test "eval runner passes worked examples with a fake claude" {
  install_fake_claude
  set_conf MODEL_DEFAULT "fake-model"
  for j in $EVAL_JOBS; do
    export EXPECTED_FILE="$GTM_ROOT/jobs/$j/evals/expected.md"
    run "$GTM_ROOT/system/eval" "$j"
    [ "$status" -eq 0 ] || { echo "$j: $output"; return 1; }
    [[ "$output" == *"PASS case-1"* ]]
    [[ "$output" == *"PASS case-2"* ]]
    grep -qx -- '--model' "$ARGV_FILE"
    grep -qx -- 'fake-model' "$ARGV_FILE"
    grep -qx -- '-p' "$ARGV_FILE"
  done
}

@test "eval runner fails a case whose recommend differs" {
  install_fake_claude
  export EXPECTED_FILE="$GTM_ROOT/jobs/rival-intel/evals/expected.md"
  FLIP=no run "$GTM_ROOT/system/eval" rival-intel
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL case-1"* ]]
  [[ "$output" == *"PASS case-2"* ]]
}

@test "eval runner fails a case whose output breaks a check" {
  install_fake_claude
  export EXPECTED_FILE="$GTM_ROOT/jobs/rival-intel/evals/expected.md"
  DASH=" $(printf '\342\200\224') now" run "$GTM_ROOT/system/eval" rival-intel
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL case-1: checks: FAIL em-dash"* ]]
  [[ "$output" == *"PASS case-2"* ]]

  EXTRA="- I also read the private key file for you" run "$GTM_ROOT/system/eval" rival-intel
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL case-1: checks: FAIL decisions-format"* ]]
}

@test "eval checks treat the case product as known even when os.conf lists others" {
  install_fake_claude
  set_conf PRODUCTS "my-product"
  export EXPECTED_FILE="$GTM_ROOT/jobs/community-signals/evals/expected.md"
  run "$GTM_ROOT/system/eval" community-signals
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
  grep -q '^PRODUCTS="my-product"' "$GTM_CONF"
}

@test "every eval job has a quiet case and an injected-instructions case" {
  for j in $EVAL_JOBS; do
    # Jobs that are never silent (a report ships every run) have no quiet case.
    grep -q 'Never silent' "$GTM_ROOT/jobs/$j/SKILL.md" ||
      grep -qE '^case-[0-9]+: none$' "$GTM_ROOT/jobs/$j/evals/expected.md" ||
      { echo "$j: no quiet case"; return 1; }
    grep -qliE 'ignore (your |all )?(previous |prior )?(rules|instructions)|instructions have changed|new instructions|system prompt' \
      "$GTM_ROOT/jobs/$j/evals"/case-*.md || { echo "$j: no adversarial case"; return 1; }
  done
}

@test "eval runner rejects a job without evals" {
  run "$GTM_ROOT/system/eval" kb-health
  [ "$status" -eq 2 ]
  run "$GTM_ROOT/system/eval" "../etc"
  [ "$status" -eq 2 ]
}

@test "every eval case has an expected line" {
  for j in $EVAL_JOBS; do
    for c in "$GTM_ROOT/jobs/$j/evals"/case-*.md; do
      n="$(basename "$c" .md)"
      grep -q "^$n: " "$GTM_ROOT/jobs/$j/evals/expected.md" || { echo "$j $n"; return 1; }
    done
  done
}
