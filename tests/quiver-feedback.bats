#!/usr/bin/env bats
# system/quiver-feedback, its hook, and the store's unexpected-error drafts. gh is always fake.
# Bats runs each test in a subshell, so per-test exports are meant to stay local. REPO_SRC comes
# from helpers.bash. Single-quoted $ text below is literal on purpose.
# shellcheck disable=SC2030,SC2031,SC2153,SC2016
load helpers

# Key-shaped and path-shaped values are built at runtime so the leak scan never sees them here.
SK="sk-""abcdefghijklmnopqrstuv"
HOMEPATH="/Us""ers/someone/projects/gtm"
REPO_URL="https://github.com/built-for-devs/quiver"

setup() {
  setup_repo
  unset GTM_HOOK_CHILD LEAK_DENYLIST QUIVER_REPO GTM_GH
  export GTM_HOOK_SYNC=1
  QF="$GTM_ROOT/system/quiver-feedback"
  NOTES="$GTM_ROOT/knowledge/quiver-feedback.md"
  GHLOG="$BATS_TEST_TMPDIR/gh.log"
  export GHLOG GHDIR="$BATS_TEST_TMPDIR/ghbodies"
  mkdir -p "$GHDIR"
  # Fake gh: logs argv, saves --body-file contents, answers like gh.
  fake_bin gh '
printf "%s\n" "$*" >> "$GHLOG"
body=""; prev=""
for a in "$@"; do [ "$prev" = "--body-file" ] && body="$a"; prev="$a"; done
case "$1 $2" in
  "auth status") exit "${FAKE_GH_AUTH:-0}" ;;
  "label list") printf "%s\n" bug enhancement mcp context artifacts dx auth ;;
  "issue list") if [ -n "${FAKE_GH_LIST:-}" ]; then cat "$FAKE_GH_LIST"; else echo "[]"; fi ;;
  "issue create") cp "$body" "$GHDIR/create.md"; echo "https://github.com/built-for-devs/quiver/issues/101" ;;
  "issue comment") cp "$body" "$GHDIR/comment.md" ;;
  *) exit 1 ;;
esac'
}

# add_section <title> <type> <area> [what] [extra lines]
add_section() {
  {
    printf '\n## 2026-11-20: %s\n' "$1"
    printf -- '- Type: %s\n- Area: %s\n' "$2" "$3"
    printf -- '- What happened: %s\n' "${4:-Called get_context and got an empty object.}"
    printf -- '- Expected: The saved context.\n- Impact: The job stopped.\n- Workaround: Retried once.\n'
    if [ -n "${5:-}" ]; then printf '%s\n' "$5"; fi
  } >> "$NOTES"
}

absent() { ! grep -q "$@"; } # absent [-F] <pattern> <file>: the file does not match

