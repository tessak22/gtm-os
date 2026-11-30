#!/usr/bin/env bats
# system/checks/links: cited links that no longer load. curl is faked; no network.
load helpers

setup() {
  setup_repo
  # Fake curl: prints the HTTP code for the URL (its last argument) from a small table.
  fake_bin curl 'u="${!#}"; case "$u" in *gone*) echo 404 ;; *nohost*) echo 000 ;; *blocked*) echo 403 ;; *down*) echo 503 ;; *) echo 200 ;; esac'
  F="$BATS_TEST_TMPDIR/r.md"
}

@test "broken and unreachable links fail; working, blocked, and example links pass" {
  cat > "$F" <<'MD'
# Report
- Pricing changed ([source](https://vendor.test/pricing)).
- Old page (https://vendor.test/gone).
- D1 | acme | rival-intel | Track it? | recommend: yes | evidence: https://nohost.test/x | artifact: none
- Blocked to bots: https://blocked.test/a and flaky https://down.test/b
- Example: https://example.com/docs
MD
  run "$GTM_ROOT/system/checks/links" "$F"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL links: https://vendor.test/gone (page not found, 404)"* ]]
  [[ "$output" == *"FAIL links: https://nohost.test/x (no answer"* ]]
  [[ "$output" != *"pricing"* ]]
  [[ "$output" != *"blocked.test"* ]]
  [[ "$output" != *"down.test"* ]]
  [[ "$output" != *"example.com"* ]]
}

@test "a file with no links passes" {
  printf '# Report\nNothing cited.\n' > "$F"
  run "$GTM_ROOT/system/checks/links" "$F"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "trailing punctuation is not part of the URL and duplicates are checked once" {
  printf 'See https://vendor.test/gone. Again https://vendor.test/gone, twice.\n' > "$F"
  run "$GTM_ROOT/system/checks/links" "$F"
  [ "$(printf '%s\n' "$output" | grep -c 'FAIL links')" -eq 1 ]
}
