#!/usr/bin/env bats
load helpers

setup() {
  setup_repo
  export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
  export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
  cd "$GTM_ROOT"
  rm -rf jobs/demo
  mkdir -p jobs/demo
  printf 'Never: post anything.\nExpect: one report.\n' > jobs/demo/expectations.md
  printf 'Do the demo.\n' > jobs/demo/SKILL.md
  git init -q -b main .
  git add -A
  git commit -qm init
  # The change under review touches the demo job.
  printf 'Do the demo, twice.\n' > jobs/demo/SKILL.md
  ARGS="$BATS_TEST_TMPDIR/claude-args"
  STDIN="$BATS_TEST_TMPDIR/claude-stdin"
}

fake_claude() {
  # fake_claude <reply text>
  fake_bin claude "printf '%s\n' \"\$@\" > '$ARGS'; cat > '$STDIN'; printf '%s\n' '$1'"
}

@test "clean review exits 0 and records" {
  fake_claude "No findings."
  run "$GTM_ROOT/system/review" --base main
  [ "$status" -eq 0 ]
  [[ "$output" == *"No findings"* ]]
  rec="$GTM_STATE_ROOT/review-records.jsonl"
  [ "$(wc -l < "$rec" | tr -d ' ')" = 1 ]
  [ "$(jq -r '.findings_count' "$rec")" = 0 ]
  [ "$(jq -r '.base' "$rec")" = main ]
  [ "$(jq -r '.head' "$rec")" = "$(git rev-parse HEAD)" ]
  [ "$(jq -r '.ts' "$rec")" != null ]
  grep -q 'Do the demo, twice' "$STDIN"
  grep -qx -- '--model' "$ARGS"
  grep -qx 'opus' "$ARGS"
}

@test "findings exit 1" {
  fake_claude "1. [high] jobs/demo/SKILL.md:1 Says twice. Fix: say once."
  run "$GTM_ROOT/system/review" --base main
  [ "$status" -eq 1 ]
  [[ "$output" == *"1. [high] jobs/demo/SKILL.md:1"* ]]
  [ "$(jq -r '.findings_count' "$GTM_STATE_ROOT/review-records.jsonl")" = 1 ]
}

@test "includes touched job expectations in prompt" {
  fake_claude "No findings."
  run "$GTM_ROOT/system/review" --base main
  [ "$status" -eq 0 ]
  grep -q 'Never: post anything.' "$ARGS"
  grep -q 'jobs/demo/expectations.md' "$ARGS"
  # The review skill is part of the prompt too.
  grep -q 'No findings' "$ARGS"
}

@test "REVIEW_MODEL and HARNESS_BIN are honored" {
  fake_bin myharness "printf '%s\n' \"\$@\" > '$ARGS'; cat >/dev/null; echo 'No findings.'"
  set_conf HARNESS_BIN myharness
  REVIEW_MODEL=sonnet run "$GTM_ROOT/system/review" --base main
  [ "$status" -eq 0 ]
  grep -qx 'sonnet' "$ARGS"
}

@test "reply that is not a review is a failure" {
  fake_claude "Please sign in to continue."
  run "$GTM_ROOT/system/review" --base main
  [ "$status" -eq 3 ]
  [ ! -f "$GTM_STATE_ROOT/review-records.jsonl" ]
}

@test "no changes to review" {
  git checkout -q -- jobs/demo/SKILL.md
  fake_claude "No findings."
  run "$GTM_ROOT/system/review" --base main
  [ "$status" -eq 0 ]
  [[ "$output" == *"No changes to review"* ]]
  [ ! -f "$ARGS" ]
}

@test "paths limit the diff and include untracked files" {
  mkdir -p skills/new
  printf 'A new skill.\n' > skills/new/SKILL.md
  fake_claude "No findings."
  run "$GTM_ROOT/system/review" --base main --paths 'skills/*'
  [ "$status" -eq 0 ]
  grep -q 'A new skill' "$STDIN"
  ! grep -q 'Do the demo, twice' "$STDIN"
}
