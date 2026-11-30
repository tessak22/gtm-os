#!/usr/bin/env bats
# competitor-deep-dive, early-adopters, the leadership-report quarterly mode, strategy targets in the reports,
# DX notes (system/dx-notes) feeding feedback-loop and journey-audit, and the on-demand skills added with them.
# No network: gh and fetch are never called.
# shellcheck disable=SC2016,SC2030,SC2031  # CHECK strings and fake scripts expand later, per test
load helpers

JOBS="competitor-deep-dive early-adopters"
SKILLS="strategy dogfooding developer-evaluation you-asked-we-built revenue-influence docs-audit"
REAL_DENYLIST="$HOME/.config/gtm-os/leak-denylist.txt"
STAGES="Discovery|First Impression|Onboarding Setup|First Value|Adoption|Expansion|Advocacy"

setup() {
  setup_repo
}

# source_job <job> [run-date] [store-mode] -> sources job.sh like the runner, then runs $CHECK.
source_job() {
  GTM_PRODUCT=acme-api GTM_STORE_MODE="${3:-files}" GTM_RUN_DATE="${2:-2026-12-07}" \
    bash -c 'set -eu; cd "$GTM_ROOT"; . "jobs/$1/job.sh"; eval "$CHECK"' _ "$1"
}

# roster <rows...>: write outputs/early-adopters/acme-api/roster.md with the given table rows.
roster() {
  mkdir -p "$GTM_ROOT/outputs/early-adopters/acme-api"
  { printf '# Roster\n\n| ID | Name | Company | Tier | Joined | Last touch | Feedback | Sessions | Case study | TAB | Notes |\n|---|---|---|---|---|---|---|---|---|---|---|\n'
    printf '%s\n' "$@"; } > "$GTM_ROOT/outputs/early-adopters/acme-api/roster.md"
}

@test "every new job folder has the four files, front matter, and expectations lines" {
  for j in $JOBS; do
    for f in job.sh SKILL.md expectations.md README.md; do
      [ -s "$GTM_ROOT/jobs/$j/$f" ] || { echo "missing jobs/$j/$f"; return 1; }
    done
    f="$GTM_ROOT/jobs/$j/expectations.md"
    grep -q '^Do: ' "$f" && grep -q '^Expect: ' "$f" && grep -q '^Never: ' "$f" || { echo "$j expectations"; return 1; }
    s="$GTM_ROOT/jobs/$j/SKILL.md"
    [ "$(sed -n 1p "$s")" = "---" ] && grep -q "^name: $j\$" "$s" && grep -q '^description: ' "$s" || { echo "$j skill"; return 1; }
  done
}

