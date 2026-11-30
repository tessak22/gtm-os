#!/usr/bin/env bats
load helpers

setup() {
  setup_repo
  set_conf PRODUCTS "acme beta"
  D="$GTM_STATE_ROOT/decisions"
  mkdir -p "$D/inbox"
  TODAY="$(date +%F)"
  DAY="$D/$TODAY.md"
}

dec() { "$GTM_ROOT/system/decisions" "$@"; }

inbox() {
  # inbox <name> <line>...
  local f="$D/inbox/$1.md"; shift
  { echo "# run output"; echo; echo "## Decisions"; printf '%s\n' "$@"; } > "$f"
}

seed_two() {
  inbox 20261129T080000Z-rival-intel-beta \
    "- D1 | beta | rival-intel | Watch competitor X? | recommend: yes | evidence: https://x.test/1 | artifact: outputs/reports/a.md"
  inbox 20261129T090000Z-community-signals-acme \
    "- D1 | acme | community-signals | Draft a reply to thread Y? | recommend: yes | evidence: https://y.test/2 | artifact: outputs/reports/b.md" \
    "- D2 | acme | community-signals | Add Z to the CRM? | recommend: no | evidence: https://z.test/3 | artifact: outputs/reports/b.md"
  dec assemble >/dev/null
}

@test "assemble numbers items across inbox files" {
  seed_two
  [ -f "$DAY" ]
  # products follow os.conf order: acme first, then beta
  run grep -n '^## ' "$DAY"
  [[ "${lines[0]}" == *"## acme"* ]]
  [[ "${lines[1]}" == *"## beta"* ]]
  grep -qx -- '- 1 | open | community-signals | Draft a reply to thread Y? | recommend: yes | evidence: https://y.test/2 | artifact: outputs/reports/b.md' "$DAY"
  grep -qx -- '- 2 | open | community-signals | Add Z to the CRM? | recommend: no | evidence: https://z.test/3 | artifact: outputs/reports/b.md' "$DAY"
  grep -qx -- '- 3 | open | rival-intel | Watch competitor X? | recommend: yes | evidence: https://x.test/1 | artifact: outputs/reports/a.md' "$DAY"
  # consumed inbox files move to inbox/done
  [ "$(ls "$D/inbox"/*.md 2>/dev/null | wc -l | tr -d ' ')" = 0 ]
  [ "$(ls "$D/inbox/done" | wc -l | tr -d ' ')" = 2 ]
}

@test "same-day rerun keeps numbers and appends" {
  seed_two
  dec mark 1 done "draft printed"
  inbox 20261129T100000Z-weekly-report-acme \
    "- D1 | acme | weekly-report | Share the report? | recommend: yes | evidence: https://w.test/4 | artifact: outputs/reports/c.md"
  dec assemble >/dev/null
  grep -qx -- '- 1 | done | community-signals | Draft a reply to thread Y? | recommend: yes | evidence: https://y.test/2 | artifact: outputs/reports/b.md | result: draft printed' "$DAY"
  grep -q -- '^- 4 | open | weekly-report | Share the report?' "$DAY"
}

@test "carries forward open items" {
  mkdir -p "$D"
  cat > "$D/2020-01-01.md" <<'DAYFILE'
# Decisions 2020-01-01

## beta
- 1 | done | rival-intel | Old done item? | recommend: yes | evidence: https://a.test | artifact: none | result: ok
- 2 | open | rival-intel | Still open item? | recommend: yes | evidence: https://b.test | artifact: none
DAYFILE
  inbox 20261129T080000Z-kb-health-acme \
    "- D1 | acme | kb-health | Archive old artifact? | recommend: yes | evidence: https://c.test | artifact: none"
  run dec assemble
  [ "$status" -eq 0 ]
  ! grep -q 'Old done item' "$DAY"
  grep -qx -- '- 1 | open | rival-intel | Still open item? | recommend: yes | evidence: https://b.test | artifact: none' "$DAY"
  grep -qx -- '- 2 | open | kb-health | Archive old artifact? | recommend: yes | evidence: https://c.test | artifact: none' "$DAY"
}

@test "nothing needs you when empty" {
  run dec assemble
  [ "$status" -eq 0 ]
  [ "$output" = "Nothing needs you" ]
  [ ! -f "$DAY" ]
}

@test "approve records hash" {
  seed_two
  run dec approve 1 3
  [ "$status" -eq 0 ]
  f="$D/approved/$TODAY.jsonl"
  [ "$(wc -l < "$f" | tr -d ' ')" = 2 ]
  [ "$(head -1 "$f" | jq -r '.date')" = "$TODAY" ]
  [ "$(head -1 "$f" | jq -r '.n')" = 1 ]
  [ "$(head -1 "$f" | jq -r '.line_hash' | wc -c | tr -d ' ')" = 65 ]
  [ "$(head -1 "$f" | jq -r '.ts')" != null ]
  run dec approved 1
  [ "$status" -eq 0 ]
  run dec approved 2
  [ "$status" -ne 0 ]
}

@test "approved fails if line changed after approval" {
  seed_two
  dec approve 1
  sed 's/Draft a reply to thread Y?/Post a reply to thread Y?/' "$DAY" > "$DAY.x" && mv "$DAY.x" "$DAY"
  run dec approved 1
  [ "$status" -ne 0 ]
}

@test "approved still passes after mark done" {
  seed_two
  dec approve 1
  dec mark 1 done "posted"
  run dec approved 1
  [ "$status" -eq 0 ]
}

@test "approve refuses skipped item" {
  seed_two
  dec mark 2 skipped
  run dec approve 1 2
  [ "$status" -eq 2 ]
  [ ! -s "$D/approved/$TODAY.jsonl" ]
  run dec approve 99
  [ "$status" -eq 2 ]
}

@test "mark done writes result" {
  seed_two
  run dec mark 3 done "https://tasks.test/1"
  [ "$status" -eq 0 ]
  grep -qx -- '- 3 | done | rival-intel | Watch competitor X? | recommend: yes | evidence: https://x.test/1 | artifact: outputs/reports/a.md | result: https://tasks.test/1' "$DAY"
  # marking again replaces the result, never duplicates it
  dec mark 3 failed "oops | with pipe"
  grep -qx -- '- 3 | failed | rival-intel | Watch competitor X? | recommend: yes | evidence: https://x.test/1 | artifact: outputs/reports/a.md | result: oops / with pipe' "$DAY"
  run dec mark 3 maybe
  [ "$status" -eq 2 ]
}

@test "mirrors to memory when system/memory exists" {
  mkdir -p "$GTM_ROOT/system"
  printf '#!/usr/bin/env bash\necho "$*" >> "%s/memcalls"\n' "$BATS_TEST_TMPDIR" > "$GTM_ROOT/system/memory"
  chmod +x "$GTM_ROOT/system/memory"
  seed_two
  dec mark 3 done "ok"
  grep -q "^decision-upsert $TODAY 3 beta rival-intel Watch competitor X? yes done [0-9a-f]\{64\} ok$" "$BATS_TEST_TMPDIR/memcalls"
  grep -q "^decision-upsert $TODAY 1 acme community-signals .* open " "$BATS_TEST_TMPDIR/memcalls"
}
