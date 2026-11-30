#!/usr/bin/env bats
# shellcheck disable=SC2016,SC1091  # literal $ prices; job.sh is sourced from the temp repo
load helpers

JOB=jobs/competitor-watch
SNAP="$REPO_SRC/tests/fixtures/snapshots"

setup() {
  setup_repo
  mkdir -p "$GTM_ROOT/profile/my-product"
  cat > "$GTM_ROOT/profile/my-product/competitors.md" <<'EOF'
# Competitors

<!-- One "## Name" per competitor, then "- <type>: <url>" lines.
- homepage: https://ignored.example.com
-->

## Acme Crawl
- homepage: https://acme.example.com
- pricing: https://acme.example.com/pricing
- GitHub: https://github.example.com/acme/crawl
- podcast: https://acme.example.com/podcast

## Beta Labs, Inc.
- changelog: https://beta.example.com/changelog
EOF
  export GTM_PRODUCT=my-product GTM_STORE_MODE=files GTM_RUN_DATE=2026-11-29
  export CW_RUN_TS=20261129T085000Z
  cd "$GTM_ROOT" || return 1
}

stage() { # stage <slug> <type> <fixture>
  local d="state/competitor-watch/$CW_RUN_TS/my-product/$1"
  mkdir -p "$d"
  cp "$SNAP/$3" "$d/$2.json"
}

@test "diff reports changed price" {
  run "$JOB/diff.sh" "$SNAP/pricing-old.json" "$SNAP/pricing-price-change.json"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | jq 'length')" -eq 1 ]
  [ "$(echo "$output" | jq -r '.[0].path')" = "tiers[name=Pro].price" ]
  [ "$(echo "$output" | jq -r '.[0].before')" = '$49/mo' ]
  [ "$(echo "$output" | jq -r '.[0].after')" = '$59/mo' ]
}

@test "diff ignores whitespace and case" {
  run "$JOB/diff.sh" "$SNAP/pricing-old.json" "$SNAP/pricing-whitespace-case.json"
  [ "$status" -eq 0 ]
  [ "$output" = "[]" ]
}

@test "diff ignores reordered array" {
  run "$JOB/diff.sh" "$SNAP/pricing-old.json" "$SNAP/pricing-reordered.json"
  [ "$status" -eq 0 ]
  [ "$output" = "[]" ]
}

@test "diff ignores 0.5% count change" {
  run "$JOB/diff.sh" "$SNAP/github-old.json" "$SNAP/github-small-count.json"
  [ "$status" -eq 0 ]
  [ "$output" = "[]" ]
}

@test "diff ignores rounded count string and empty new value" {
  echo '{"stars": 12345, "language": "Go"}' > "$BATS_TEST_TMPDIR/a.json"
  echo '{"stars": "12.3k", "language": null}' > "$BATS_TEST_TMPDIR/b.json"
  run "$JOB/diff.sh" "$BATS_TEST_TMPDIR/a.json" "$BATS_TEST_TMPDIR/b.json"
  [ "$status" -eq 0 ]
  [ "$output" = "[]" ]
}

@test "diff reports 5% count change and new array member" {
  echo '{"stars": 1000, "topics": ["a", "b"]}' > "$BATS_TEST_TMPDIR/a.json"
  echo '{"stars": 1050, "topics": ["a", "b", "c"]}' > "$BATS_TEST_TMPDIR/b.json"
  run "$JOB/diff.sh" "$BATS_TEST_TMPDIR/a.json" "$BATS_TEST_TMPDIR/b.json"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | jq -r '[.[].path] | join(",")')" = "stars,topics" ]
}

@test "parses competitors.md into page list" {
  bats_require_minimum_version 1.5.0
  run --separate-stderr "$JOB/parse-competitors.sh" my-product
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | grep -c .)" -eq 4 ]
  [ "$(echo "$output" | sed -n 1p)" = "$(printf 'acme-crawl\tAcme Crawl\thomepage\thttps://acme.example.com')" ]
  [ "$(echo "$output" | sed -n 3p)" = "$(printf 'acme-crawl\tAcme Crawl\tgithub\thttps://github.example.com/acme/crawl')" ]
  [ "$(echo "$output" | sed -n 4p)" = "$(printf 'beta-labs-inc\tBeta Labs, Inc.\tchangelog\thttps://beta.example.com/changelog')" ]
  [[ "$output" != *ignored* ]]
  [[ "$output" != *podcast* ]]
  [[ "$stderr" == *podcast* ]]
}

@test "template competitors.md counts as not filled in" {
  printf '<!-- fill me in -->\n## Example\n- homepage: https://example.com\n' > profile/my-product/competitors.md
  run "$JOB/parse-competitors.sh" my-product
  [ "$status" -eq 4 ]
}