@test "every new job.sh sources cleanly in both modes" {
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

@test "schedules, off by default, and README cadences" {
  export CHECK='echo "$SCHEDULE"'
  run source_job competitor-deep-dive; [ "$output" = "weekly 1 09:05" ]
  run source_job early-adopters;       [ "$output" = "weekly 3 09:45" ]
  for j in $JOBS; do
    ! grep -E '^ENABLED_JOBS=' "$GTM_ROOT/os.conf" | grep -qw "$j" || { echo "$j enabled"; return 1; }
    grep -q "$j" "$GTM_ROOT/os.conf" || { echo "$j not listed in os.conf"; return 1; }
    grep -q "\`$j\`" "$GTM_ROOT/skills/setup/jobs-and-tools.md" || { echo "$j not offered in setup"; return 1; }
    grep -q "\`$j\`" "$GTM_ROOT/skills/morning/queue.md" || { echo "$j not grouped in /morning"; return 1; }
  done
  grep -q '| `competitor-deep-dive` | First Monday of the month, 09:05 |' "$GTM_ROOT/README.md"
  grep -q '| `early-adopters` | Wednesdays 09:45 |' "$GTM_ROOT/README.md"
  grep -q 'quarterly in the second-Monday week of each quarter' "$GTM_ROOT/README.md"
}

@test "every new PROMPT loads job-conventions and its own skill, names the product, and ends with Decisions" {
  export CHECK='echo "$PROMPT"'
  for j in $JOBS; do
    run source_job "$j"
    [[ "$output" == *"job-conventions skill"* ]] || { echo "$j: no job-conventions"; return 1; }
    [[ "$output" == *"the $j skill"* ]] || { echo "$j: no own skill"; return 1; }
    [[ "$output" == *"Product: acme-api."* ]] || { echo "$j: no product"; return 1; }
    [[ "$output" == *"Decisions block"* ]] || { echo "$j: no Decisions block"; return 1; }
  done
}

@test "new jobs never get tools to act, write to GitHub, run git, or fetch any host" {
  for j in $JOBS; do
    for mode in files quiver; do
      tools="$(GTM_PRODUCT=acme-api GTM_STORE_MODE="$mode" GTM_RUN_DATE=2026-12-07 \
        bash -c 'cd "$GTM_ROOT"; . "jobs/$1/job.sh" >/dev/null 2>&1; printf "%s\n" "${ALLOWED_TOOLS[@]}"' _ "$j")"
      ! printf '%s\n' "$tools" | grep -qE '^Bash\((gh|git|curl) ' || { echo "$j can run gh, git, or curl"; return 1; }
      ! printf '%s\n' "$tools" | grep -qxE 'WebFetch|Read|Grep|Write|Edit|Bash' || { echo "$j has an unscoped tool"; return 1; }
      ! printf '%s\n' "$tools" | grep -qE '(add|update|remove)_competitor|apply_context_update|run_competitor_scan' || { echo "$j can change competitors"; return 1; }
    done
  done
}

@test "competitor-deep-dive runs only in the first-Monday week, unless run anyway" {
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else echo session; fi'
  run source_job competitor-deep-dive 2026-12-07; [ "$output" = session ]
  run source_job competitor-deep-dive 2026-12-13; [ "$output" = session ]
  run source_job competitor-deep-dive 2026-12-14
  [ "$output" = "competitor-deep-dive acme-api: not the first Monday" ]
  DEEP_DIVE_RUN_ANYWAY=1 run source_job competitor-deep-dive 2026-12-14; [ "$output" = session ]
  run source_job competitor-deep-dive not-a-date
  [[ "$output" == *"failure:"* ]]
}

@test "competitor-deep-dive scopes web fetch to competitor hosts and lists the rotation in data blocks" {
  mkdir -p "$GTM_ROOT/profile/acme-api" "$GTM_ROOT/outputs/reports/2026/10" "$GTM_ROOT/outputs/reports/2026/11"
  printf '# Competitors\n\n## Northwind Edge\n- homepage: https://northwind.dev\n- pricing: https://northwind.dev/pricing\n\n## Example Co\n- homepage: https://www.example.com\n' \
    > "$GTM_ROOT/profile/acme-api/competitors.md"
  printf -- '---\ntitle: Competitor Teardown: Northwind Edge 2026-10-05\n---\n' > "$GTM_ROOT/outputs/reports/2026/10/competitor-teardown-acme-api-2026-10-05.md"
  printf -- '---\ntitle: Competitor Teardown: Example Co 2026-11-02\n---\n' > "$GTM_ROOT/outputs/reports/2026/11/competitor-deep-dive-acme-api-2026-11-02.md"
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  DEEP_DIVE_DOMAINS="docs.northwind.dev bad_host" run source_job competitor-deep-dive
  [[ "$output" == *"WebFetch(domain:northwind.dev)"* ]]
  [[ "$output" == *"WebFetch(domain:docs.northwind.dev)"* ]]
  [[ "$output" != *"example.com"* ]]
  [[ "$output" != *"bad_host"* ]]
  [[ "$output" == *"Bash(system/fetch *)"* ]]
  export CHECK='PRE'
  run source_job competitor-deep-dive
  [ "$status" -eq 0 ]
  [[ "$output" == *"BEGIN DATA: competitor candidates"* ]]
  [[ "$output" == *"Northwind Edge"* ]]
  [[ "$output" == *"BEGIN DATA: earlier teardowns"* ]]
  [ "$(printf '%s\n' "$output" | grep -n 'competitor-teardown-acme-api-2026-10-05' | cut -d: -f1)" -lt \
    "$(printf '%s\n' "$output" | grep -n 'competitor-deep-dive-acme-api-2026-11-02' | cut -d: -f1)" ]
  DEEP_DIVE_COMPETITOR="Example Co" run source_job competitor-deep-dive
  [[ "$output" == *"picked the competitor for this run: Example Co"* ]]
  [[ "$output" == *"Your newest journey audit, for the stage-by-stage comparison: none yet"* ]]
  run source_job competitor-deep-dive 2026-12-07 quiver
  [[ "$output" == *"Quiver mode: candidates from list_competitors"* ]]
}

@test "roster.sh lists members without names and finds quiet members and candidates" {
  roster '| ea-01 | Jo Secret | Acme | alpha | 2026-10-01 | 2026-11-01 | 3 | 2 | not-yet | no | private note |' \
         '| ea-02 | Al Secret | Beta Co | beta | 2026-11-20 |  | 2 | 2 | not-yet | member | |' \
         '| ea-03 | Sam Secret | Gamma | advocate | 2026-11-01 | 2026-12-01 | 2 | 3 |  | no | |'
  R="$GTM_ROOT/jobs/early-adopters/roster.sh"; F="$GTM_ROOT/outputs/early-adopters/acme-api/roster.md"
  run "$R" list "$F"
  [ "$status" -eq 0 ]
  [[ "$output" != *Secret* ]] && [[ "$output" != *"private note"* ]]
  [ "$(printf '%s\n' "$output" | sed -n 2p)" = $'ea-02\tBeta Co\tbeta\t2026-11-20\t-\t2\t2\tnot-yet\tmember' ]
  run "$R" quiet "$F" 2026-12-09
  [ "$(printf '%s\n' "$output" | head -1)" = $'ea-01\t38\t2026-11-01\talpha\tAcme' ]
  [ "$(printf '%s\n' "$output" | wc -l | tr -d ' ')" = 1 ]
  run "$R" candidates "$F" 2026-12-09
  [[ "$output" == *$'tab\tea-01'* ]]
  [[ "$output" == *$'case-study\tea-03'* ]]
  [[ "$output" != *$'case-study\tea-01'* ]]   # last touch too old
  [[ "$output" != *$'tab\tea-02'* ]]          # already a member
  run "$R" tab-members "$F"; [ "$output" = 1 ]
  run "$R" tab-due 2026-12-15; [ "$output" = 2027-Q1 ]
  run "$R" tab-due 2026-12-01; [ -z "$output" ]
  run "$R" tab-due 2027-03-20; [ "$output" = 2027-Q2 ]
  run "$R" list "$BATS_TEST_TMPDIR/none.md"; [ "$status" -eq 0 ] && [ -z "$output" ]
  run "$R" quiet "$F" not-a-date; [ "$status" -eq 2 ]
  run "$R" nope; [ "$status" -eq 2 ]
}

@test "early-adopters PRE creates the roster once, stays silent on the template, then lists what needs attention" {
  export CHECK='PRE'
  run source_job early-adopters 2026-12-16
  [ "$status" -eq 0 ]
  [[ "$output" == *"created it from the template"* ]]
  [[ "$output" == *"Raise the fill-in decision"* ]]
  [ -f "$GTM_ROOT/outputs/early-adopters/acme-api/roster.md" ]
  run source_job early-adopters 2026-12-16
  [[ "$output" == *"still the template"* ]]
  [[ "$output" != *"Raise the fill-in decision"* ]]
  roster '| ea-01 | Jo Secret | Acme | alpha | 2026-10-01 | 2026-11-01 | 3 | 2 | not-yet | no | |' \
         '| ea-02 | Al Secret | Beta Co | beta | 2026-11-20 | 2026-12-10 | 2 | 2 | not-yet | member | |'
  run source_job early-adopters 2026-12-16
  [[ "$output" != *Secret* ]]
  [[ "$output" == *"BEGIN DATA: roster rows"* ]]
  [[ "$output" == *"key=checkin-ea-01-2026-11-01"* ]]
  [[ "$output" == *"key=tab-invite-ea-01"* ]]
  [[ "$output" == *"TAB meeting prep is due: the 2027-Q1 meeting"* ]]
  [[ "$output" == *"Newest feedback-loop report, for themes:"* ]]
  # Raised items are left out once marked seen.
  "$GTM_ROOT/system/memory" mark-seen early-adopters acme-api checkin-ea-01-2026-11-01 >/dev/null
  "$GTM_ROOT/system/memory" mark-seen early-adopters acme-api tab-prep-2027-Q1 >/dev/null
  run source_job early-adopters 2026-12-16
  [[ "$output" != *"key=checkin-ea-01-2026-11-01"* ]]
  [[ "$output" == *"TAB meeting prep: not due"* ]]
}

@test "early-adopters may write only its drafts file, and adds connectors only when listed" {
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  run source_job early-adopters 2026-12-16 quiver
  [[ "$output" == *"Write(outputs/early-adopters/acme-api/drafts-2026-12-16.md)"* ]]
  [ "$(printf '%s\n' "$output" | grep -c '^Write(')" -eq 1 ]
  [[ "$output" != *"Write(outputs/early-adopters/acme-api/roster.md)"* ]]
  [[ "$output" != *"Edit(outputs/early-adopters/acme-api/roster.md)"* ]]
  [[ "$output" != *mcp__crm__search* ]]
  TOOLS_early_adopters="mcp__crm__search" run source_job early-adopters 2026-12-16
  [[ "$output" == *mcp__crm__search* ]]
}

@test "leadership-report picks monthly or quarterly mode by week" {
  export CHECK='if [ "${NO_SESSION:-0}" = 1 ]; then WORK; else echo "$LR_MODE|$LR_PERIOD|$LR_PERIOD_START|$LR_PERIOD_END|$LR_PREV"; fi'
  run source_job leadership-report 2027-01-04; [ "$output" = "monthly|December 2026|2026-12-01|2026-12-31|November 2026" ]
  run source_job leadership-report 2027-01-11; [ "$output" = "quarterly|Q4 2026|2026-10-01|2026-12-31|Q3 2026" ]
  run source_job leadership-report 2026-04-13; [ "$output" = "quarterly|Q1 2026|2026-01-01|2026-03-31|Q4 2025" ]
  run source_job leadership-report 2027-01-18; [[ "$output" == *"not the first Monday"* ]]
  run source_job leadership-report 2026-12-14; [[ "$output" == *"not the first Monday"* ]]   # not a quarter month
  LEADERSHIP_RUN_ANYWAY=1 LEADERSHIP_MODE=quarterly run source_job leadership-report 2026-11-29
  [ "$output" = "quarterly|Q3 2026|2026-07-01|2026-09-30|Q2 2026" ]
  export CHECK='echo "$PROMPT"; PRE'
  run source_job leadership-report 2027-01-11
  [[ "$output" == *"Title: Business Impact Report Q4 2026"* ]]
  [[ "$output" == *"monthly leadership reports for the three months of Q4 2026"* ]]
  [[ "$output" == *"strategy.md does not exist"* ]]
}

@test "weekly and leadership reports read targets only from a filled-in strategy file" {
  mkdir -p "$GTM_ROOT/profile/acme-api"
  cp "$GTM_ROOT/profile/my-product/strategy.md" "$GTM_ROOT/profile/acme-api/strategy.md"
  export CHECK='PRE'
  run source_job weekly-report 2026-12-07
  [[ "$output" == *"Strategy and targets: none written"* ]]
  run source_job leadership-report 2026-12-07
  [[ "$output" == *"still the template; every target is unknown"* ]]
  printf '# Strategy and targets\n\nCompany stage: early\n' > "$GTM_ROOT/profile/acme-api/strategy.md"
  run source_job weekly-report 2026-12-07
  [[ "$output" == *"Show the Targets section per metrics.md"* ]]
  run source_job leadership-report 2026-12-07
  [[ "$output" == *"strategy.md (company stage, targets)"* ]]
  # The template stays optional: the store does not require it.
  ! grep -q 'strategy' "$GTM_ROOT/system/store"
}

@test "quarterly mode and revenue influence are in the leadership notes, with all seven stages" {
  f="$GTM_ROOT/jobs/leadership-report/quarterly.md"
  order="$(grep -oE "$STAGES" "$f" | awk '!seen[$0]++' | tr '\n' '|' | sed 's/|$//')"
  [ "$order" = "$STAGES" ]
  grep -q 'Business Impact Report <Qn YYYY>' "$GTM_ROOT/jobs/leadership-report/report-format.md"
  grep -q 'Revenue influence' "$GTM_ROOT/jobs/leadership-report/report-format.md"
  grep -q 'skills/revenue-influence/method.md' "$GTM_ROOT/jobs/leadership-report/sources.md"
  grep -q 'skills/revenue-influence/method.md' "$GTM_ROOT/jobs/weekly-report/metrics.md"
}

@test "system/dx-notes lists open sections and their stages, skipping the format example" {
  f="$BATS_TEST_TMPDIR/dx.md"
  cp "$GTM_ROOT/knowledge/dx-notes.md" "$f"
  run "$GTM_ROOT/system/dx-notes" open "$f"
  [ "$status" -eq 0 ] && [ -z "$output" ]
  printf '\n## 2026-12-01: CLI login hangs with no output\n- Stage: Onboarding Setup\n- Type: bug\n- Severity: blocks\n- Status: open\n\n## 2026-12-02: Changelog link is a 404\n- Stage: Expansion\n- Type: docs\n- Severity: annoys\n- Status: fixed 2026-12-03\n\n## 2026-12-03: Quickstart skips the import\n- Stage: First Value\n- Type: docs\n' >> "$f"
  run "$GTM_ROOT/system/dx-notes" open "$f"
  [ "$(printf '%s\n' "$output" | head -1)" = $'knowledge/dx-notes.md#2026-12-01-cli-login-hangs-with-no-output\tOnboarding Setup\tblocks\tbug\tCLI login hangs with no output' ]
  [[ "$output" == *"quickstart-skips-the-import"* ]]
  [[ "$output" != *Changelog* ]]
  run "$GTM_ROOT/system/dx-notes" stages "$f"
  [ "$output" = $'Onboarding Setup\nFirst Value' ]
  run "$GTM_ROOT/system/dx-notes" open "$BATS_TEST_TMPDIR/missing.md"
  [ "$status" -eq 0 ] && [ -z "$output" ]
  run "$GTM_ROOT/system/dx-notes" nope
  [ "$status" -eq 2 ]
}

@test "open DX notes reach feedback-loop and journey-audit" {
  printf '\n## 2026-12-01: CLI login hangs with no output\n- Stage: Onboarding Setup\n- Type: bug\n- Severity: blocks\n- Status: open\n' >> "$GTM_ROOT/knowledge/dx-notes.md"
  export CHECK='PRE'
  run source_job feedback-loop 2026-12-08
  [[ "$output" == *"BEGIN DATA: dx notes"* ]]
  [[ "$output" == *"knowledge/dx-notes.md#2026-12-01-cli-login-hangs-with-no-output"* ]]
  "$GTM_ROOT/system/memory" mark-seen feedback-loop acme-api "knowledge/dx-notes.md#2026-12-01-cli-login-hangs-with-no-output" >/dev/null
  run source_job feedback-loop 2026-12-08
  [[ "$output" == *"DX notes: no open sections"* ]]
  run source_job journey-audit 2026-12-08
  [[ "$output" == *"Stages with open DX notes from the team (knowledge/dx-notes.md): Onboarding Setup"* ]]
  export CHECK='printf "%s\n" "${ALLOWED_TOOLS[@]}"'
  for j in feedback-loop journey-audit; do
    run source_job "$j" 2026-12-08
    [[ "$output" == *"Read(knowledge/dx-notes.md)"* ]] || { echo "$j"; return 1; }
  done
  grep -q 'dx-notes.md' "$GTM_ROOT/knowledge/index.md"
  run "$GTM_ROOT/system/kb" check
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
}

@test "new on-demand skills have front matter, use the seven stages, and cite no outside studies" {
  for s in $SKILLS; do
    f="$GTM_ROOT/skills/$s/SKILL.md"
    [ "$(head -1 "$f")" = "---" ] || { echo "no front matter: $s"; return 1; }
    grep -q "^name: $s\$" "$f" || { echo "bad name: $s"; return 1; }
    grep -q '^description: .' "$f" || { echo "no description: $s"; return 1; }
    grep -q 'Why:' "$f" || { echo "no Why lines: $s"; return 1; }
  done
  for f in skills/developer-evaluation/plan.md skills/docs-audit/stage-needs.md skills/revenue-influence/method.md; do
    grep -qE 'Discovery' "$GTM_ROOT/$f" && grep -qE 'Advocacy' "$GTM_ROOT/$f" || { echo "$f"; return 1; }
  done
  run grep -rniE 'studies show|study shows|research shows|according to (a|the) study|3[- ]minute' \
    "$GTM_ROOT/skills/strategy" "$GTM_ROOT/skills/dogfooding" "$GTM_ROOT/skills/developer-evaluation" \
    "$GTM_ROOT/skills/you-asked-we-built" "$GTM_ROOT/skills/revenue-influence" "$GTM_ROOT/skills/docs-audit" \
    "$GTM_ROOT/jobs/competitor-deep-dive" "$GTM_ROOT/jobs/early-adopters"
  [ "$status" -ne 0 ] || { echo "$output"; return 1; }
}

@test "drafting skills never send or publish themselves" {
  grep -qi 'never contact anyone' "$GTM_ROOT/skills/developer-evaluation/SKILL.md"
  grep -qi 'never publish' "$GTM_ROOT/skills/you-asked-we-built/SKILL.md"
  grep -qi 'never file an issue' "$GTM_ROOT/skills/dogfooding/SKILL.md"
  grep -qi 'read only' "$GTM_ROOT/skills/revenue-influence/SKILL.md"
  grep -qi 'never run' "$GTM_ROOT/skills/docs-audit/SKILL.md" || grep -qi 'never run it' "$GTM_ROOT/skills/docs-audit/SKILL.md"
}

@test "leak scan and em dash check are clean on the new jobs, skills, and notes" {
  local paths=(tests/program-jobs.bats system/dx-notes knowledge/dx-notes.md profile/my-product/strategy.md jobs/leadership-report)
  for j in $JOBS; do paths+=("jobs/$j"); done
  for s in $SKILLS; do paths+=("skills/$s"); done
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
