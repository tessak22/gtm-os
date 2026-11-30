#!/usr/bin/env bats
load helpers

# Write KEY=<raw> exactly as given, so values can carry their own quotes.
set_conf_raw() {
  grep -v "^$1=" "$GTM_CONF" > "$GTM_CONF.tmp" || true
  printf '%s=%s\n' "$1" "$2" >> "$GTM_CONF.tmp"
  mv "$GTM_CONF.tmp" "$GTM_CONF"
}

setup() {
  setup_repo
  SECRET="$GTM_ROOT/system/secret"
}

@test "get substitutes handle" {
  set_conf_raw SECRET_CMD "'printf %s \"val-{handle}\"'"
  run "$SECRET" get api-key
  [ "$status" -eq 0 ]
  [ "$output" = "val-api-key" ]
}

@test "get prints no trailing newline" {
  set_conf_raw SECRET_CMD "'printf \"%s\\n\" \"val-{handle}\"'"
  [ "$("$SECRET" get k | od -An -c | tr -d ' ')" = "val-k" ]
}

@test "get missing handle exits 1 with hint" {
  set_conf_raw SECRET_CMD "'exit 1'"
  run "$SECRET" get nope
  [ "$status" -eq 1 ]
  [[ "$output" == *"secret 'nope' not found; set it with system/secret set nope"* ]]
}

@test "get empty value counts as missing" {
  set_conf_raw SECRET_CMD "'printf \"\"'"
  run "$SECRET" get blank
  [ "$status" -eq 1 ]
}

@test "check all present" {
  set_conf_raw SECRET_CMD "'printf %s \"val-{handle}\"'"
  run "$SECRET" check a b c
  [ "$status" -eq 0 ]
  [[ "$output" != *val-* ]]
}

@test "check reports the missing handle" {
  set_conf_raw SECRET_CMD "'[ {handle} = good ] && printf ok'"
  run "$SECRET" check good bad
  [ "$status" -eq 1 ]
  [[ "$output" == *bad* ]]
  [[ "$output" != *ok* ]]
}

@test "handle with shell metacharacters is rejected" {
  set_conf_raw SECRET_CMD "'printf %s \"val-{handle}\"'"
  run "$SECRET" get 'a;rm'
  [ "$status" -eq 2 ]
  run "$SECRET" get 'a b'
  [ "$status" -eq 2 ]
  run "$SECRET" check ok '$(x)'
  [ "$status" -eq 2 ]
}

@test "empty SECRET_CMD uses the macOS Keychain" {
  fake_bin security 'echo "$*" > "$BATS_TEST_TMPDIR/args"; printf kc-val'
  run "$SECRET" get my-key
  [ "$status" -eq 0 ]
  [ "$output" = "kc-val" ]
  [ "$(cat "$BATS_TEST_TMPDIR/args")" = "find-generic-password -s gtm-os -a my-key -w" ]
}

@test "set stores in the Keychain from stdin" {
  fake_bin security 'echo "$*" > "$BATS_TEST_TMPDIR/args"'
  run bash -c "printf 's3cret' | '$SECRET' set my-key"
  [ "$status" -eq 0 ]
  [[ "$(cat "$BATS_TEST_TMPDIR/args")" == "add-generic-password -U -s gtm-os -a my-key -w s3cret" ]]
  [[ "$output" != *s3cret* ]]
}

@test "set with a custom manager explains how to add it" {
  set_conf_raw SECRET_CMD "'op read \"op://Private/{handle}/credential\"'"
  run bash -c "printf 'v' | '$SECRET' set my-key"
  [ "$status" -eq 1 ]
  [[ "$output" == *"my-key"* ]]
  [[ "$output" == *"secret manager"* ]]
}

@test "unknown command shows usage" {
  run "$SECRET" frob
  [ "$status" -eq 2 ]
  [[ "$output" == *usage* ]]
}
