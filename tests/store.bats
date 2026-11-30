#!/usr/bin/env bats
load helpers

MOCK="$REPO_SRC/tests/fixtures/quiver-mock.sh"

setup() {
  setup_repo
  # Fake secret command in the temp copy: quiver-<product> resolves, anything else fails.
  cat > "$GTM_ROOT/system/secret" <<'EOF'
#!/usr/bin/env bash
case "$2" in quiver-*) printf 'tok-%s' "$2" ;; *) exit 1 ;; esac
EOF
  chmod +x "$GTM_ROOT/system/secret"
  export QUIVER_MOCK_LOG="$BATS_TEST_TMPDIR/quiver.log"
  export QUIVER_MOCK_DIR="$BATS_TEST_TMPDIR/quiver"
  mkdir -p "$QUIVER_MOCK_DIR"
  TODAY="$(date +%F)"
}

fill_profile() { # fill_profile <product>
  local d="$GTM_ROOT/profile/$1" f
  mkdir -p "$d"
  for f in product audience voice competitors sources; do
    printf '# %s\n\nFilled %s text.\n' "$f" "$f" > "$d/$f.md"
  done
}

use_quiver() {
  set_conf PRODUCTS "acme"
  set_conf QUIVER_acme "hosted"
  set_conf QUIVER_URL_acme "https://acme.quiver.example/"
  export GTM_QUIVER_CURL="$MOCK"
}

@test "mode is files by default and quiver when hosted" {
  run "$GTM_ROOT/system/store" mode my-product
  [ "$status" -eq 0 ]
  [ "$output" = "files" ]
  use_quiver
  run "$GTM_ROOT/system/store" mode acme
  [ "$output" = "quiver" ]
}

@test "unknown product exits 2" {
  run "$GTM_ROOT/system/store" mode nope
  [ "$status" -eq 2 ]
}

@test "files context concatenates profile" {
  fill_profile my-product
  run "$GTM_ROOT/system/store" context my-product
  [ "$status" -eq 0 ]
  [[ "$output" == *"## product"* ]]
  [[ "$output" == *"Filled competitors text."* ]]
  [[ "$output" == *"## sources"* ]]
}

@test "files context lists missing and template files" {
  rm "$GTM_ROOT/profile/my-product/sources.md"
  run "$GTM_ROOT/system/store" context my-product
  [ "$status" -eq 4 ]
  [[ "$output" == *"missing: profile/my-product/sources.md"* ]]
  [[ "$output" == *"missing: profile/my-product/voice.md"* ]]
}

@test "files context half filled lists only the gaps" {
  fill_profile my-product
  printf '# voice\n<!-- fill me in -->\n' > "$GTM_ROOT/profile/my-product/voice.md"
  run "$GTM_ROOT/system/store" context my-product
  [ "$status" -eq 4 ]
  [[ "$output" == *"missing: profile/my-product/voice.md"* ]]
  [[ "$output" != *"missing: profile/my-product/product.md"* ]]
}

@test "templates ship with the fill-me-in marker" {
  for f in product audience voice competitors sources; do
    grep -qF '<!-- fill me in -->' "$REPO_SRC/profile/my-product/$f.md"
  done
  grep -q '^## Words to avoid' "$REPO_SRC/profile/my-product/voice.md"
}

@test "quiver context formats get_context" {
  use_quiver
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 0 ]
  [[ "$output" == *"## Quiver context v3"* ]]
  [[ "$output" == *"### Positioning statement"* ]]
  [[ "$output" == *"### Words to avoid"* ]]
  [[ "$output" == *"- synergy"* ]]
  [[ "$output" != *"tok-quiver-acme"* ]]
  grep -q 'tool=get_context' "$QUIVER_MOCK_LOG"
  grep -q 'auth=Authorization: Bearer tok-quiver-acme' "$QUIVER_MOCK_LOG"
  grep -q 'url=https://acme.quiver.example/api/mcp' "$QUIVER_MOCK_LOG"
}

@test "quiver unreachable exits 3" {
  use_quiver
  fake_bin deadcurl 'exit 7'
  export GTM_QUIVER_CURL=deadcurl
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [[ "$output" == *"Quiver unreachable"* ]]
}

@test "quiver auth error exits 3" {
  use_quiver
  export QUIVER_MOCK_ERROR="Unauthorized"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [[ "$output" == *"Quiver unreachable: Unauthorized"* ]]
}

@test "quiver missing token exits 3 with a fix" {
  use_quiver
  printf '#!/usr/bin/env bash\nexit 1\n' > "$GTM_ROOT/system/secret"
  run "$GTM_ROOT/system/store" context acme
  [ "$status" -eq 3 ]
  [[ "$output" == *"system/secret set quiver-acme"* ]]
}

@test "save-report same day overwrites file" {
  printf 'first\n' > "$BATS_TEST_TMPDIR/r1.md"
  printf 'second\n' > "$BATS_TEST_TMPDIR/r2.md"
  run "$GTM_ROOT/system/store" save-report my-product rival-intel "$BATS_TEST_TMPDIR/r1.md"
  [ "$status" -eq 0 ]
  run "$GTM_ROOT/system/store" save-report my-product rival-intel "$BATS_TEST_TMPDIR/r2.md"
  [ "$status" -eq 0 ]
  expected="$GTM_ROOT/outputs/reports/${TODAY:0:4}/${TODAY:5:2}/rival-intel-my-product-$TODAY.md"
  [ "$output" = "$expected" ]
  [ "$(cat "$expected")" = "second" ]
  [ "$(find "$GTM_ROOT/outputs/reports" -type f | wc -l | tr -d ' ')" = "1" ]
}

