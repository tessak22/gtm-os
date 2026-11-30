#!/usr/bin/env bats
load helpers

FIX="$REPO_SRC/tests/fixtures/decisions"

setup() {
  setup_repo
  set_conf PRODUCTS "acme"
  local d="$GTM_ROOT/profile/acme" f
  mkdir -p "$d"
  for f in product audience competitors sources; do
    printf '# %s\n\nFilled.\n' "$f" > "$d/$f.md"
  done
  cat > "$d/voice.md" <<'EOF'
# Voice

## How we sound
Plain.

## Words to avoid
- synergy
- best-in-class (as self-description)
- leverage / unlock

## Other
- not a banned word
EOF
  mkdir -p "$GTM_ROOT/jobs/testjob"
  cat > "$GTM_ROOT/jobs/testjob/expectations.md" <<'EOF'
Do: cite a source for every claim.
Never: promise `guaranteed results` or `10x` anything.
- Never: use `click here`.
EOF
}

check() { # check <fixture> [job]
  run "$GTM_ROOT/system/checks/run" "$1" --job "${2:-testjob}" --product acme
}

@test "valid decisions pass" {
  check "$FIX/valid.md"
  echo "$output"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "missing recommend field fails decisions-format" {
  check "$FIX/missing-recommend.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL decisions-format:"* ]]
}

@test "decision numbering gap fails decisions-format" {
  check "$FIX/bad-numbering.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL decisions-format:"*"D3 where D2 was expected"* ]]
}

@test "unknown product fails decisions-format" {
  check "$FIX/unknown-product.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL decisions-format:"*"someone-else"* ]]
}

@test "word to avoid fails" {
  check "$FIX/word-to-avoid.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL words-to-avoid:"*"synergy"* ]]
}

@test "words to avoid come from quiver context too" {
  set_conf QUIVER_acme hosted
  set_conf QUIVER_URL_acme "https://acme.quiver.example"
  printf '#!/usr/bin/env bash\nprintf tok\n' > "$GTM_ROOT/system/secret"
  chmod +x "$GTM_ROOT/system/secret"
  export GTM_QUIVER_CURL="$REPO_SRC/tests/fixtures/quiver-mock.sh"
  check "$FIX/word-to-avoid.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL words-to-avoid:"* ]]
}

@test "never-line literal fails" {
  check "$FIX/never-literal.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL never-lines:"*"guaranteed results"* ]]
}

@test "never-line rule is quiet without expectations" {
  check "$FIX/never-literal.md" otherjob
  [ "$status" -eq 0 ]
}

@test "decision without evidence url fails source-links" {
  check "$FIX/no-evidence.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL source-links:"* ]]
}

@test "figure claim without a source fails source-links" {
  check "$FIX/unsourced-figure.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL source-links:"*"40%"* ]]
}

@test "email address fails secrets-emails" {
  check "$FIX/email.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL secrets-emails:"*"email"* ]]
}

@test "api key shape fails secrets-emails" {
  check "$FIX/api-key.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL secrets-emails:"*"key"* ]]
  [[ "$output" != *"FAKEFAKEFAKEFAKEFAKEFAKE1234"* ]]
}

@test "em dash fails" {
  f="$BATS_TEST_TMPDIR/em.md"
  printf '# Report\n\nA line with a dash \342\200\224 right here.\n' > "$f"
  check "$f"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL em-dash:"*"line 3"* ]]
}

@test "reply draft with version, figure, and two links fails reply-drafts" {
  check "$FIX/reply-draft.md"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL reply-drafts:"*"version"* ]]
  [[ "$output" == *"FAIL reply-drafts:"*"figure"* ]]
  [[ "$output" == *"FAIL reply-drafts:"*"link"* ]]
}

@test "missing output file exits 2" {
  run "$GTM_ROOT/system/checks/run" "$BATS_TEST_TMPDIR/nope.md" --job testjob --product acme
  [ "$status" -eq 2 ]
}
