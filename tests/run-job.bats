#!/usr/bin/env bats
# system/run-job and system/lib/lock.sh

load helpers
bats_require_minimum_version 1.5.0

FAKE="$REPO_SRC/tests/fixtures/fake-claude"
MOCK="$REPO_SRC/tests/fixtures/quiver-mock.sh"

setup() {
  setup_repo
  cd "$GTM_ROOT" || return 1
  set_conf QUIET_UNTIL 0
  set_conf MEMORY_BACKEND none
  set_conf HARNESS_BIN "$FAKE"
  export FAKE_CLAUDE_ARGV="$BATS_TEST_TMPDIR/argv"
  # Fake secret command: quiver-<product> resolves, anything else fails.
  cat > "$GTM_ROOT/system/secret" <<'EOF'
#!/usr/bin/env bash
case "$1" in
  get) case "$2" in quiver-*) printf 'tok-%s' "$2" ;; *) exit 1 ;; esac ;;
  check) shift; for h in "$@"; do case "$h" in quiver-*|ok-*) ;; *) exit 1 ;; esac; done ;;
esac
EOF
  chmod +x "$GTM_ROOT/system/secret"
  INBOX="$GTM_STATE_ROOT/decisions/inbox"
  fill_profile my-product
}

fill_profile() { # fill_profile <product>
  local d="$GTM_ROOT/profile/$1" f
  mkdir -p "$d"
  for f in product audience voice competitors sources; do
    printf '# %s\n\nFilled %s text.\n' "$f" "$f" > "$d/$f.md"
  done
}

# make_job <name> [schedule] [extra job.sh lines]: a session job that uses the fake harness.
make_job() {
  local name="$1" sched="${2:-daily 09:00}" extra="${3:-}"
  mkdir -p "$GTM_ROOT/jobs/$name"
  cat > "$GTM_ROOT/jobs/$name/job.sh" <<EOF
SCHEDULE="$sched"
PROMPT="Run the test job for \${GTM_PRODUCT}."
ALLOWED_TOOLS=("Read" "Bash(date *)")
$extra
EOF
  printf -- '---\nname: %s\ndescription: test\n---\n' "$name" > "$GTM_ROOT/jobs/$name/SKILL.md"
}

inbox_count() { # inbox_count <glob suffix>
  find "$INBOX" -maxdepth 1 -name "*$1" 2>/dev/null | wc -l | tr -d ' '
}

