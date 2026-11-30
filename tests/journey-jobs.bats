#!/usr/bin/env bats
# journey-audit, feedback-loop, and change-pipeline: job contract, schedules, scoped tools, PRE facts,
# and their scripts (pages.sh, ledger.sh, detect.sh). No network: fetch and gh are fakes.
# shellcheck disable=SC2016,SC2030,SC2031  # CHECK strings and fake scripts expand later, per test
load helpers

JOBS="journey-audit feedback-loop change-pipeline"
REAL_DENYLIST="$HOME/.config/gtm-os/leak-denylist.txt"
STAGES="Discovery|First Impression|Onboarding Setup|First Value|Adoption|Expansion|Advocacy"

setup() {
  setup_repo
}

# source_job <job> [run-date] [store-mode] -> sources job.sh like the runner, then runs $CHECK.
source_job() {
  GTM_PRODUCT=acme-api GTM_STORE_MODE="${3:-files}" GTM_RUN_DATE="${2:-2026-12-08}" \
    bash -c 'set -eu; cd "$GTM_ROOT"; . "jobs/$1/job.sh"; eval "$CHECK"' _ "$1"
}

# A fake page server for pages.sh: FAKE_PAGES/<sanitized url> holds the body; a missing file fails.
fake_fetch() {
  export FAKE_PAGES="$BATS_TEST_TMPDIR/pages"
  mkdir -p "$FAKE_PAGES"
  fake_bin fakefetch 'f="$FAKE_PAGES/$(printf "%s" "$1" | tr -c "A-Za-z0-9" _)"; [ -f "$f" ] || exit 1; cat "$f"'
  export GTM_JA_FETCH="$BATS_TEST_TMPDIR/bin/fakefetch"
}
page() { printf '<html><script>var x=1;</script><body>%s</body></html>' "$2" > "$FAKE_PAGES/$(printf '%s' "$1" | tr -c 'A-Za-z0-9' _)"; }
long() { printf '%s ' $(seq 1 80) "$1"; }

@test "every job folder has the four files" {
  for j in $JOBS; do
    for f in job.sh SKILL.md expectations.md README.md; do
      [ -s "$GTM_ROOT/jobs/$j/$f" ] || { echo "missing jobs/$j/$f"; return 1; }
    done
  done
}

@test "every job.sh sources cleanly in both modes and defines a session or NO_SESSION work" {
  export CHECK='[ -n "$SCHEDULE" ] || exit 1
    if [ "${NO_SESSION:-0}" = 1 ]; then declare -F WORK >/dev/null
    else [ -n "$PROMPT" ] && [ "${#ALLOWED_TOOLS[@]}" -gt 0 ]; fi'
  for mode in files quiver; do
    for j in $JOBS; do
      PRODUCT_REPOS="acme/api" run source_job "$j" 2026-12-08 "$mode"
      [ "$status" -eq 0 ] || { echo "$j ($mode): $output"; return 1; }
    done
  done
}

@test "schedules match the plan" {
  export CHECK='echo "$SCHEDULE"'
  run source_job journey-audit;   [ "$output" = "weekly 2 09:05" ]
  run source_job feedback-loop;   [ "$output" = "daily 09:20" ]
  run source_job change-pipeline; [ "$output" = "daily 09:15" ]
}

@test "new jobs are off by default" {
  for j in $JOBS; do
    ! grep -E '^ENABLED_JOBS=' "$GTM_ROOT/os.conf" | grep -qw "$j" || { echo "$j enabled"; return 1; }
  done
}

@test "every PROMPT loads job-conventions and its own skill, names the product, and ends with Decisions" {
  export CHECK='echo "$PROMPT"'
  for j in $JOBS; do
    PRODUCT_REPOS="acme/api" run source_job "$j"
    [[ "$output" == *"job-conventions skill"* ]] || { echo "$j: no job-conventions"; return 1; }
    [[ "$output" == *"the $j skill"* ]] || { echo "$j: no own skill"; return 1; }
    [[ "$output" == *"Product: acme-api."* ]] || { echo "$j: no product"; return 1; }
    [[ "$output" == *"Decisions block"* ]] || { echo "$j: no Decisions block"; return 1; }
  done
}

