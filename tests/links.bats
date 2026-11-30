#!/usr/bin/env bats
# system/checks/links: cited links that no longer load. curl is faked; no network.
load helpers
bats_require_minimum_version 1.5.0

setup() {
  setup_repo
  fake_dns
  export CALLS="$BATS_TEST_TMPDIR/curl-calls"
  : > "$CALLS"
  # Fake curl: logs its argv, prints the HTTP code for the URL (its last argument) from a small
  # table; *hop* URLs redirect to $FAKE_REDIRECT.
  fake_bin curl 'printf "%s " "$@" >> "$CALLS"; echo >> "$CALLS"; u="${!#}"; case "$u" in *hop*) printf "302 %s" "$FAKE_REDIRECT" ;; *gone*) echo 404 ;; *nohost*) echo 000 ;; *blocked*) echo 403 ;; *down*) echo 503 ;; *) echo 200 ;; esac'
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

@test "a link whose host resolves to a local or private address is never fetched" {
  printf 'evil.test 127.0.0.1\nlan.test 192.168.1.5\ncg.test 100.64.0.9\n' > "$FAKE_DNS"
  printf 'See http://127.0.0.1.nip.io:9/ and http://evil.test:9/x and https://lan.test/ and https://cg.test/ and http://127.0.0.1/\n' > "$F"
  printf '127.0.0.1.nip.io 127.0.0.1\n' >> "$FAKE_DNS"
  run "$GTM_ROOT/system/checks/links" "$F"
  [ "$status" -eq 0 ]
  [ ! -s "$CALLS" ]
}

@test "links pin curl to the checked address and check every redirect hop" {
  printf 'evil.test 10.0.0.8\n' > "$FAKE_DNS"
  export FAKE_REDIRECT="http://evil.test:9/admin"
  printf 'See https://vendor.test/hop\n' > "$F"
  run "$GTM_ROOT/system/checks/links" "$F"
  [ "$status" -eq 0 ]
  [ "$(wc -l < "$CALLS" | tr -d ' ')" -eq 1 ]
  grep -q -- '--resolve vendor.test:443:93.184.215.14' "$CALLS"
  grep -q -- '--max-redirs 0' "$CALLS"
  run ! grep -q 'evil.test' "$CALLS"

  : > "$CALLS"
  export FAKE_REDIRECT="https://vendor.test/gone"
  run "$GTM_ROOT/system/checks/links" "$F"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL links: https://vendor.test/hop (page not found, 404)"* ]]
  [ "$(wc -l < "$CALLS" | tr -d ' ')" -eq 2 ]
}

@test "a link whose host does not resolve is reported without a request" {
  printf 'dead.test none\n' > "$FAKE_DNS"
  printf 'See https://dead.test/x\n' > "$F"
  run "$GTM_ROOT/system/checks/links" "$F"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL links: https://dead.test/x (no answer"* ]]
  [ ! -s "$CALLS" ]
}