@test "prior-report files returns newest or empty" {
  run "$GTM_ROOT/system/store" prior-report my-product rival-intel
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  mkdir -p "$GTM_ROOT/outputs/reports/2026/01" "$GTM_ROOT/outputs/reports/2026/02"
  touch "$GTM_ROOT/outputs/reports/2026/01/rival-intel-my-product-2026-01-05.md"
  touch "$GTM_ROOT/outputs/reports/2026/02/rival-intel-my-product-2026-02-01.md"
  touch "$GTM_ROOT/outputs/reports/2026/02/rival-intel-other-2026-02-09.md"
  run "$GTM_ROOT/system/store" prior-report my-product rival-intel
  [ "$output" = "$GTM_ROOT/outputs/reports/2026/02/rival-intel-my-product-2026-02-01.md" ]
}

@test "save-report quiver updates same-day artifact" {
  use_quiver
  printf '[{"id":"old-1","title":"rival-intel acme 2020-01-01","created_at":"2020-01-01T00:00:00Z"},{"id":"same-2","title":"rival-intel acme %s","created_at":"%sT01:00:00Z"}]' "$TODAY" "$TODAY" > "$QUIVER_MOCK_DIR/list_artifacts.json"
  printf 'report body\n' > "$BATS_TEST_TMPDIR/r.md"
  run "$GTM_ROOT/system/store" save-report acme rival-intel "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 0 ]
  [ "$output" = "https://acme.quiver.example/artifacts/same-2" ]
  grep -q 'tool=update_artifact' "$QUIVER_MOCK_LOG"
  ! grep -q 'tool=save_artifact' "$QUIVER_MOCK_LOG"
  grep 'tool=update_artifact' "$QUIVER_MOCK_LOG" | grep -q 'report body'
}

@test "save-report quiver creates artifact when none today" {
  use_quiver
  printf 'report body\n' > "$BATS_TEST_TMPDIR/r.md"
  run "$GTM_ROOT/system/store" save-report acme rival-intel "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 0 ]
  [ "$output" = "https://acme.quiver.example/artifacts/new-123" ]
  grep 'tool=save_artifact' "$QUIVER_MOCK_LOG" | grep -q "rival-intel acme $TODAY"
}

@test "prior-report quiver returns newest artifact url" {
  use_quiver
  printf '[{"id":"a","title":"rival-intel acme 2026-01-01","created_at":"2026-01-01T00:00:00Z"},{"id":"b","title":"rival-intel acme 2026-01-03","created_at":"2026-01-03T00:00:00Z"},{"id":"c","title":"weekly-report acme 2026-01-04","created_at":"2026-01-04T00:00:00Z"}]' > "$QUIVER_MOCK_DIR/list_artifacts.json"
  run "$GTM_ROOT/system/store" prior-report acme rival-intel
  [ "$status" -eq 0 ]
  [ "$output" = "https://acme.quiver.example/artifacts/b" ]
}

@test "add-task appends to tasks.md and tasks lists it" {
  run "$GTM_ROOT/system/store" add-task my-product "Fix the pricing page" 2026-12-01 https://example.com/x
  [ "$status" -eq 0 ]
  grep -qxF -- '- [ ] Fix the pricing page (due 2026-12-01) https://example.com/x' "$GTM_ROOT/outputs/tasks.md"
  run "$GTM_ROOT/system/store" tasks my-product
  [ "$status" -eq 0 ]
  [[ "$output" == *"Fix the pricing page (due 2026-12-01)"* ]]
}

@test "add-task with two products tags and filters by product" {
  set_conf PRODUCTS "acme widgets"
  "$GTM_ROOT/system/store" add-task acme "Acme thing" 2026-12-01
  "$GTM_ROOT/system/store" add-task widgets "Widget thing" 2026-12-02
  run "$GTM_ROOT/system/store" tasks widgets
  [[ "$output" == *"Widget thing"* ]]
  [[ "$output" != *"Acme thing"* ]]
}

@test "add-task rejects a bad date" {
  run "$GTM_ROOT/system/store" add-task my-product "x" tomorrow
  [ "$status" -eq 2 ]
}

@test "add-task and tasks in quiver mode" {
  use_quiver
  run "$GTM_ROOT/system/store" add-task acme "Ship it" 2026-12-01 https://example.com/a
  [ "$status" -eq 0 ]
  grep 'tool=create_task' "$QUIVER_MOCK_LOG" | grep -q '"due_date":"2026-12-01"'
  run "$GTM_ROOT/system/store" tasks acme
  [ "$status" -eq 0 ]
  [[ "$output" == *"Write the launch post (due 2026-12-03)"* ]]
}

@test "quiver tool list excludes apply_context_update" {
  grep -qx get_context "$REPO_SRC/system/store.d/quiver-tools.txt"
  grep -qx propose_context_update "$REPO_SRC/system/store.d/quiver-tools.txt"
  ! grep -q apply_context_update "$REPO_SRC/system/store.d/quiver-tools.txt"
}