@test "skills and expectations name the seven stages in order and never a five-stage journey" {
  for f in skills/job-conventions/journey.md jobs/journey-audit/SKILL.md jobs/weekly-report/weekly-numbers.template.md; do
    order="$(grep -oE "$STAGES" "$GTM_ROOT/$f" | awk '!seen[$0]++' | tr '\n' '|' | sed 's/|$//')"
    [ "$order" = "$STAGES" ] || { echo "$f: $order"; return 1; }
  done
  grep -q '^## Developer journey' "$GTM_ROOT/profile/my-product/audience.md"
  run grep -rniE 'five[- ]stage|5[- ]stage' "$GTM_ROOT/jobs" "$GTM_ROOT/skills" "$GTM_ROOT/profile"
  [ "$status" -ne 0 ] || { echo "$output"; return 1; }
}

@test "jobs never draft actions they may not take" {
  for j in $JOBS; do
    tools="$(GTM_PRODUCT=acme-api GTM_STORE_MODE=files PRODUCT_REPOS=acme/api TOOLS_feedback_loop="" \
      bash -c 'cd "$GTM_ROOT"; . "jobs/$1/job.sh" >/dev/null 2>&1; printf "%s\n" "${ALLOWED_TOOLS[@]}"' _ "$j")"
    ! printf '%s\n' "$tools" | grep -qE 'gh (issue (create|comment|close|edit|reopen)|pr (create|merge|comment|close)|release create|api)' || { echo "$j can write to GitHub"; return 1; }
    ! printf '%s\n' "$tools" | grep -qE '^Bash\(git ' || { echo "$j can run git"; return 1; }
    ! printf '%s\n' "$tools" | grep -qxE 'WebFetch' || { echo "$j has unscoped WebFetch"; return 1; }
  done
}

@test "journey-audit picks full or delta mode" {
  export CHECK='echo "$JA_MODE"'
  run source_job journey-audit 2026-12-08
  [ "$output" = full ]                     # no scores yet
  mkdir -p "$GTM_STATE_ROOT/journey-audit/acme-api"
  printf '2026-12-01\tDiscovery\t4\t50\n' > "$GTM_STATE_ROOT/journey-audit/acme-api/scores.tsv"
  run source_job journey-audit 2026-12-08
  [ "$output" = delta ]
  run source_job journey-audit 2026-12-01
  [ "$output" = full ]                     # first run of the month
  JOURNEY_FULL=1 run source_job journey-audit 2026-12-08
  [ "$output" = full ]
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; fi'
  run source_job journey-audit not-a-date
  [[ "$output" == *"failure:"* ]]
}

@test "journey-audit scopes web fetch to the product's hosts" {
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  mkdir -p "$GTM_ROOT/profile/acme-api"
  printf '# Sources\n\n## Your own channels\n- https://docs.acme.dev/start\n- https://www.example.com/x\n\n## Communities to watch\n- https://forum.othersite.dev/c/backend\n' > "$GTM_ROOT/profile/acme-api/sources.md"
  JOURNEY_DOMAINS="acme.dev bad_host" run source_job journey-audit
  [[ "$output" == *"WebFetch(domain:acme.dev)"* ]]
  [[ "$output" == *"WebFetch(domain:docs.acme.dev)"* ]]
  # Communities are other people's sites: system/fetch, not web fetch.
  [[ "$output" != *"othersite.dev"* ]]
  [[ "$output" != *"example.com"* ]]
  [[ "$output" != *"bad_host"* ]]
  [[ "$output" == *"Write(state/journey-audit/acme-api/walk.tsv)"* ]]
  [[ "$output" == *"Bash(system/fetch *)"* ]]
}

