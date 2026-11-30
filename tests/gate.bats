#!/usr/bin/env bats
# system/gate: review plus evals before a change to a job or skill is kept.
# shellcheck disable=SC2016  # fake script text is single-quoted on purpose
load helpers

setup() {
  setup_repo
  export LOGF="$BATS_TEST_TMPDIR/calls"
  : > "$LOGF"
  # Fake review and eval: log their arguments; REVIEW_RC and EVAL_FAIL pick the outcome.
  fake_bin fake-review 'echo "review $*" >> "$LOGF"
case "${REVIEW_RC:-0}" in
  0) echo "No findings." ;;
  1) printf "1. A real problem.\n2. Another one.\n"; exit 1 ;;
  *) echo "review: harness failed" >&2; exit 3 ;;
esac'
  fake_bin fake-eval 'echo "eval $*" >> "$LOGF"
case "${EVAL_MODE:-pass}" in
  pass) echo "PASS case-1"; echo "PASS case-2" ;;
  fail) echo "PASS case-1"; echo "FAIL case-2: expected [x] got [y]"; exit 1 ;;
  error) echo "eval: no jobs/x/evals/expected.md" >&2; exit 2 ;;
esac'
  export GTM_GATE_REVIEW=fake-review GTM_GATE_EVAL=fake-eval
}

@test "gate passes a job when review and evals pass, and records the eval" {
  run "$GTM_ROOT/system/gate" rival-intel
  [ "$status" -eq 0 ]
  [ "${#lines[@]}" -eq 1 ]
  [[ "$output" == "gate rival-intel: passed. The review found nothing; evals passed 2 of 2." ]]
  grep -qx "review --paths jobs/rival-intel" "$LOGF"
  grep -qx "eval rival-intel" "$LOGF"
  rec="$(tail -1 "$GTM_STATE_ROOT/evals.jsonl")"
  [ "$(jq -r .job <<< "$rec")" = rival-intel ]
  [ "$(jq -r .pass <<< "$rec")" = 2 ]
  [ "$(jq -r .fail <<< "$rec")" = 0 ]
  [ "$(jq -r .date <<< "$rec")" = "$(date +%F)" ]
  [[ "$(jq -r .job_hash <<< "$rec")" =~ ^[0-9a-f]{64}$ ]]
}

@test "gate job hash matches the runner's recipe" {
  run "$GTM_ROOT/system/gate" rival-intel
  want="$(cd "$GTM_ROOT/jobs/rival-intel" && find . -type f ! -name '.DS_Store' | LC_ALL=C sort | while IFS= read -r f; do
    printf '%s\n' "$f"; cat "$f"; done | { shasum -a 256 2>/dev/null || sha256sum; } | cut -d' ' -f1)"
  [ "$(jq -r .job_hash < "$GTM_STATE_ROOT/evals.jsonl")" = "$want" ]
}

@test "gate fails when the review has findings, and names the log" {
  REVIEW_RC=1 run "$GTM_ROOT/system/gate" rival-intel
  [ "$status" -eq 1 ]
  [[ "$output" == "gate rival-intel: failed. The review found 2 problem(s); evals passed 2 of 2. Details: state/gate/rival-intel-"*".log" ]]
  log="$GTM_ROOT/${output##*Details: }"
  grep -q "A real problem" "$log"
}

@test "gate fails when an eval case fails or the review cannot run" {
  EVAL_MODE=fail run "$GTM_ROOT/system/gate" community-signals
  [ "$status" -eq 1 ]
  [[ "$output" == *"evals passed 1 of 2"* ]]
  [ "$(jq -r .fail < "$GTM_STATE_ROOT/evals.jsonl")" = 1 ]

  REVIEW_RC=3 run "$GTM_ROOT/system/gate" community-signals
  [ "$status" -eq 1 ]
  [[ "$output" == *"The review could not run"* ]]
}

@test "gate fails without a record when evals cannot run" {
  EVAL_MODE=error run "$GTM_ROOT/system/gate" rival-intel
  [ "$status" -eq 1 ]
  [[ "$output" == *"evals could not run for rival-intel"* ]]
  [ ! -s "$GTM_STATE_ROOT/evals.jsonl" ]
}

@test "gate on a job without evals runs only the review" {
  run "$GTM_ROOT/system/gate" weekly-report
  [ "$status" -eq 0 ]
  [[ "$output" == *"there are no evals for it"* ]]
  [ "$(grep -c '^eval ' "$LOGF")" -eq 0 ]
}

@test "gate on a skill reviews the skill; job-conventions runs every job's evals" {
  run "$GTM_ROOT/system/gate" morning
  [ "$status" -eq 0 ]
  grep -qx "review --paths skills/morning" "$LOGF"
  [ "$(grep -c '^eval ' "$LOGF")" -eq 0 ]

  : > "$LOGF"
  run "$GTM_ROOT/system/gate" job-conventions
  [ "$status" -eq 0 ]
  for d in "$GTM_ROOT"/jobs/*/evals; do
    grep -qx "eval $(basename "$(dirname "$d")")" "$LOGF" || { echo "missing $d"; return 1; }
  done
}

@test "gate reviews both folders when a job and a skill share a name" {
  run "$GTM_ROOT/system/gate" kb-health
  grep -qx "review --paths jobs/kb-health skills/kb-health" "$LOGF"
}

@test "gate rejects bad names" {
  run "$GTM_ROOT/system/gate"
  [ "$status" -eq 2 ]
  run "$GTM_ROOT/system/gate" "../etc"
  [ "$status" -eq 2 ]
  run "$GTM_ROOT/system/gate" no-such-thing
  [ "$status" -eq 2 ]
}

@test "morning sends every job and skill change through the gate and offers regression cases" {
  f="$GTM_ROOT/skills/morning/SKILL.md"
  grep -q 'system/gate <job-or-skill>' "$f"
  grep -q 'undo the whole change' "$f"
  grep -q 'Corrections become tests' "$f"
  grep -q 'jobs/<job>/evals/case-<next number>.md' "$f"
  grep -q 'do nothing without a yes' "$f"
}
