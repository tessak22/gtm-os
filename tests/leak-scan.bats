#!/usr/bin/env bats
load helpers

setup() {
  setup_repo
  SCAN="$GTM_ROOT/system/checks/leak-scan"
  W="$BATS_TEST_TMPDIR/w"; mkdir -p "$W/docs"
  printf 'Acmecorp\n' > "$BATS_TEST_TMPDIR/deny.txt"
}

@test "flags home path" {
  printf 'see /Users/someone/x\n' > "$W/a.md"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" "$W"
  [ "$status" -eq 1 ]
  [[ "$output" == *LEAK* ]]
}

@test "flags denylist term case-insensitively" {
  printf 'we love acmecorp\n' > "$W/a.md"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" "$W"
  [ "$status" -eq 1 ]
}

@test "denylist matches whole words only" {
  printf 'acmecorporation is fine\n' > "$W/a.md"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" "$W"
  [ "$status" -eq 0 ]
}

@test "allowlist permits term in one file" {
  printf 'docs/my-setup.md\tAcmecorp\n' >> "$GTM_ROOT/system/checks/leak-allowlist.txt"
  printf 'I work at Acmecorp\n' > "$W/docs/my-setup.md"
  printf 'Acmecorp\n' > "$W/README.md"
  cd "$W"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" docs/my-setup.md
  [ "$status" -eq 0 ]
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" README.md
  [ "$status" -eq 1 ]
}

@test "example.com email allowed, real email flagged" {
  printf 'mail you@example.com\n' > "$W/a.md"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" "$W/a.md"
  [ "$status" -eq 0 ]
  printf 'mail someone@realco.io\n' > "$W/b.md"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" "$W/b.md"
  [ "$status" -eq 1 ]
}

@test "clean tree passes" {
  printf 'nothing to see\n' > "$W/a.md"
  run "$SCAN" --denylist "$BATS_TEST_TMPDIR/deny.txt" "$W"
  [ "$status" -eq 0 ]
}