@test "pages.sh records a walk, then reports changed, unchanged, and error pages" {
  fake_fetch
  d="$BATS_TEST_TMPDIR/ja"
  page https://acme.dev "$(long home)"
  page https://acme.dev/docs "$(long docs)"
  page https://acme.dev/tiny "short"
  printf '# comment\nDiscovery\t5\t40\thttps://acme.dev https://acme.dev/tiny\nFirst Value\t3\t-\thttps://acme.dev/docs\nNope\t3\t1\thttps://acme.dev\nAdoption\t9\t1\thttps://acme.dev\n' > "$BATS_TEST_TMPDIR/walk.tsv"
  run "$GTM_ROOT/jobs/journey-audit/pages.sh" record "$d" "$BATS_TEST_TMPDIR/walk.tsv" 2026-12-08
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 stage(s) recorded, 2 page(s) hashed, 1 not measurable"* ]]
  [[ "$output" == *"unknown stage 'Nope'"* ]]
  [[ "$output" == *"score '9'"* ]]
  run "$GTM_ROOT/jobs/journey-audit/pages.sh" last "$d"
  [ "$(printf '%s\n' "$output" | head -1)" = $'Discovery\t5\t40\t2026-12-08' ]
  [ "$(printf '%s\n' "$output" | sed -n 2p)" = $'First Value\t3\t-\t2026-12-08' ]
  page https://acme.dev/docs "$(long changed-docs)"
  run "$GTM_ROOT/jobs/journey-audit/pages.sh" check "$d"
  [[ "$output" == *$'unchanged\tDiscovery\thttps://acme.dev'* ]]
  [[ "$output" == *$'error\tDiscovery\thttps://acme.dev/tiny'* ]]
  [[ "$output" == *$'changed\tFirst Value\thttps://acme.dev/docs'* ]]
}

@test "journey-audit PRE lists checks and releases; POST records only a fresh walk file" {
  fake_fetch
  page https://acme.dev "$(long home)"
  fake_bin gh 'echo "v1.2.0 2026-12-05T10:00:00Z"'
  d="$GTM_STATE_ROOT/journey-audit/acme-api"
  mkdir -p "$d"
  printf '2026-12-01\tDiscovery\t4\t50\n' > "$d/scores.tsv"
  printf 'Discovery\thttps://acme.dev\tnone\t2026-12-01\n' > "$d/pages.tsv"
  export CHECK='PRE'
  PRODUCT_REPOS="acme/api" run source_job journey-audit 2026-12-08
  [ "$status" -eq 0 ]
  [[ "$output" == *"Mode: delta"* ]]
  [[ "$output" == *"BEGIN DATA: journey page checks"* ]]
  [[ "$output" == *$'changed\tDiscovery\thttps://acme.dev'* ]]
  [[ "$output" == *"acme/api: v1.2.0"* ]]
  # No walk written after PRE: POST changes nothing.
  export CHECK='POST'
  run source_job journey-audit 2026-12-08
  [[ "$output" == *"no walk file written this run"* ]]
  # A walk written after the run started is recorded and archived.
  printf 'Discovery\t5\t30\thttps://acme.dev\n' > "$d/walk.tsv"
  touch -t 203001010000 "$d/walk.tsv"
  run source_job journey-audit 2026-12-08
  [[ "$output" == *"1 stage(s) recorded"* ]]
  [ -f "$d/walk-2026-12-08.tsv" ]
  grep -q $'^2026-12-08\tDiscovery\t5\t30$' "$d/scores.tsv"
}

# A feedback record. Usage: record <name> <date> <type> <theme> <status> [work]
record() {
  mkdir -p "$GTM_ROOT/outputs/feedback/acme-api"
  printf -- '---\ntitle: "Feedback: %s"\ndate: %s\ntype: %s\ntheme: %s\nsource: knowledge/inbox/x.md\npublic: no\nstatus: %s\nwork: %s\nshipped: none\n---\nProblem: x\n' \
    "$1" "$2" "$3" "$4" "$5" "${6:-none}" > "$GTM_ROOT/outputs/feedback/acme-api/$2-$1.md"
}