@test "runs hello job by hand" {
  run system/run-job hello
  [ "$status" -eq 0 ]
  [[ "$output" == *"Hello from GTM OS"* ]]
  [ "$(inbox_count -hello-my-product.md)" -eq 1 ]
  grep -q '^- D1 | my-product | hello | ' "$INBOX"/*-hello-my-product.md
  [ -f "$GTM_STATE_ROOT/runs/hello/my-product/$(date +%F).done" ]
}

@test "skips second run same day" {
  run system/run-job hello
  [ "$status" -eq 0 ]
  run system/run-job hello
  [ "$status" -eq 0 ]
  [[ "$output" == *"already ran today"* ]]
  [ "$(inbox_count -hello-my-product.md)" -eq 1 ]
}

@test "FORCE reruns" {
  system/run-job hello
  FORCE=1 run system/run-job hello
  [ "$status" -eq 0 ]
  [ "$(inbox_count -hello-my-product.md)" -eq 2 ]
}

@test "stale lock is taken over" {
  mkdir -p "$GTM_STATE_ROOT/locks"
  sleep 0 & dead=$!; wait "$dead"
  echo "$dead $(( $(date +%s) - 99999 ))" > "$GTM_STATE_ROOT/locks/hello.my-product.lock"
  run system/run-job hello
  [ "$status" -eq 0 ]
  [ "$(inbox_count -hello-my-product.md)" -eq 1 ]
  [ ! -f "$GTM_STATE_ROOT/locks/hello.my-product.lock" ]
}

@test "live lock makes a second run skip" {
  mkdir -p "$GTM_STATE_ROOT/locks"
  echo "$$ $(date +%s)" > "$GTM_STATE_ROOT/locks/hello.my-product.lock"
  run system/run-job hello
  [ "$status" -eq 0 ]
  [[ "$output" == *"another run"* ]]
  [ "$(inbox_count -hello-my-product.md)" -eq 0 ]
}

@test "lock library: take, hold, release, take over old lock" {
  . system/lib/config.sh
  . system/lib/lock.sh
  gtm_lock demo 60
  # Held by this live shell: another taker fails.
  ( GTM_LOCK_PID=424242; gtm_lock demo 60 ) && false
  gtm_unlock demo
  [ ! -f "$GTM_STATE_ROOT/locks/demo.lock" ]
  # Live PID but older than the timeout: taken over.
  echo "$$ $(( $(date +%s) - 120 ))" > "$GTM_STATE_ROOT/locks/demo.lock"
  ( GTM_LOCK_PID=424242; gtm_lock demo 60 )
  grep -q '^424242 ' "$GTM_STATE_ROOT/locks/demo.lock"
}

@test "all runs each product" {
  set_conf PRODUCTS "acme acme-cloud"
  fill_profile acme
  fill_profile acme-cloud
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  [ "$(inbox_count -fake-job-acme.md)" -eq 1 ]
  [ "$(inbox_count -fake-job-acme-cloud.md)" -eq 1 ]
  grep -q '^- D1 | acme | ' "$INBOX"/*-fake-job-acme.md
  grep -q '^- D1 | acme-cloud | ' "$INBOX"/*-fake-job-acme-cloud.md
  [ "$(grep -c '^--$' "$FAKE_CLAUDE_ARGV")" -eq 2 ]
}

@test "one product by name runs only that product" {
  set_conf PRODUCTS "acme acme-cloud"
  fill_profile acme-cloud
  make_job fake-job
  run system/run-job fake-job acme-cloud
  [ "$status" -eq 0 ]
  [ "$(inbox_count -fake-job-acme-cloud.md)" -eq 1 ]
  [ "$(inbox_count -fake-job-acme.md)" -eq 0 ]
  run system/run-job fake-job nope
  [ "$status" -eq 2 ]
}

@test "RUN_ONCE runs only for the first product" {
  set_conf PRODUCTS "acme acme-cloud"
  fill_profile acme
  fill_profile acme-cloud
  make_job once-job "weekly 1 09:00" "RUN_ONCE=1"
  run system/run-job once-job
  [ "$status" -eq 0 ]
  [ "$(inbox_count -once-job-acme.md)" -eq 1 ]
  [ "$(inbox_count -once-job-acme-cloud.md)" -eq 0 ]
}

@test "harness gets prompt, model, context, and files-mode store tools" {
  set_conf MODEL_fake_job "opus"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  a="$(cat "$FAKE_CLAUDE_ARGV")"
  [[ "$a" == *"-p"* ]]
  [[ "$a" == *"Run the test job for my-product."* ]]
  [[ "$a" == *"Filled competitors text."* ]]
  grep -qx -- '--model' "$FAKE_CLAUDE_ARGV"
  grep -qx 'opus' "$FAKE_CLAUDE_ARGV"
  grep -qx -- '--permission-mode' "$FAKE_CLAUDE_ARGV"
  grep -qx 'dontAsk' "$FAKE_CLAUDE_ARGV"
  grep -qx 'Read(outputs/\*\*)' "$FAKE_CLAUDE_ARGV"
  grep -qx 'Edit(knowledge/inbox/\*\*)' "$FAKE_CLAUDE_ARGV"
  run ! grep -q '^Write(' "$FAKE_CLAUDE_ARGV"
  grep -qx 'Bash(system/store \*)' "$FAKE_CLAUDE_ARGV"
  grep -qx 'Bash(date \*)' "$FAKE_CLAUDE_ARGV"
  run ! grep -q '^mcp__quiver' "$FAKE_CLAUDE_ARGV"
  # Notes and memory files are read only where the job itself allows it.
  run ! grep -qxE 'Read\((knowledge|memory)/\*\*\)' "$FAKE_CLAUDE_ARGV"
}

@test "a job's Write(path) rule reaches the session as one Edit(path) rule" {
  set_conf PRODUCTS "acme"
  fill_profile acme
  make_job fake-job "daily 09:00" 'ALLOWED_TOOLS+=("Write(state/fake-job/**)" "Edit(state/fake-job/**)")'
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  [ "$(grep -cx 'Edit(state/fake-job/\*\*)' "$FAKE_CLAUDE_ARGV")" -eq 1 ]
  run ! grep -q '^Write(' "$FAKE_CLAUDE_ARGV"
}

@test "a folder reached through a symlink runs the session from its real path" {
  make_job fake-job
  ln -s "$GTM_ROOT" "$BATS_TEST_TMPDIR/linked"
  export FAKE_CLAUDE_PWD="$BATS_TEST_TMPDIR/pwd"
  real="$(cd "$GTM_ROOT" && pwd -P)"
  GTM_ROOT="$BATS_TEST_TMPDIR/linked" run "$BATS_TEST_TMPDIR/linked/system/run-job" fake-job
  [ "$status" -eq 0 ]
  [ "$(cat "$FAKE_CLAUDE_PWD")" = "$real" ]
}

@test "quiver tools added only in quiver mode" {
  set_conf PRODUCTS "acme acme-cloud"
  fill_profile acme
  set_conf QUIVER_acme_cloud "hosted"
  set_conf QUIVER_URL_acme_cloud "https://acme-cloud.quiver.example/"
  export GTM_QUIVER_CURL="$MOCK"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  first="$(awk '/^--$/ { exit } { print }' "$FAKE_CLAUDE_ARGV")"
  second="$(awk 'seen { print } /^--$/ { seen = 1 }' "$FAKE_CLAUDE_ARGV")"
  # acme: files mode, no Quiver tools.
  [[ "$first" != *"mcp__quiver"* ]]
  [[ "$first" == *"Edit(outputs/**)"* ]]
  # acme-cloud: hosted Quiver, its own server's tools, no local output paths.
  [[ "$second" == *"mcp__quiver-acme-cloud__get_context"* ]]
  [[ "$second" == *"mcp__quiver-acme-cloud__save_artifact"* ]]
  [[ "$second" != *"apply_context_update"* ]]
  [[ "$second" != *"Edit(outputs/**)"* ]]
  [[ "$second" == *"Bash(system/memory *)"* ]]
}

@test "a clean run settles the same job's earlier failure decision" {
  make_job fake-job
  mkdir -p "$INBOX"
  printf '# fake-job my-product run 20260101T000000Z (failed)\n\n## Decisions\n- D1 | my-product | system | Job fake-job failed; rerun? | recommend: yes | evidence: none | artifact: none\n' \
    > "$INBOX/20260101T000000Z-fake-job-my-product.md"
  printf '# other-job my-product run 20260101T000000Z (failed)\n\n## Decisions\n' > "$INBOX/20260101T000000Z-other-job-my-product.md"
  run system/run-job fake-job my-product
  [ "$status" -eq 0 ]
  [ ! -e "$INBOX/20260101T000000Z-fake-job-my-product.md" ]
  [ -e "$INBOX/done/20260101T000000Z-fake-job-my-product.md" ]
  [ -e "$INBOX/20260101T000000Z-other-job-my-product.md" ]
}

@test "store unreachable becomes failure decision" {
  set_conf PRODUCTS "acme"
  set_conf QUIVER_acme "hosted"
  set_conf QUIVER_URL_acme "https://acme.quiver.example/"
  fake_bin deadcurl 'exit 7'
  export GTM_QUIVER_CURL=deadcurl
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -ne 0 ]
  [ ! -s "$FAKE_CLAUDE_ARGV" ]
  f="$(ls "$INBOX"/*-fake-job-acme*.md)"
  grep -q '^- D1 | acme | system | .*Quiver unreachable.*? | recommend: yes | evidence: file://' "$f"
  [ ! -f "$GTM_STATE_ROOT/runs/fake-job/acme/$(date +%F).done" ]
}

@test "incomplete profile becomes one fill-in decision" {
  rm -f "$GTM_ROOT/profile/my-product/competitors.md"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -ne 0 ]
  [ ! -s "$FAKE_CLAUDE_ARGV" ]
  f="$(ls "$INBOX"/*-fake-job-my-product*.md)"
  [ "$(grep -c '^- D' "$f")" -eq 1 ]
  grep -q 'Fill in profile/my-product/competitors.md, then rerun' "$f"
}

@test "NO_SESSION jobs skip the store context" {
  rm -f "$GTM_ROOT/profile/my-product/competitors.md"
  run system/run-job hello
  [ "$status" -eq 0 ]
  [ "$(inbox_count -hello-my-product.md)" -eq 1 ]
}

@test "timeout kills job and writes failure decision" {
  mkdir -p jobs/slow-job
  cat > jobs/slow-job/job.sh <<'EOF'
SCHEDULE="daily 09:00"
NO_SESSION=1
JOB_TIMEOUT=1
WORK() { sleep 5.4321; echo "slow-job-finished"; }
EOF
  start="$(date +%s)"
  run system/run-job slow-job
  took=$(( $(date +%s) - start ))
  [ "$status" -ne 0 ]
  [ "$took" -lt 5 ]
  [[ "$output" != *"slow-job-finished"* ]]
  grep -q 'timed out after 1s' "$INBOX"/*-slow-job-my-product*.md
  # The whole process group died: no orphaned sleep is left running.
  ! pgrep -f 'sleep 5.4321' >/dev/null
}

@test "failed WORK uses its failure line and FAIL_HINT" {
  mkdir -p jobs/bad-job
  cat > jobs/bad-job/job.sh <<'EOF'
SCHEDULE="daily 09:00"
NO_SESSION=1
FAIL_HINT="Check the widget"
WORK() { echo "working"; echo "failure: the widget broke"; return 1; }
EOF
  run system/run-job bad-job
  [ "$status" -eq 1 ]
  f="$(ls "$INBOX"/*-bad-job-my-product*.md)"
  grep -q '^- D1 | my-product | system | Job bad-job for my-product failed (the widget broke); Check the widget, then rerun it with FORCE=1 system/run-job bad-job my-product? | recommend: yes | evidence: file://' "$f"
}

@test "missing secret becomes failure decision" {
  make_job fake-job "daily 09:00" "NEEDS_SECRETS=(nope-key)"
  run system/run-job fake-job
  [ "$status" -ne 0 ]
  [ ! -s "$FAKE_CLAUDE_ARGV" ]
  grep -q 'system/secret set nope-key' "$INBOX"/*-fake-job-my-product*.md
}

@test "run record written" {
  set_conf MEMORY_BACKEND sqlite
  run system/run-job hello
  [ "$status" -eq 0 ]
  rec="$GTM_STATE_ROOT/runs/hello/my-product/runs.jsonl"
  [ -f "$rec" ]
  jq -e '.job == "hello" and .product == "my-product" and .exit == 0 and .decisions == 1 and (.job_hash | length == 64)' "$rec"
  [ "$(sqlite3 "$GTM_STATE_ROOT/memory.db" "SELECT count(*) FROM runs WHERE job='hello' AND exit_code=0 AND decision_count=1 AND length(job_hash)=64 AND ended_at IS NOT NULL;")" -eq 1 ]
  run system/memory recent --kind run
  [[ "$output" == *"hello"* ]]
  run system/memory recent --kind decision
  [[ "$output" == *"hello"* ]]
}

@test "saved report is recorded and checked" {
  set_conf MEMORY_BACKEND sqlite
  cat > "$BATS_TEST_TMPDIR/out.md" <<'EOF'
Saved the report.

## Decisions
- D1 | my-product | fake-job | Is this fine? | recommend: yes | evidence: https://example.com/a | artifact: none
EOF
  export FAKE_CLAUDE_OUT="$BATS_TEST_TMPDIR/out.md"
  make_job fake-job "daily 09:00" 'POST() { printf "# Report\n\nAll good.\n" > r.md; system/store save-report "$GTM_PRODUCT" fake-job r.md; rm -f r.md; }'
  # POST saves after the session here; a real session saves during it. Both count.
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  run system/memory recent --kind report
  [[ "$output" == *"outputs/reports/"* ]]
}

@test "check failure becomes decision" {
  cat > "$BATS_TEST_TMPDIR/out.md" <<'EOF'
Ran it.

## Decisions
- D1 | my-product | fake-job | This line is broken | recommend: maybe
EOF
  export FAKE_CLAUDE_OUT="$BATS_TEST_TMPDIR/out.md"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  f="$(ls "$INBOX"/*-fake-job-my-product-checks.md)"
  grep -q '^- D1 | my-product | checks | .*? | recommend: yes | evidence: file://' "$f"
  ev="$(sed -n 's/.*evidence: file:\/\/\([^ ]*\) .*/\1/p' "$f")"
  grep -q 'FAIL decisions-format' "$ev"
}