@test "first run writes snapshot without diffs" {
  stage acme-crawl pricing pricing-old.json
  . "$JOB/job.sh"
  run POST
  [ "$status" -eq 0 ]
  [ -f knowledge/competitors/my-product/acme-crawl/pricing.json ]
  [ ! -e knowledge/competitors/my-product/changes/2026-11-29.json ]
  [ ! -e "state/competitor-watch/$CW_RUN_TS/my-product/acme-crawl/pricing.json" ]
}

@test "second run writes changes file and moves snapshot" {
  mkdir -p knowledge/competitors/my-product/acme-crawl
  cp "$SNAP/pricing-old.json" knowledge/competitors/my-product/acme-crawl/pricing.json
  stage acme-crawl pricing pricing-price-change.json
  . "$JOB/job.sh"
  run POST
  [ "$status" -eq 0 ]
  f=knowledge/competitors/my-product/changes/2026-11-29.json
  [ -f "$f" ]
  [ "$(jq -r '.[0].competitor' "$f")" = "Acme Crawl" ]
  [ "$(jq -r '.[0].type' "$f")" = "pricing" ]
  [ "$(jq -r '.[0].url' "$f")" = "https://acme.example.com/pricing" ]
  [ "$(jq -r '.[0].changes[0].after' "$f")" = '$59/mo' ]
  [ "$(jq -r '.tiers[1].price' knowledge/competitors/my-product/acme-crawl/pricing.json)" = '$59/mo' ]
}

@test "skips in quiver mode" {
  export GTM_STORE_MODE=quiver
  . "$JOB/job.sh"
  [ "$NO_SESSION" = 1 ]
  run WORK
  [ "$output" = "competitor-watch my-product: skipped, Quiver watches competitors" ]
  [ -z "$(declare -F POST)" ]
}

@test "files mode defines session contract" {
  . "$JOB/job.sh"
  [ "$SCHEDULE" = "daily 08:50" ]
  [ -n "$PROMPT" ]
  [[ " ${ALLOWED_TOOLS[*]} " == *" WebFetch "* ]]
  [[ " ${ALLOWED_TOOLS[*]} " == *"Write(state/competitor-watch/**)"* ]]
  run PRE
  [ "$status" -eq 0 ]
  [[ "$output" == *"state/competitor-watch/$CW_RUN_TS/my-product/"* ]]
  [[ "$output" == *"https://acme.example.com/pricing"* ]]
}

@test "PRE asks for competitors.md when it is not filled in" {
  rm profile/my-product/competitors.md
  . "$JOB/job.sh"
  run PRE
  [[ "$output" == *"Fill in profile/my-product/competitors.md, then rerun?"* ]]
}

@test "API backend extracts in PRE and never prints the key" {
  # The backend name is allowlisted only under jobs/competitor-watch/, so read it from job.sh.
  EXTRACT_BACKEND="$(sed -n 's/^if \[ "\$CW_BACKEND" = \([a-z]*\) \]; then$/\1/p' "$JOB/job.sh" | head -1)"
  [ -n "$EXTRACT_BACKEND" ]
  export EXTRACT_BACKEND
  printf '#!/usr/bin/env bash\necho "secret-key-123"\n' > system/secret
  chmod +x system/secret
  fake_bin curl '
out=""; hdr=""; body=""
while [ $# -gt 0 ]; do
  case "$1" in -o) out="$2"; shift ;; -H) [ "$2" = "@-" ] && hdr="@-"; shift ;; --data-binary) body="${2#@}"; shift ;; esac
  shift
done
[ "$hdr" = "@-" ] && cat > "$BATS_TEST_TMPDIR/curl-headers"
if grep -q /pricing "$body"; then echo "{}" > "$out"; printf 500; exit 0; fi
echo "{\"primary_tagline\": \"Crawl it\"}" > "$out"
printf 200'
  export BATS_TEST_TMPDIR
  . "$JOB/job.sh"
  run PRE
  [ "$status" -eq 0 ]
  [[ "$output" != *secret-key-123* ]]
  grep -q "Bearer secret-key-123" "$BATS_TEST_TMPDIR/curl-headers"
  [ "$(jq -r .primary_tagline "state/competitor-watch/$CW_RUN_TS/my-product/acme-crawl/homepage.json")" = "Crawl it" ]
  [ ! -e "state/competitor-watch/$CW_RUN_TS/my-product/acme-crawl/pricing.json" ]
  [[ "$output" == *"Handle only these"* ]]
  [[ "$output" == *"https://acme.example.com/pricing	(HTTP 500)"* ]]
}