@test "ledger.sh lists records and counts rising themes" {
  record a 2026-12-07 bug retries-ignore-header new
  record b 2026-12-05 bug retries-ignore-header new
  record c 2026-11-28 docs missing-node-example offered
  record d 2026-12-06 praise fast-setup kept
  L="$GTM_ROOT/jobs/feedback-loop/ledger.sh"
  run "$L" list "$GTM_ROOT/outputs/feedback/acme-api"
  [ "$(printf '%s\n' "$output" | wc -l | tr -d ' ')" = 4 ]
  [[ "$output" == *$'offered\tdocs\tmissing-node-example\t2026-11-28\tnone\tno\t'* ]]
  run "$L" trends "$GTM_ROOT/outputs/feedback/acme-api" 2026-12-08
  [ "$(printf '%s\n' "$output" | head -1)" = $'retries-ignore-header\t2\t2\t0\t2026-12-07\trising' ]
  [[ "$output" == *$'missing-node-example\t1\t0\t1\t2026-11-28\t-'* ]]
  [[ "$output" != *fast-setup* ]]
  run "$L" list "$BATS_TEST_TMPDIR/none"
  [ "$status" -eq 0 ] && [ -z "$output" ]
}

@test "ledger.sh check-work reads GitHub status, read only" {
  record a 2026-12-01 bug one routed https://github.com/acme/api/issues/5
  record b 2026-12-01 bug two routed https://github.com/acme/api/pull/7
  record c 2026-12-01 bug three routed https://linear.app/acme/issue/AC-1
  record d 2026-12-01 bug four new
  fake_bin gh 'case "$1 $2" in "issue view") echo "CLOSED COMPLETED" ;; "pr view") echo "OPEN" ;; *) exit 1 ;; esac'
  run "$GTM_ROOT/jobs/feedback-loop/ledger.sh" check-work "$GTM_ROOT/outputs/feedback/acme-api"
  [[ "$output" == *$'shipped\t'*'issues/5'* ]]
  [[ "$output" == *$'open\t'*'pull/7'* ]]
  [[ "$output" == *$'unknown\t'*'AC-1'* ]]
  [[ "$output" != *four* ]]
}

@test "feedback-loop PRE lists new inbox files, repo issues, records, and Monday trends" {
  mkdir -p "$GTM_ROOT/knowledge/inbox"
  printf 'Call notes: the SDK retries too fast.\n' > "$GTM_ROOT/knowledge/inbox/call.md"
  record a 2026-12-07 bug retries-ignore-header new
  fake_bin gh 'printf "12\tSDK retries ignore Retry-After\thttps://github.com/acme/feedback/issues/12\tbug\t2026-12-06T00:00:00Z\n"'
  export CHECK='PRE'
  FEEDBACK_REPOS="acme/feedback" run source_job feedback-loop 2026-12-07
  [ "$status" -eq 0 ]
  [[ "$output" == *"knowledge/inbox/call.md"* ]]
  [[ "$output" == *"BEGIN DATA: feedback repo issues"* ]]
  [[ "$output" == *"issues/12"* ]]
  [[ "$output" == *"BEGIN DATA: feedback records"* ]]
  [[ "$output" == *"Themes as of 2026-12-07"* ]]      # a Monday
  run source_job feedback-loop 2026-12-08
  [[ "$output" != *"Themes as of"* ]]
  run source_job feedback-loop 2026-12-08 quiver
  [[ "$output" == *"Quiver mode: read records with list_research_entries"* ]]
}

@test "feedback-loop adds Quiver research tools only in quiver mode, and connectors only when listed" {
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  run source_job feedback-loop 2026-12-08 files
  [[ "$output" != *update_research_entry* ]]
  [[ "$output" != *mcp__notes__get* ]]
  TOOLS_feedback_loop="mcp__notes__get" run source_job feedback-loop 2026-12-08 quiver
  [[ "$output" == *"mcp__quiver-acme-api__update_research_entry"* ]]
  [[ "$output" == *mcp__notes__get* ]]
  [[ "$output" != *apply_context_update* ]]
}