@test "harness failure becomes failure decision" {
  export FAKE_CLAUDE_EXIT=3
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 3 ]
  grep -q 'failed (harness exited 3)' "$INBOX"/*-fake-job-my-product*.md
}

@test "every jobs skip in quiet hours, FORCE overrides" {
  set_conf QUIET_UNTIL 24
  make_job tick-job "every 30"
  run system/run-job tick-job
  [ "$status" -eq 0 ]
  [[ "$output" == *"quiet hours"* ]]
  [ ! -s "$FAKE_CLAUDE_ARGV" ]
  FORCE=1 run system/run-job tick-job
  [ "$status" -eq 0 ]
  [ -s "$FAKE_CLAUDE_ARGV" ]
}

@test "every jobs have no day lock" {
  make_job tick-job "every 30"
  system/run-job tick-job
  system/run-job tick-job
  [ "$(grep -c '^--$' "$FAKE_CLAUDE_ARGV")" -eq 2 ]
}

@test "PATH comes from state/runner-path" {
  mkdir -p "$BATS_TEST_TMPDIR/rp"
  cp "$FAKE" "$BATS_TEST_TMPDIR/rp/gtm-fake-harness"
  set_conf HARNESS_BIN "gtm-fake-harness"
  echo "$BATS_TEST_TMPDIR/rp:/usr/bin:/bin" > "$GTM_STATE_ROOT/runner-path"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  [ -s "$FAKE_CLAUDE_ARGV" ]
}

@test "doctor reports the harness" {
  run system/run-job --doctor
  [ "$status" -eq 0 ]
  [[ "$output" == *"harness"* ]]
  set_conf HARNESS_BIN "no-such-harness-bin"
  run system/run-job --doctor
  [ "$status" -eq 1 ]
}

@test "bad usage" {
  run system/run-job
  [ "$status" -eq 2 ]
  run system/run-job 'Bad Name'
  [ "$status" -eq 2 ]
  run system/run-job no-such-job
  [ "$status" -ne 0 ]
}

# ---- run observability -------------------------------------------------------------------------------

@test "stream-json run records metrics, trace, and fingerprint" {
  set_conf MEMORY_BACKEND sqlite
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  grep -qx -- '--output-format' "$FAKE_CLAUDE_ARGV"
  grep -qx 'stream-json' "$FAKE_CLAUDE_ARGV"
  grep -qx -- '--verbose' "$FAKE_CLAUDE_ARGV"
  grep -qx -- '--max-budget-usd' "$FAKE_CLAUDE_ARGV"
  grep -qx '2.00' "$FAKE_CLAUDE_ARGV"
  # The final text was rebuilt: the decision was parsed and printed, the raw events were not.
  [[ "$output" == *"Ran the job for my-product."* ]]
  [[ "$output" != *'"type"'* ]]
  [ "$(inbox_count -fake-job-my-product.md)" -eq 1 ]
  rec="$GTM_STATE_ROOT/runs/fake-job/my-product/runs.jsonl"
  jq -e '.exit == 0 and .cost_usd == 0.0123 and .num_turns == 3 and .input_tokens == 10 and .output_tokens == 20
    and .cache_read_tokens == 300 and .cache_write_tokens == 400 and .tool_calls == {"Bash": 2, "Read": 1}
    and (.duration_ms | type == "number") and .checks_failed == 0 and .harness_version == "9.9.9 (Fake Claude)"
    and (.shared_hash | length == 64) and .prompt_bytes > 100' "$rec"
  trace="$(jq -r .trace "$rec")"
  [[ "$trace" == "$GTM_STATE_ROOT/runs/fake-job/my-product/"*.trace.jsonl ]]
  [ "$(jq -r 'select(.type == "result") | .subtype' "$trace")" = success ]
  [ "$(sqlite3 "$GTM_STATE_ROOT/memory.db" "SELECT cost_usd || ',' || num_turns || ',' || cache_write_tokens || ',' || checks_failed || ',' || tool_calls || ',' || (trace_path IS NOT NULL) || ',' || length(shared_hash) FROM runs WHERE job='fake-job';")" = '0.0123,3,400,0,{"Bash":2,"Read":1},1,64' ]
}

@test "plain-text output falls back: run succeeds with null metrics" {
  export FAKE_CLAUDE_PLAIN=1
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  [ "$(inbox_count -fake-job-my-product.md)" -eq 1 ]
  rec="$GTM_STATE_ROOT/runs/fake-job/my-product/runs.jsonl"
  jq -e '.exit == 0 and .cost_usd == null and .num_turns == null and .input_tokens == null and .tool_calls == null
    and .trace == null and (.duration_ms | type == "number") and .checks_failed == 0' "$rec"
  [ -z "$(find "$GTM_STATE_ROOT/runs/fake-job" -name '*.trace.jsonl')" ]
}

@test "NO_SESSION run records duration only" {
  run system/run-job hello
  [ "$status" -eq 0 ]
  jq -e '(.duration_ms | type == "number") and .cost_usd == null and .tool_calls == null and .trace == null
    and .prompt_bytes == null and .harness_version == null' "$GTM_STATE_ROOT/runs/hello/my-product/runs.jsonl"
}

@test "failed stream run still records its cost" {
  export FAKE_CLAUDE_EXIT=3 FAKE_CLAUDE_COST=0.5
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 3 ]
  jq -e '.exit == 3 and .cost_usd == 0.5 and .reason == "harness exited 3"' "$GTM_STATE_ROOT/runs/fake-job/my-product/runs.jsonl"
}

@test "spend limit: per-job override, off, and a stopped run" {
  set_conf MAX_BUDGET_fake_job "0.50"
  make_job fake-job "every 30"
  system/run-job fake-job
  grep -qx '0.50' "$FAKE_CLAUDE_ARGV"
  : > "$FAKE_CLAUDE_ARGV"
  set_conf MAX_BUDGET_fake_job "off"
  system/run-job fake-job
  [ "$(grep -cx -- '--max-budget-usd' "$FAKE_CLAUDE_ARGV")" -eq 0 ]
  set_conf MAX_BUDGET_fake_job "0.25"
  export FAKE_CLAUDE_SUBTYPE=error_max_budget_usd
  run system/run-job fake-job
  [ "$status" -ne 0 ]
  grep -q "stopped at its spend limit of \\\$0.25 per run" "$INBOX"/*-fake-job-my-product*.md
}

@test "old memory runs table is migrated" {
  set_conf MEMORY_BACKEND sqlite
  sqlite3 "$GTM_STATE_ROOT/memory.db" "CREATE TABLE runs (id INTEGER PRIMARY KEY AUTOINCREMENT, job TEXT NOT NULL,
    product TEXT NOT NULL, started_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')), ended_at TEXT,
    exit_code INTEGER, model TEXT, job_hash TEXT, decision_count INTEGER, log_path TEXT);
    INSERT INTO runs (job, product, exit_code) VALUES ('old-job', 'my-product', 0);"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  cols="$(sqlite3 "$GTM_STATE_ROOT/memory.db" "SELECT group_concat(name, ' ') FROM pragma_table_info('runs');")"
  for c in duration_ms cost_usd num_turns input_tokens output_tokens cache_read_tokens cache_write_tokens tool_calls checks_failed trace_path harness_version shared_hash prompt_bytes; do
    [[ " $cols " == *" $c "* ]] || { echo "missing $c"; return 1; }
  done
  [ "$(sqlite3 "$GTM_STATE_ROOT/memory.db" "SELECT count(*) FROM runs;")" -eq 2 ]
  [ "$(sqlite3 "$GTM_STATE_ROOT/memory.db" "SELECT cost_usd FROM runs WHERE job='fake-job';")" = 0.0123 ]
  # A second run on the migrated table works too.
  FORCE=1 run system/run-job fake-job
  [ "$status" -eq 0 ]
  [ "$(sqlite3 "$GTM_STATE_ROOT/memory.db" "SELECT count(*) FROM runs WHERE cost_usd IS NOT NULL;")" -eq 2 ]
}

@test "traces older than TRACE_KEEP_DAYS are pruned, runs.jsonl stays" {
  set_conf TRACE_KEEP_DAYS 3
  d="$GTM_STATE_ROOT/runs/other-job/my-product"
  mkdir -p "$d"
  echo '{}' > "$d/20200101T000000Z.trace.jsonl"
  touch -t 202001010000 "$d/20200101T000000Z.trace.jsonl"
  echo '{}' > "$d/fresh.trace.jsonl"
  echo '{"job":"other-job"}' > "$d/runs.jsonl"
  touch -t 202001010000 "$d/runs.jsonl"
  make_job fake-job
  run system/run-job fake-job
  [ "$status" -eq 0 ]
  [ ! -f "$d/20200101T000000Z.trace.jsonl" ]
  [ -f "$d/fresh.trace.jsonl" ]
  [ -f "$d/runs.jsonl" ]
  [ -n "$(find "$GTM_STATE_ROOT/runs/fake-job" -name '*.trace.jsonl')" ]
}

@test "every session prompt starts with the job brief and wraps facts as data" {
  make_job fake-job "daily 09:00" 'PRE() { echo "fact one"; }'
  run system/run-job fake-job my-product
  [ "$status" -eq 0 ]
  grep -q 'nobody is watching this session' "$FAKE_CLAUDE_ARGV"
  grep -q 'No `cd`, no chaining' "$FAKE_CLAUDE_ARGV"
  grep -q 'outputs/reports/YYYY/MM/<job>-<product>-<YYYY-MM-DD>.md' "$FAKE_CLAUDE_ARGV"
  grep -q '^Your task:$' "$FAKE_CLAUDE_ARGV"
  grep -q 'BEGIN DATA: facts gathered before this session' "$FAKE_CLAUDE_ARGV"
  grep -q 'BEGIN DATA: product context' "$FAKE_CLAUDE_ARGV"
  grep -qx -- '--disallowedTools' "$FAKE_CLAUDE_ARGV"
  grep -qx 'Read(./state/runs/\*\*/\*.trace.jsonl)' "$FAKE_CLAUDE_ARGV"
}