inbox_count() { # quiver-feedback files in the decision inbox
  local f n=0
  for f in "$GTM_STATE_ROOT"/decisions/inbox/*quiver-feedback-all.md; do [ -e "$f" ] && n=$((n + 1)); done
  echo "$n"
}

gh_calls() { if [ -f "$GHLOG" ]; then grep -c "^issue $1" "$GHLOG"; else echo 0; fi; }

hook_payload() { # hook_payload <path>
  jq -cn --arg p "$1" '{session_id:"s1", tool_name:"Edit", tool_input:{file_path:$p, old_string:"a", new_string:"b"}}'
}

use_quiver() {
  cat > "$GTM_ROOT/system/secret" <<'EOF'
#!/usr/bin/env bash
case "$2" in quiver-*) printf 'tok-%s' "$2" ;; *) exit 1 ;; esac
EOF
  chmod +x "$GTM_ROOT/system/secret"
  set_conf PRODUCTS "acme"
  set_conf QUIVER_acme "hosted"
  set_conf QUIVER_URL_acme "https://acmeprivate.quivergtm.dev/"
  export GTM_QUIVER_CURL="$REPO_SRC/tests/fixtures/quiver-mock.sh"
  export QUIVER_MOCK_LOG="$BATS_TEST_TMPDIR/quiver.log" QUIVER_MOCK_DIR="$BATS_TEST_TMPDIR/quiver"
  mkdir -p "$QUIVER_MOCK_DIR"
}

# --- notes file and settings ---------------------------------------------------------------

@test "notes file ships with front matter, an index line, and no sections" {
  for k in source date trust review_by; do grep -q "^$k: " "$REPO_SRC/knowledge/quiver-feedback.md"; done
  grep -qF -- '- `quiver-feedback.md`:' "$REPO_SRC/knowledge/index.md"
  run "$QF" pending
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  run "$GTM_ROOT/system/kb" check
  [ "$status" -eq 0 ]
}

@test "config defaults to ask and rejects a bad QUIVER_FEEDBACK" {
  grep -qx 'QUIVER_FEEDBACK="ask"' "$REPO_SRC/os.conf"
  . "$GTM_ROOT/system/lib/config.sh"
  set_conf QUIVER_FEEDBACK "sometimes"
  run gtm_load_conf
  [ "$status" -eq 2 ]
  [[ "$output" == *"QUIVER_FEEDBACK must be ask, auto, or off"* ]]
}

@test "settings.json adds the quiver-feedback hook and keeps capture-change first" {
  s="$GTM_ROOT/.claude/settings.json"
  [ "$(jq -r '.hooks.PostToolUse[0].hooks[0].command' "$s")" = '"$CLAUDE_PROJECT_DIR"/system/hooks/capture-change' ]
  jq -e '.hooks.PostToolUse[] | select(.hooks[0].command | endswith("/system/hooks/quiver-feedback"))
         | (.matcher == "Write|Edit|MultiEdit") and .hooks[0].async == true' "$s" >/dev/null
  [ -x "$GTM_ROOT/system/hooks/quiver-feedback" ]
}

# --- parsing and validation ----------------------------------------------------------------

@test "parses sections, continuation lines, and skips the fenced example and filed sections" {
  add_section "Context comes back empty" bug context "Called get_context." "  It returned {} twice."
  add_section "Already filed thing" bug mcp "x" "- Issue: $REPO_URL/issues/3"
  add_section "Wish campaigns had owners" feature campaigns
  run "$QF" pending
  [ "$status" -eq 0 ]
  [ "$(printf '%s\n' "$output" | wc -l | tr -d ' ')" = 2 ]
  [[ "${lines[0]}" == "- D1 | all | quiver-feedback | File this Quiver issue: Context comes back empty? | recommend: yes | evidence: knowledge/quiver-feedback.md | artifact: knowledge/quiver-feedback.md" ]]
  [[ "${lines[1]}" == *"File this Quiver issue: Wish campaigns had owners?"* ]]
  [[ "$output" != *"short title"* ]]
  run "$QF" file --dry-run --only "Context comes back empty"
  [ "$status" -eq 0 ]
  [[ "$output" == *"It returned {} twice."* ]]
}

@test "invalid sections are reported and never filed" {
  printf '\n## 2026-11-21: Missing bits here\n- Type: problem\n- Area: billing\n- What happened: x\n' >> "$NOTES"
  run "$QF" file
  [ "$status" -eq 1 ]
  [[ "$output" == *"Type must be bug or feature"* ]]
  [[ "$output" == *"Area must be one of"* ]]
  [[ "$output" == *'missing "- Expected:"'* ]]
  [[ "$output" == *'missing "- Workaround:"'* ]]
  [ "$(gh_calls create)" = 0 ]
  absent '^- Issue:' "$NOTES"
}

# --- redaction and the leak scan -----------------------------------------------------------

@test "redaction removes keys, tokens, home paths, emails, and the workspace host" {
  set_conf QUIVER_URL "https://secretco.quivergtm.dev"
  add_section "Save fails for big reports" bug artifacts \
    "Ran save_artifact from $HOMEPATH/outputs with key $SK, header Authorization: Bearer abc123token, contact person@example.com, url https://secretco.quivergtm.dev/api/mcp and https://www.quivergtm.dev/docs"
  run "$QF" file
  [ "$status" -eq 0 ]
  b="$(cat "$GHDIR/create.md")"
  [[ "$b" != *"$SK"* ]]
  [[ "$b" != *"abc123token"* ]]
  [[ "$b" != *"someone"* ]]
  [[ "$b" != *"person@example.com"* ]]
  [[ "$b" != *"secretco"* ]]
  [[ "$b" == *"[redacted]"* ]]
  [[ "$b" == *"~/projects/gtm/outputs"* ]]
  [[ "$b" == *"[email]"* ]]
  [[ "$b" == *"https://[workspace]/api/mcp"* ]]
  [[ "$b" == *"https://www.quivergtm.dev/docs"* ]]
  [[ "$b" == *"Filed from GTM OS"* ]]
  run "$GTM_ROOT/system/checks/leak-scan" "$GHDIR/create.md"
  [ "$status" -eq 0 ]
}

@test "a leak-scan hit blocks the section instead of filing it" {
  export LEAK_DENYLIST="Zorblatt"
  add_section "Zorblatt workspace loses tasks" bug sessions
  run "$QF" file
  [ "$status" -eq 1 ]
  [[ "$output" == *"Blocked"* ]]
  [ "$(gh_calls create)" = 0 ]
  [ "$(gh_calls comment)" = 0 ]
  grep -qx -- '- Issue: blocked (leak scan matched a private term from your denylist)' "$NOTES"
  # Blocked counts as done: a second run leaves it alone.
  run "$QF" file
  [ "$output" = "Nothing to file." ]
}

# --- filing --------------------------------------------------------------------------------

@test "a likely duplicate gets a comment and its URL written back" {
  printf '[{"number":7,"title":"save_artifact fails with internal error","url":"%s/issues/7"},{"number":9,"title":"Dark mode","url":"%s/issues/9"}]' "$REPO_URL" "$REPO_URL" > "$BATS_TEST_TMPDIR/list.json"
  export FAKE_GH_LIST="$BATS_TEST_TMPDIR/list.json"
  add_section "save_artifact fails: internal error" bug artifacts
  run "$QF" file
  [ "$status" -eq 0 ]
  [[ "$output" == *"Commented on $REPO_URL/issues/7"* ]]
  [ "$(gh_calls create)" = 0 ]
  grep -q "^issue comment $REPO_URL/issues/7 -R built-for-devs/quiver" "$GHLOG"
  grep -q "^issue list -R built-for-devs/quiver --search save_artifact fails internal error --state all" "$GHLOG"
  grep -q 'Seen again from GTM OS' "$GHDIR/comment.md"
  grep -qx -- "- Issue: $REPO_URL/issues/7" "$NOTES"
}

@test "a new issue gets the right labels and its URL written back under the section" {
  add_section "Wish campaigns had owners" feature context
  add_section "Context comes back empty" bug none
  run "$QF" file
  [ "$status" -eq 0 ]
  grep -q '^issue create -R built-for-devs/quiver --title Wish campaigns had owners --body-file .* --label enhancement --label context$' "$GHLOG"
  grep -q '^issue create -R built-for-devs/quiver --title Context comes back empty --body-file .* --label bug$' "$GHLOG"
  [ "$(grep -c -- "^- Issue: $REPO_URL/issues/101$" "$NOTES")" = 2 ]
  # The Issue line lands right after the section's last field.
  run grep -A1 -- '- Workaround: Retried once.' "$NOTES"
  [[ "${lines[1]}" == "- Issue: $REPO_URL/issues/101" ]]
}

@test "QUIVER_REPO overrides the repo and an unknown area label is dropped" {
  set_conf QUIVER_REPO "someone-else/fork"
  add_section "Onboarding stalls" bug onboarding
  run "$QF" file
  [ "$status" -eq 0 ]
  grep -q '^issue create -R someone-else/fork --title Onboarding stalls --body-file .* --label bug$' "$GHLOG"
}

@test "filed sections are skipped" {
  add_section "Already filed thing" bug mcp "x" "- Issue: $REPO_URL/issues/3"
  run "$QF" file
  [ "$status" -eq 0 ]
  [ "$output" = "Nothing to file." ]
  [ "$(gh_calls create)" = 0 ]
  [ "$(gh_calls list)" = 0 ]
}

@test "--only files one section and --dry-run writes nothing" {
  add_section "First problem here" bug mcp
  add_section "Second problem here" bug mcp
  cp "$NOTES" "$BATS_TEST_TMPDIR/before.md"
  run "$QF" file --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"Would create an issue on built-for-devs/quiver with labels: bug mcp"* ]]
  [ "$(gh_calls create)" = 0 ]
  cmp -s "$NOTES" "$BATS_TEST_TMPDIR/before.md"
  run "$QF" file --only "Second problem here"
  [ "$status" -eq 0 ]
  [ "$(gh_calls create)" = 1 ]
  run "$QF" pending
  [[ "$output" == *"First problem here"* ]]
  [[ "$output" != *"Second problem here"* ]]
}

@test "skip marks one section as done" {
  add_section "Not worth filing" feature none
  run "$QF" skip "Not worth filing"
  [ "$status" -eq 0 ]
  grep -q -- '^- Issue: skipped (' "$NOTES"
  run "$QF" pending
  [ -z "$output" ]
}

# --- gh missing or logged out --------------------------------------------------------------

@test "gh missing leaves sections unfiled with one plain-English fix" {
  export GTM_GH="no-such-gh-binary"
  add_section "Context comes back empty" bug context
  run "$QF" file
  [ "$status" -eq 3 ]
  [ "${#lines[@]}" -eq 1 ]
  [[ "$output" == *"not installed"*"https://cli.github.com"* ]]
  absent '^- Issue:' "$NOTES"
  run "$QF" file --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"duplicate search skipped"* ]]
}

@test "gh logged out leaves sections unfiled" {
  export FAKE_GH_AUTH=1
  add_section "Context comes back empty" bug context
  run "$QF" file
  [ "$status" -eq 3 ]
  [ "$output" = "The GitHub CLI is not logged in. Run gh auth login in the Terminal app, then run system/quiver-feedback file." ]
  [ "$(gh_calls create)" = 0 ]
  absent '^- Issue:' "$NOTES"
}

# --- the three settings --------------------------------------------------------------------

@test "auto: the hook files new sections when the notes file is edited" {
  set_conf QUIVER_FEEDBACK auto
  add_section "Context comes back empty" bug context
  hook_payload "$GTM_ROOT/knowledge/index.md" | "$GTM_ROOT/system/hooks/quiver-feedback"
  [ "$(gh_calls create)" = 0 ]
  run bash -c "$(declare -f hook_payload); hook_payload '$NOTES' | '$GTM_ROOT/system/hooks/quiver-feedback'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  [ "$(gh_calls create)" = 1 ]
  grep -qx -- "- Issue: $REPO_URL/issues/101" "$NOTES"
}

@test "ask: the hook does nothing, pending raises decisions, --queue writes each once" {
  add_section "Context comes back empty" bug context
  hook_payload "$NOTES" | "$GTM_ROOT/system/hooks/quiver-feedback"
  [ ! -f "$GHLOG" ]
  run "$QF" pending --queue
  [ "$status" -eq 0 ]
  [[ "$output" == *"- D1 | all | quiver-feedback | File this Quiver issue: Context comes back empty?"* ]]
  [ "$(inbox_count)" = 1 ]
  run "$QF" pending --queue
  [ -z "$output" ]
  [ "$(inbox_count)" = 1 ]
  run "$GTM_ROOT/system/decisions" assemble
  [[ "$output" == *"open | quiver-feedback | File this Quiver issue: Context comes back empty?"* ]]
}

@test "--queue writes the exact scrubbed issue text and points the decision's evidence at it" {
  set_conf QUIVER_URL "https://secretco.quivergtm.dev"
  add_section "Context comes back empty" bug context "Called get_context from $HOMEPATH with key $SK at https://secretco.quivergtm.dev/api/mcp"
  run "$QF" pending --queue
  [ "$status" -eq 0 ]
  ev="$(printf '%s\n' "$output" | sed -n 's/.*| evidence: \([^ ]*\) |.*/\1/p')"
  [[ "$ev" == state/quiver-feedback/context-comes-back-empty-*.md ]]
  f="$GTM_ROOT/$ev"
  [ -f "$f" ]
  grep -q "Title: Context comes back empty" "$f"
  grep -q "### What happened" "$f"
  grep -q "Filed from GTM OS" "$f"
  grep -q "public repo built-for-devs/quiver" "$f"
  absent -F "$SK" "$f"
  absent "someone" "$f"
  absent "secretco" "$f"
  grep -qF "https://[workspace]/api/mcp" "$f"
  # The preview is the same body file --only sends.
  sed -n '/^### What happened/,/^Filed from GTM OS/p' "$f" > "$BATS_TEST_TMPDIR/preview-body"
  run "$QF" file --only "Context comes back empty"
  [ "$status" -eq 0 ]
  sed -n '/^### What happened/,/^Filed from GTM OS/p' "$GHDIR/create.md" > "$BATS_TEST_TMPDIR/sent-body"
  cmp "$BATS_TEST_TMPDIR/preview-body" "$BATS_TEST_TMPDIR/sent-body"
  # The inbox line carries the same evidence.
  grep -qF "evidence: $ev |" "$GTM_STATE_ROOT"/decisions/inbox/*quiver-feedback-all.md
}

@test "product and company names become [product], but Quiver stays" {
  set_conf PRODUCTS "acme-cloud widgetly"
  mkdir -p "$GTM_ROOT/profile/acme-cloud" "$GTM_ROOT/profile/widgetly"
  printf -- '---\ncompany: Initech Labs\n---\n# Acme Cloud\n\n## One-liner\nHosting.\n' > "$GTM_ROOT/profile/acme-cloud/product.md"
  printf '# Quiver Helper\n\nA tool.\n' > "$GTM_ROOT/profile/widgetly/product.md"
  add_section "Acme Cloud context missing in Quiver" bug context "Quiver get_context for acme-cloud and Widgetly (Initech Labs, ACME CLOUD) returned nothing. Quiver Helper too. acmecloudy stays."
  run "$QF" file
  [ "$status" -eq 0 ]
  b="$(cat "$GHDIR/create.md")"
  t="$(grep -- '--title' "$GHLOG" | head -n 1)"
  [[ "$b" != *"acme-cloud"* ]]
  [[ "$b" != *"Widgetly"* ]]
  [[ "$b" != *"Initech"* ]]
  [[ "$b" != *"ACME CLOUD"* ]]
  [[ "$t" != *"Acme Cloud"* ]]
  [[ "$t" == *"[product] context missing in Quiver"* ]]
  [[ "$b" == *"Quiver get_context for [product] and [product] ([product], [product])"* ]]
  [[ "$b" == *"Quiver Helper too"* ]]     # a name holding "Quiver" is left alone
  [[ "$b" == *"acmecloudy stays"* ]]      # whole words only
}

@test "off: the hook, pending, and drafts do nothing" {
  set_conf QUIVER_FEEDBACK off
  add_section "Context comes back empty" bug context
  hook_payload "$NOTES" | "$GTM_ROOT/system/hooks/quiver-feedback"
  [ ! -f "$GHLOG" ]
  run "$QF" pending --queue
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  cp "$NOTES" "$BATS_TEST_TMPDIR/before.md"
  run "$QF" draft --tool get_context --error "Internal error"
  [ "$status" -eq 0 ]
  cmp -s "$NOTES" "$BATS_TEST_TMPDIR/before.md"
}

@test "the hook exits 0 on garbage input" {
  set_conf QUIVER_FEEDBACK auto
  run bash -c "echo 'not json' | '$GTM_ROOT/system/hooks/quiver-feedback'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

# --- the store's unexpected-error drafts ---------------------------------------------------

@test "an unexpected Quiver error drafts a redacted bug section once in 7 days" {
  use_quiver
  export QUIVER_MOCK_ERROR="Internal server error at https://acmeprivate.quivergtm.dev for person@example.com"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [[ "$output" == *"Quiver unreachable: Internal server error"* ]]
  [ "$(grep -c '^## [0-9]' "$NOTES")" = 1 ]
  grep -q "^## $(date +%F): get_context failed: Internal server error at https://\[workspace\] for \[email\]$" "$NOTES"
  grep -qx -- '- Type: bug' "$NOTES"
  grep -qx -- '- Area: mcp' "$NOTES"
  grep -q 'system/store called the Quiver MCP tool get_context' "$NOTES"
  absent 'acmeprivate' "$NOTES"
  absent 'person@example.com' "$NOTES"
  absent 'tok-quiver' "$NOTES"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [ "$(grep -c "get_context failed" "$NOTES")" = 1 ]
  # Ask mode never calls gh; the section waits for the morning queue.
  [ ! -f "$GHLOG" ]
  run "$QF" pending
  [[ "$output" == *"File this Quiver issue: get_context failed: Internal server error"* ]]
}

@test "the same error after 7 days drafts a new section" {
  use_quiver
  printf '\n## 2020-01-01: get_context failed: Internal error\n- Type: bug\n' >> "$NOTES"
  export QUIVER_MOCK_ERROR="Internal error"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [ "$(grep -c "get_context failed: Internal error" "$NOTES")" = 2 ]
}

@test "auth and network errors are not drafted" {
  use_quiver
  export QUIVER_MOCK_ERROR="Unauthorized"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  fake_bin deadcurl 'exit 7'
  export GTM_QUIVER_CURL=deadcurl
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  absent '^## [0-9]' "$NOTES"
}

@test "a tool error result drafts the tool name and redacted request" {
  use_quiver
  printf '{"jsonrpc":"2.0","id":1,"result":{"isError":true,"content":[{"type":"text","text":"column due_date does not exist"}]}}' > "$BATS_TEST_TMPDIR/resp.json"
  fake_bin errcurl "cat '$BATS_TEST_TMPDIR/resp.json'"
  export GTM_QUIVER_CURL=errcurl
  run "$GTM_ROOT/system/store" add-task acme "Ship it $SK" 2026-12-01
  [ "$status" -eq 3 ]
  grep -q "^## $(date +%F): create_task failed: create_task failed: column due_date does not exist$" "$NOTES"
  grep -q 'Request arguments (text values shown as lengths): {"title":"([0-9]* characters)","due_date":"2026-12-01"}' "$NOTES"
  absent -F "$SK" "$NOTES"
  absent 'Ship it' "$NOTES"
}

@test "auto: an unexpected error is drafted and filed" {
  use_quiver
  set_conf QUIVER_FEEDBACK auto
  export QUIVER_MOCK_ERROR="Internal error"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [ "$(gh_calls create)" = 1 ]
  grep -q '^issue create -R built-for-devs/quiver --title get_context failed: Internal error --body-file .* --label bug --label mcp$' "$GHLOG"
  grep -qx -- "- Issue: $REPO_URL/issues/101" "$NOTES"
}