@test "detect.sh lists merged pull requests and releases, skipping drafts and old releases" {
  fake_bin gh 'case "$1" in
  pr) echo "[{\"number\":41,\"title\":\"Add retry_after\",\"url\":\"https://github.com/acme/api/pull/41\",\"mergedAt\":\"2026-12-06T09:00:00Z\",\"labels\":[{\"name\":\"api\"}],\"files\":[{\"path\":\"src/a.go\"},{\"path\":\"docs/b.md\"}]}]" ;;
  release) echo "[{\"tagName\":\"v2.0.0\",\"name\":\"v2.0.0\",\"publishedAt\":\"2026-12-07T00:00:00Z\",\"isDraft\":false,\"isPrerelease\":false},{\"tagName\":\"v2.1.0-rc\",\"name\":\"rc\",\"publishedAt\":\"2026-12-07T00:00:00Z\",\"isDraft\":true,\"isPrerelease\":true},{\"tagName\":\"v1.0.0\",\"name\":\"old\",\"publishedAt\":\"2026-10-01T00:00:00Z\",\"isDraft\":false,\"isPrerelease\":false}]" ;;
esac'
  run "$GTM_ROOT/jobs/change-pipeline/detect.sh" 2026-12-01 acme/api "bad repo"
  [ "$status" -eq 0 ]
  [[ "$output" == *$'pr\tacme/api\t41\t2026-12-06\thttps://github.com/acme/api/pull/41\tAdd retry_after\tapi\tsrc/a.go,docs/b.md'* ]]
  [[ "$output" == *$'release\tacme/api\tv2.0.0\t2026-12-07\thttps://github.com/acme/api/releases/tag/v2.0.0'* ]]
  [[ "$output" != *v2.1.0-rc* ]]
  [[ "$output" != *v1.0.0* ]]
  [[ "$output" == *$'error\tbad repo'* ]]
  run "$GTM_ROOT/jobs/change-pipeline/detect.sh" 2026-12-01
  [ "$status" -eq 2 ]
}

@test "change-pipeline does nothing without repos and wraps changes in a data block" {
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else PRE; fi'
  PRODUCT_REPOS="" run source_job change-pipeline
  [ "$output" = 'change-pipeline acme-api: no product repos set (add PRODUCT_REPOS="owner/repo ..." to os.conf).' ]
  fake_bin gh 'case "$1" in pr) echo "[{\"number\":3,\"title\":\"Fix\",\"url\":\"https://github.com/acme/api/pull/3\",\"mergedAt\":\"2026-12-07T00:00:00Z\",\"labels\":[],\"files\":[]}]" ;; release) echo "[]" ;; esac'
  PRODUCT_REPOS_acme_api="acme/api" run source_job change-pipeline 2026-12-08
  [ "$status" -eq 0 ]
  [[ "$output" == *"BEGIN DATA: merged changes"* ]]
  [[ "$output" == *"New changes (1)"* ]]
  [[ "$output" == *"pull/3"* ]]
}

@test "every expectations.md has Do, Expect, and Never lines, and every SKILL.md has front matter" {
  for j in $JOBS; do
    f="$GTM_ROOT/jobs/$j/expectations.md"
    grep -q '^Do: ' "$f" && grep -q '^Expect: ' "$f" && grep -q '^Never: ' "$f" || { echo "$j"; return 1; }
    s="$GTM_ROOT/jobs/$j/SKILL.md"
    [ "$(sed -n 1p "$s")" = "---" ] && grep -q "^name: $j\$" "$s" && grep -q '^description: ' "$s" || { echo "$j skill"; return 1; }
  done
}

@test "README lists each new job with its cadence" {
  grep -q '| `journey-audit` | Tuesdays 09:05 |' "$GTM_ROOT/README.md"
  grep -q '| `feedback-loop` | Daily 09:20 |' "$GTM_ROOT/README.md"
  grep -q '| `change-pipeline` | Daily 09:15 |' "$GTM_ROOT/README.md"
}

@test "leak scan and em dash check are clean on the new jobs and skills" {
  local paths=(skills/journey-metrics skills/tracking-plan skills/job-conventions/journey.md tests/journey-jobs.bats)
  for j in $JOBS; do paths+=("jobs/$j"); done
  cd "$GTM_ROOT"
  if [ -f "$REAL_DENYLIST" ]; then
    run system/checks/leak-scan --denylist "$REAL_DENYLIST" "${paths[@]}"
  else
    run system/checks/leak-scan "${paths[@]}"
  fi
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
  run grep -rn $'\xe2\x80\x94' "${paths[@]}"
  [ "$status" -eq 1 ]
}
