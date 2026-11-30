#!/usr/bin/env bats
# system/runs, and the run metrics it surfaces in state-of-work and the os-health PRE.
# Expected output holds literal dollar amounts, so many patterns are single-quoted on purpose.
# shellcheck disable=SC2016

load helpers

setup() {
  setup_repo
  cd "$GTM_ROOT" || return 1
  set_conf MEMORY_BACKEND none
  set_conf QUIET_UNTIL 0
  NOW="$(date -u +%FT%TZ)"
  OLD="$(date -u -v-10d +%FT%TZ 2>/dev/null || date -u -d '10 days ago' +%FT%TZ)"
}

# add_run <job> <product> <json fields>: append one run record.
add_run() {
  mkdir -p "$GTM_STATE_ROOT/runs/$1/$2"
  jq -nc --arg j "$1" --arg p "$2" --argjson f "$3" \
    '{job: $j, product: $p, exit: 0, decisions: 0, reason: "", log: "/tmp/x.log"} + $f' \
    >> "$GTM_STATE_ROOT/runs/$1/$2/runs.jsonl"
}

seed() {
  add_run alpha my-product "{\"started_at\": \"$OLD\", \"ended_at\": \"$OLD\", \"cost_usd\": 0.40, \"duration_ms\": 20000}"
  add_run alpha my-product "{\"started_at\": \"$NOW\", \"ended_at\": \"$NOW\", \"cost_usd\": 1.25, \"duration_ms\": 125000,
    \"decisions\": 2, \"num_turns\": 7, \"input_tokens\": 12345, \"output_tokens\": 678, \"cache_read_tokens\": 1000,
    \"cache_write_tokens\": 2000, \"tool_calls\": {\"Bash\": 3, \"Read\": 9}, \"checks_failed\": 1,
    \"trace\": \"$GTM_STATE_ROOT/runs/alpha/my-product/t.trace.jsonl\"}"
  # A key-shaped string, split so the repo's own leak scan does not flag this file.
  local key="sk""-ant-abcdefghijklmnopqrstuvwxyz0123456789"
  add_run beta my-product "{\"started_at\": \"$NOW\", \"ended_at\": \"$NOW\", \"exit\": 3, \"cost_usd\": 0.10,
    \"duration_ms\": 5000, \"reason\": \"harness exited 3 with $key\"}"
  # A record from before metrics existed, and a line that is not JSON.
  add_run gamma my-product "{\"started_at\": \"$NOW\", \"ended_at\": \"$NOW\"}"
  echo 'not json' >> "$GTM_STATE_ROOT/runs/gamma/my-product/runs.jsonl"
  echo '{}' > "$GTM_STATE_ROOT/runs/alpha/my-product/t.trace.jsonl"
}

@test "no runs yet" {
  run system/runs
  [ "$status" -eq 0 ]
  [[ "$output" == *"No runs recorded yet"* ]]
  run system/runs summary
  [ "$status" -eq 0 ]
  [[ "$output" == *"No runs in this window."* ]]
  run system/runs --json
  [ "$output" = "[]" ]
}

@test "default lists recent runs, newest first, with redacted reasons" {
  seed
  run system/runs
  [ "$status" -eq 0 ]
  [[ "$output" == *"When"*"Job"*"Product"*"Result"*"Duration"*"Cost"*"Decisions"* ]]
  [[ "$output" == *"alpha"*"ok, 1 check(s) failed"*"2m 05s"*'$1.25'* ]]
  [[ "$output" == *"beta"*"failed: harness exited 3 with [redacted]"* ]]
  [[ "$output" != *"sk-ant-"* ]]
  [[ "$output" == *"gamma"*"ok"* ]]
  [ "$(printf '%s\n' "$output" | grep -c 'my-product')" -eq 4 ]
}

@test "default --json is the last 20 records, newest first" {
  seed
  for _ in $(seq 1 25); do add_run delta my-product "{\"started_at\": \"$NOW\", \"ended_at\": \"$NOW\"}"; done
  run system/runs --json
  [ "$status" -eq 0 ]
  [ "$(printf '%s' "$output" | jq 'length')" -eq 20 ]
  run system/runs --json
  printf '%s' "$output" | jq -e 'all(.[]; .reason | test("sk-ant") | not)'
}

@test "summary: per job, totals, comparison, slowest and most expensive" {
  seed
  run system/runs summary
  [ "$status" -eq 0 ]
  [[ "$output" == *"Runs in the last 7 day(s)"* ]]
  printf '%s\n' "$output" | grep -E '^  alpha +1 +0 +0% +\$1\.25 +\$1\.25 +2m 05s +1$'
  printf '%s\n' "$output" | grep -E '^  beta +1 +1 +100% +\$0\.10'
  [[ "$output" == *'Total spend: $1.35 over 3 run(s), 1 failed (1 run(s) with no cost recorded).'* ]]
  [[ "$output" == *'alpha: cost $0.40 -> $1.25 (up 212%)'* ]]
  [[ "$output" == *"Slowest runs:"*"1. alpha my-product"*"2m 05s"* ]]
  [[ "$output" == *"Most expensive runs:"*"1. alpha"*'$1.25'* ]]
  [[ "$output" != *"Monthly budget"* ]]
}