@test "large facts go to a file the session may read" {
  set_conf FACTS_MAX_BYTES 50
  make_job fake-job "daily 09:00" 'PRE() { printf "x%.0s" $(seq 1 200); echo; }'
  run system/run-job fake-job my-product
  [ "$status" -eq 0 ]
  f="$(ls "$GTM_STATE_ROOT"/run-facts/fake-job-my-product-*.md)"
  [ -s "$f" ]
  grep -q 'run-facts/fake-job-my-product-.*md (2' "$FAKE_CLAUDE_ARGV"
  grep -q '^Read(.*run-facts/fake-job-my-product-.*md)$' "$FAKE_CLAUDE_ARGV"
  ! grep -q 'BEGIN DATA: facts' "$FAKE_CLAUDE_ARGV"
}

@test "an overload error is retried once and the run succeeds" {
  set_conf RETRY_WAIT 0
  export FAKE_CLAUDE_FAIL_ONCE="$BATS_TEST_TMPDIR/failed-once"
  make_job fake-job
  run system/run-job fake-job my-product
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(grep -c '^--$' "$FAKE_CLAUDE_ARGV")" -eq 2 ]
  [ "$(inbox_count -fake-job-my-product-failed.md)" -eq 0 ]
  tail -n 1 "$GTM_STATE_ROOT/runs/fake-job/my-product/runs.jsonl" | jq -e '.retried == true and .exit == 0'
}

@test "a non-transient failure is not retried" {
  set_conf RETRY_WAIT 0
  export FAKE_CLAUDE_EXIT=1
  make_job fake-job
  run system/run-job fake-job my-product
  [ "$status" -ne 0 ]
  [ "$(grep -c '^--$' "$FAKE_CLAUDE_ARGV")" -eq 1 ]
}

@test "pause stops runs, FORCE still runs, resume clears it" {
  make_job fake-job
  run system/schedule pause "on vacation"
  [ "$status" -eq 0 ]
  run system/run-job fake-job my-product
  [ "$status" -eq 0 ]
  [[ "$output" == *"paused (on vacation)"* ]]
  [ ! -s "$FAKE_CLAUDE_ARGV" ]
  FORCE=1 run system/run-job fake-job my-product
  [ -s "$FAKE_CLAUDE_ARGV" ]
  : > "$FAKE_CLAUDE_ARGV"
  rm -f "$GTM_STATE_ROOT"/runs/fake-job/my-product/*.done
  run system/schedule resume
  [[ "$output" == *"Resumed"* ]]
  run system/run-job fake-job my-product
  [ "$status" -eq 0 ]
  [ -s "$FAKE_CLAUDE_ARGV" ]
}

@test "a failure sends one notification through NOTIFY_CMD" {
  printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$*" >> "%s"\n' "$BATS_TEST_TMPDIR/notes" > "$BATS_TEST_TMPDIR/notify"
  chmod +x "$BATS_TEST_TMPDIR/notify"
  set_conf NOTIFY_CMD "$BATS_TEST_TMPDIR/notify"
  export FAKE_CLAUDE_EXIT=1
  make_job fake-job
  run system/run-job fake-job my-product
  grep -q '^GTM OS: fake-job (my-product) failed: harness exited 1$' "$BATS_TEST_TMPDIR/notes"
}

# example_notify <word>: the NOTIFY_CMD example line from os.conf that contains <word>, uncommented.
example_notify() { grep -E "^#[[:space:]]+NOTIFY_CMD=.*$1" "$REPO_SRC/os.conf" | head -n 1 | sed -E 's/^#[[:space:]]+//'; }

@test "the os.conf ntfy example sends the message as curl's -d value" {
  line="$(example_notify ntfy.sh)"
  [ -n "$line" ]
  printf '%s\n' "$line" | sed 's|<your-topic>|my-topic|' >> "$GTM_CONF"
  # shellcheck disable=SC2016 # literal script text
  fake_bin curl 'for a in "$@"; do printf "%s\n" "$a"; done > "$BATS_TEST_TMPDIR/curl.argv"'
  export FAKE_CLAUDE_EXIT=1
  make_job fake-job
  run system/run-job fake-job my-product
  [ "$(tail -n 2 "$BATS_TEST_TMPDIR/curl.argv" | head -n 1)" = "-d" ]
  [ "$(tail -n 1 "$BATS_TEST_TMPDIR/curl.argv")" = "GTM OS: fake-job (my-product) failed: harness exited 1" ]
  grep -qx 'https://ntfy.sh/my-topic' "$BATS_TEST_TMPDIR/curl.argv"
}

@test "the os.conf osascript example passes the message as one run argument" {
  line="$(example_notify osascript)"
  [ -n "$line" ]
  printf '%s\n' "$line" >> "$GTM_CONF"
  # shellcheck disable=SC2016 # literal script text
  fake_bin osascript 'for a in "$@"; do printf "%s\n" "$a"; done > "$BATS_TEST_TMPDIR/osa.argv"'
  export FAKE_CLAUDE_EXIT=1
  make_job fake-job
  run system/run-job fake-job my-product
  cat "$BATS_TEST_TMPDIR/osa.argv"
  [ "$(sed -n 2p "$BATS_TEST_TMPDIR/osa.argv")" = "on run a" ]
  [ "$(sed -n 4p "$BATS_TEST_TMPDIR/osa.argv")" = 'display notification (item 1 of a) with title "GTM OS"' ]
  [ "$(sed -n 6p "$BATS_TEST_TMPDIR/osa.argv")" = "end run" ]
  [ "$(sed -n 7p "$BATS_TEST_TMPDIR/osa.argv")" = "GTM OS: fake-job (my-product) failed: harness exited 1" ]
  [ "$(wc -l < "$BATS_TEST_TMPDIR/osa.argv" | tr -d ' ')" = 7 ]
}

@test "harness runs as a hook child so project hooks stay quiet" {
  printf '#!/usr/bin/env bash\necho "child=${GTM_HOOK_CHILD:-}" >> "%s"\nexec "%s" "$@"\n' "$BATS_TEST_TMPDIR/env" "$FAKE" > "$BATS_TEST_TMPDIR/wrap"
  chmod +x "$BATS_TEST_TMPDIR/wrap"
  set_conf HARNESS_BIN "$BATS_TEST_TMPDIR/wrap"
  make_job fake-job
  run system/run-job fake-job my-product
  [ "$status" -eq 0 ]
  grep -qx 'child=1' "$BATS_TEST_TMPDIR/env"
}

@test "a session cannot raise decisions for another skill or product" {
  printf '## Decisions\n- D1 | my-product | fake-job | Track it? | recommend: yes | evidence: https://e.test/a | artifact: none\n- D2 | my-product | system | Rerun everything? | recommend: yes | evidence: https://e.test/b | artifact: none\n- D3 | other | quiver-feedback | File this Quiver issue: x? | recommend: yes | evidence: https://e.test/c | artifact: none\n' > "$BATS_TEST_TMPDIR/out.md"
  export FAKE_CLAUDE_OUT="$BATS_TEST_TMPDIR/out.md"
  make_job fake-job
  run system/run-job fake-job my-product
  f="$(ls "$INBOX"/*-fake-job-my-product.md)"
  cat "$f"
  grep -q '^- D1 | my-product | fake-job | Track it' "$f"
  grep -q '^- D2 | my-product | fake-job | Rerun everything' "$f"
  grep -q '^- D3 | my-product | fake-job | File this Quiver issue' "$f"
  ! grep -qE '\| (system|quiver-feedback) \|' "$f"
}