@test "summary --days and --json" {
  seed
  run system/runs summary --days 30 --json
  [ "$status" -eq 0 ]
  printf '%s' "$output" | jq -e '.days == 30 and .total.runs == 4 and .total.failed == 1
    and (.total.total_cost_usd * 100 | round) == 175 and (.jobs | map(.job)) == ["alpha", "beta", "gamma"]
    and (.jobs[0].avg_duration_ms == 72500) and .slowest[0].job == "alpha" and .most_expensive[0].cost_usd == 1.25
    and .monthly.budget_usd == null and .monthly.over == false'
  run system/runs summary --days 0
  [ "$status" -eq 2 ]
}

@test "summary flags the monthly budget" {
  seed
  set_conf MONTHLY_BUDGET "1.50"
  run system/runs summary
  [[ "$output" == *'Monthly budget: $1.75 spent in the last 30 days of $1.50. OVER BUDGET.'* ]]
  run system/runs summary --json
  printf '%s' "$output" | jq -e '.monthly.over == true and .monthly.budget_usd == 1.5'
}

@test "show: last run, log, trace, tool calls" {
  seed
  run system/runs show alpha
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Last run of alpha for my-product"* ]]
  [[ "$output" == *'Cost:          $1.25'* ]]
  [[ "$output" == *"Turns:         7"* ]]
  [[ "$output" == *"input 12,345, output 678"* ]]
  [[ "$output" == *"Log:           /tmp/x.log"* ]]
  [[ "$output" == *"Trace:         $GTM_STATE_ROOT/runs/alpha/my-product/t.trace.jsonl"* ]]
  [[ "$output" == *"Tool calls:"*"Read: 9"*"Bash: 3"* ]]
  run system/runs show alpha my-product --json
  [ "$status" -eq 0 ]
  printf '%s' "$output" | jq -e '.tool_calls.Read == 9 and .trace_exists == true and .cost_usd == 1.25'
  rm -f "$GTM_STATE_ROOT/runs/alpha/my-product/t.trace.jsonl"
  run system/runs show alpha
  [[ "$output" == *"(deleted: traces are kept 30 days)"* ]]
  run system/runs show gamma
  [[ "$output" == *"Cost:          -"* ]]
  [[ "$output" == *"not recorded"* ]]
  run system/runs show nope
  [ "$status" -eq 1 ]
  run system/runs show alpha other-product
  [ "$status" -eq 1 ]
}

@test "bad usage" {
  run system/runs bogus
  [ "$status" -eq 2 ]
  run system/runs show
  [ "$status" -eq 2 ]
  run system/runs summary --nope
  [ "$status" -eq 2 ]
}

@test "works end to end after a real run with MEMORY_BACKEND=none" {
  set_conf HARNESS_BIN "$REPO_SRC/tests/fixtures/fake-claude"
  mkdir -p profile/my-product jobs/fake-job
  for f in product audience voice competitors sources; do printf '# %s\n\nFilled.\n' "$f" > "profile/my-product/$f.md"; done
  printf 'SCHEDULE="daily 09:00"\nPROMPT="Run it."\nALLOWED_TOOLS=("Read")\n' > jobs/fake-job/job.sh
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  run system/runs show fake-job
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *'Cost:          $0.01'* ]]
  [[ "$output" == *"Bash: 2"* ]]
  [[ "$output" == *".trace.jsonl"* ]]
}

@test "state-of-work shows this week's spend and failed runs" {
  seed
  run system/state-of-work
  [ "$status" -eq 0 ]
  [[ "$output" == *'This week: $1.35 spent over 3 run(s), 1 failed (system/runs summary).'* ]]
  [[ "$output" != *"OVER MONTHLY BUDGET"* ]]
  set_conf MONTHLY_BUDGET "1.00"
  run system/state-of-work
  [[ "$output" == *'OVER MONTHLY BUDGET: $1.75 in the last 30 days, budget $1.00.'* ]]
}

@test "state-of-work with no runs says so" {
  run system/state-of-work
  [[ "$output" == *"This week: no runs recorded."* ]]
}

@test "os-health PRE prints the run summary" {
  seed
  GTM_RUN_DATE="$(date +%F)"
  export GTM_PRODUCT=my-product GTM_RUN_DATE GTM_STATE_ROOT
  . system/lib/config.sh
  gtm_load_conf
  . jobs/os-health/job.sh
  run PRE
  [ "$status" -eq 0 ]
  [[ "$output" == *"## 7. Run cost, duration, and failures"* ]]
  [[ "$output" == *'Total spend: $1.35'* ]]
}
