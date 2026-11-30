#!/usr/bin/env bats
load helpers

setup() {
  setup_repo
  MEM="$GTM_ROOT/system/memory"
  DB="$GTM_STATE_ROOT/memory.db"
}

@test "init creates schema on first use" {
  [ ! -f "$DB" ]
  run "$MEM" recent
  [ "$status" -eq 0 ]
  [ -f "$DB" ]
  tables="$(sqlite3 "$DB" "select group_concat(name, ' ') from (select name from sqlite_master where type='table' and name in ('observations','observations_fts','seen','runs','decisions') order by name)")"
  if mem_fts; then
    [ "$tables" = "decisions observations observations_fts runs seen" ]
  else
    [ "$tables" = "decisions observations runs seen" ]
  fi
  [ "$(sqlite3 "$DB" "select count(*) from sqlite_master where type = 'trigger'")" = "0" ]
}

@test "add prints the new id" {
  run "$MEM" add --kind note --title "first"
  [ "$status" -eq 0 ]
  [ "$output" = "1" ]
  run "$MEM" add --kind note --title "second"
  [ "$output" = "2" ]
}

@test "add requires kind and title" {
  run "$MEM" add --title "x"
  [ "$status" -eq 2 ]
  run "$MEM" add --kind note
  [ "$status" -eq 2 ]
}

@test "add then search finds by body word" {
  "$MEM" add --kind report --title "Weekly report" --body "pricing page changed for zebrafish" --product acme --job rival-intel --tags a,b >/dev/null
  "$MEM" add --kind note --title "unrelated" --body "nothing here" >/dev/null
  run "$MEM" search zebrafish
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | wc -l | tr -d ' ')" = "1" ]
  [ "$(echo "$output" | jq -r .title)" = "Weekly report" ]
  [ "$(echo "$output" | jq -r .kind)" = "report" ]
  [ "$(echo "$output" | jq -r .id)" = "1" ]
  echo "$output" | jq -e '.created_at and .snippet' >/dev/null
}

@test "search tolerates punctuation and fts syntax in the query" {
  "$MEM" add --kind note --title "launch post" --body "draft for the launch" >/dev/null
  run "$MEM" search 'launch" OR (NEAR -'
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | jq -r .title)" = "launch post" ]
  run "$MEM" search '""'
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "search respects limit" {
  for i in 1 2 3 4; do "$MEM" add --kind note --title "otter $i" >/dev/null; done
  run "$MEM" search otter --limit 2
  [ "$(echo "$output" | wc -l | tr -d ' ')" = "2" ]
  run "$MEM" search otter --limit abc
  [ "$status" -eq 2 ]
}

@test "seen false then true after mark-seen" {
  run "$MEM" seen community-signals acme "hn:123"
  [ "$status" -eq 1 ]
  "$MEM" mark-seen community-signals acme "hn:123"
  run "$MEM" seen community-signals acme "hn:123"
  [ "$status" -eq 0 ]
  run "$MEM" seen community-signals other "hn:123"
  [ "$status" -eq 1 ]
  "$MEM" mark-seen community-signals acme "hn:123"
  [ "$(sqlite3 "$DB" "select count(*) from seen")" = "1" ]
}

@test "mark-seen normalizes url" {
  "$MEM" mark-seen community-signals acme 'https://X.com/a/?utm_source=z'
  run "$MEM" seen community-signals acme 'https://x.com/a'
  [ "$status" -eq 0 ]
  run "$MEM" normalize-key 'HTTPS://Ex.COM/Path/?b=1&utm_medium=x&a=2#frag'
  [ "$output" = 'https://ex.com/Path?b=1&a=2#frag' ]
  run "$MEM" normalize-key 'https://ex.com/'
  [ "$output" = 'https://ex.com' ]
  run "$MEM" normalize-key 'reddit:t3_ABC'
  [ "$output" = 'reddit:t3_ABC' ]
}

@test "mark-seen links an observation" {
  id="$("$MEM" add --kind report --title r)"
  "$MEM" mark-seen j p k --observation "$id"
  [ "$(sqlite3 "$DB" "select observation_id from seen")" = "$id" ]
}

@test "recent filters by kind and limits" {
  "$MEM" add --kind note --title n1 >/dev/null
  "$MEM" add --kind report --title r1 >/dev/null
  "$MEM" add --kind report --title r2 >/dev/null
  run "$MEM" recent --kind report
  [ "$(echo "$output" | wc -l | tr -d ' ')" = "2" ]
  [ "$(echo "$output" | head -1 | jq -r .title)" = "r2" ]
  run "$MEM" recent --limit 1
  [ "$(echo "$output" | jq -r .title)" = "r2" ]
}

@test "run-start and run-end round trip" {
  id="$("$MEM" run-start rival-intel acme sonnet abc123)"
  [ "$id" = "1" ]
  "$MEM" run-end "$id" 0 3 state/runs/x.log
  row="$(sqlite3 -separator '|' "$DB" "select job, product, model, job_hash, exit_code, decision_count, log_path, started_at is not null, ended_at is not null from runs where id=1")"
  [ "$row" = "rival-intel|acme|sonnet|abc123|0|3|state/runs/x.log|1|1" ]
  run "$MEM" run-end "$id" notanumber 0 x
  [ "$status" -eq 2 ]
}

@test "decision-upsert inserts then updates" {
  "$MEM" decision-upsert 2026-11-29 1 acme rival-intel "Add to CRM?" yes open h1
  "$MEM" decision-upsert 2026-11-29 1 acme rival-intel "Add to CRM?" yes done h1 "added"
  row="$(sqlite3 -separator '|' "$DB" "select count(*), status, result, approved_at is not null from decisions")"
  [ "$row" = "1|done|added|1" ]
  run "$MEM" decision-upsert 2026-11-29 2 acme s q maybe open h2
  [ "$status" -eq 2 ]
}

@test "export prints every table as jsonl" {
  "$MEM" add --kind note --title n >/dev/null
  "$MEM" mark-seen j p k
  "$MEM" run-start j p m h >/dev/null
  "$MEM" decision-upsert 2026-11-29 1 p s q no open h
  run "$MEM" export
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | jq -r .table | sort -u | tr '\n' ' ')" = "decisions observations runs seen " ]
}

@test "none backend is a no-op" {
  set_conf MEMORY_BACKEND none
  run "$MEM" add --kind note --title x
  [ "$status" -eq 0 ]
  run "$MEM" mark-seen j p k
  [ "$status" -eq 0 ]
  run "$MEM" seen j p k
  [ "$status" -eq 1 ]
  run "$MEM" search x
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  [ ! -f "$DB" ]
}

@test "quotes in title are stored safely" {
  t="it's \"fine\"); DROP TABLE observations; --"
  id="$("$MEM" add --kind note --title "$t" --body "a'b" --tags "x'y")"
  [ "$(sqlite3 "$DB" "select title from observations where id=$id")" = "$t" ]
  [ "$(sqlite3 "$DB" "select body from observations where id=$id")" = "a'b" ]
  run "$MEM" search fine
  [ "$(echo "$output" | jq -r .title)" = "$t" ]
  "$MEM" mark-seen "j'" "p\"" "k'); --"
  run "$MEM" seen "j'" "p\"" "k'); --"
  [ "$status" -eq 0 ]
}

@test "multiline and unicode bodies round trip" {
  b="$(printf 'line one\nline two caf\303\251')"
  id="$("$MEM" add --kind note --title t --body "$b")"
  [ "$(sqlite3 "$DB" "select body from observations where id=$id")" = "$b" ]
}

@test "rejects bad trust and supersedes" {
  run "$MEM" add --kind note --title t --trust maybe
  [ "$status" -eq 2 ]
  run "$MEM" add --kind note --title t --supersedes x
  [ "$status" -eq 2 ]
  run "$MEM" add --kind note --title t --trust verified --supersedes 1
  [ "$status" -eq 0 ]
}

@test "postgres backend round trip" {
  [ -n "${GTM_TEST_PG_URL:-}" ] || skip "GTM_TEST_PG_URL not set"
  set_conf MEMORY_BACKEND postgres
  printf "SECRET_CMD='printf %%s \"\$GTM_TEST_PG_URL\"'\n" >> "$GTM_CONF"
  export GTM_TEST_PG_URL
  psql "$GTM_TEST_PG_URL" -X -q -c 'drop table if exists observation_history, forgotten, observations, seen, runs, decisions cascade' >/dev/null
  t="it's \"fine\""
  id="$("$MEM" add --kind note --title "$t" --body "zebrafish here")"
  run "$MEM" search zebrafish
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | jq -r .title)" = "$t" ]
  [ "$(echo "$output" | jq -r .id)" = "$id" ]
  run "$MEM" seen j p 'https://x.com/a'
  [ "$status" -eq 1 ]
  "$MEM" mark-seen j p 'https://X.com/a/?utm_source=z'
  run "$MEM" seen j p 'https://x.com/a'
  [ "$status" -eq 0 ]
  rid="$("$MEM" run-start j p m h)"
  "$MEM" run-end "$rid" 0 1 log
  "$MEM" decision-upsert 2026-11-29 1 p s q yes open h
  "$MEM" decision-upsert 2026-11-29 1 p s q yes done h ok
  run "$MEM" recent --kind note
  [ "$(echo "$output" | jq -r .title)" = "$t" ]
  run "$MEM" export
  [ "$(echo "$output" | jq -r .table | sort -u | tr '\n' ' ')" = "decisions observations runs seen " ]
}

# fts_ok: the full-text index matches the observations table (nothing to check without one).
fts_ok() {
  mem_fts || return 0
  sqlite3 "$DB" "insert into observations_fts(observations_fts, rank) values('integrity-check', 1);"
}

@test "update changes fields in place and keeps the old version" {
  id="$("$MEM" add --kind note --title "Pricing page" --body "old wombat body" --trust guess --tags a)"
  run "$MEM" update "$id" --title "Pricing page v2" --body "new numbat body" --reason "page changed"
  [ "$status" -eq 0 ]
  [ "$output" = "$id" ]
  row="$(sqlite3 -separator '|' "$DB" "select title, body, trust, tags from observations where id=$id")"
  [ "$row" = "Pricing page v2|new numbat body|guess|a" ]
  old="$(sqlite3 -separator '|' "$DB" "select title, body, trust, reason from observation_history where observation_id=$id")"
  [ "$old" = "Pricing page|old wombat body|guess|page changed" ]
  "$MEM" update "$id" --trust verified --tags "" --reason "confirmed"
  [ "$(sqlite3 -separator '|' "$DB" "select trust, tags is null from observations where id=$id")" = "verified|1" ]
  [ "$(sqlite3 "$DB" "select count(*) from observation_history")" = "2" ]
  [ "$(sqlite3 "$DB" "select count(*) from observations")" = "1" ]
}

@test "update keeps full-text search in step" {
  id="$("$MEM" add --kind note --title "Launch" --body "wombat details")"
  "$MEM" update "$id" --body "numbat details" --reason "renamed"
  run "$MEM" search wombat
  [ -z "$output" ]
  run "$MEM" search numbat
  [ "$(echo "$output" | jq -r .id)" = "$id" ]
  run "$MEM" search wombat --all
  [ -z "$output" ] # older versions are history, never searched
  fts_ok
}

@test "update validates its input" {
  id="$("$MEM" add --kind note --title t)"
  run "$MEM" update "$id" --title x
  [ "$status" -eq 2 ] # no reason
  run "$MEM" update "$id" --reason r
  [ "$status" -eq 2 ] # nothing to change
  run "$MEM" update "$id" --title "" --reason r
  [ "$status" -eq 2 ]
  run "$MEM" update "$id" --trust maybe --reason r
  [ "$status" -eq 2 ]
  run "$MEM" update abc --title x --reason r
  [ "$status" -eq 2 ]
  run "$MEM" update 999 --title x --reason r
  [ "$status" -eq 1 ]
  [ "$(sqlite3 "$DB" "select count(*) from observation_history")" = "0" ]
}

@test "history shows the chain newest first with reasons" {
  id="$("$MEM" add --kind note --title A --trust guess)"
  "$MEM" update "$id" --title B --reason "renamed it" >/dev/null
  "$MEM" update "$id" --trust verified --reason "checked" >/dev/null
  run "$MEM" history "$id"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | sed -n 1p)" = "#$id now: \"B\" (since $(date -u +%F), trust verified)" ]
  [ "$(echo "$output" | sed -n 2p)" = "- was trust \"guess\" until $(date -u +%F), reason: checked" ]
  [ "$(echo "$output" | sed -n 3p)" = "- was title \"A\" until $(date -u +%F), reason: renamed it" ]
  run "$MEM" history 999
  [ "$status" -eq 1 ]
}

@test "forget hides from search and recent but keeps a tombstone" {
  keep="$("$MEM" add --kind note --title "keep" --body "quokka one")"
  id="$("$MEM" add --kind note --title "drop" --body "quokka two")"
  run "$MEM" forget "$id"
  [ "$status" -eq 2 ] # needs a reason
  run "$MEM" forget "$id" --reason "wrong person"
  [ "$status" -eq 0 ]
  [ "$output" = "$id" ]
  [ "$("$MEM" search quokka | jq -r .id)" = "$keep" ]
  [ "$("$MEM" recent | jq -r .id)" = "$keep" ]
  [ "$("$MEM" search quokka --all | wc -l | tr -d ' ')" = "2" ]
  [ "$("$MEM" recent --all | wc -l | tr -d ' ')" = "2" ]
  [ "$(sqlite3 -separator '|' "$DB" "select reason, hard from forgotten where observation_id=$id")" = "wrong person|0" ]
  [ "$(sqlite3 "$DB" "select title from observations where id=$id")" = "drop" ]
  "$MEM" history "$id" | grep -qx -- "- forgotten $(date -u +%F), reason: wrong person (hidden from search, recent, and recall)"
  run "$MEM" forget "$id" --reason again
  [ "$status" -eq 1 ]
  run "$MEM" update "$id" --title x --reason r
  [ "$status" -eq 1 ]
}

@test "recent hides superseded versions unless --all" {
  a="$("$MEM" add --kind session-summary --title "summary one")"
  "$MEM" add --kind session-summary --title "summary two" --supersedes "$a" >/dev/null
  [ "$("$MEM" recent --kind session-summary | jq -r .title)" = "summary two" ]
  [ "$("$MEM" recent --kind session-summary --all | wc -l | tr -d ' ')" = "2" ]
}

@test "forget --hard deletes the row, its history, and its index entry" {
  id="$("$MEM" add --kind note --title "oops" --body "platypus-secret-value")"
  "$MEM" update "$id" --body "platypus still" --reason "trimmed" >/dev/null
  other="$("$MEM" add --kind note --title "later" --supersedes "$id")"
  "$MEM" mark-seen j p k --observation "$id"
  run "$MEM" forget --hard "$id" --reason "pasted a secret"
  [ "$status" -eq 0 ]
  [ "$output" = "$id" ]
  [ "$(sqlite3 "$DB" "select count(*) from observations where id=$id")" = "0" ]
  [ "$(sqlite3 "$DB" "select count(*) from observation_history")" = "0" ]
  if mem_fts; then
    [ "$(sqlite3 "$DB" "select count(*) from observations_fts_docsize where id=$id")" = "0" ]
    [ "$(sqlite3 "$DB" "select count(*) from observations_fts where observations_fts match 'platypus'")" = "0" ]
  fi
  [ "$(sqlite3 "$DB" "select supersedes_id is null from observations where id=$other")" = "1" ]
  [ "$(sqlite3 "$DB" "select observation_id is null from seen")" = "1" ]
  [ "$(sqlite3 -separator '|' "$DB" "select reason, hard from forgotten where observation_id=$id")" = "pasted a secret|1" ]
  ! grep -q "platypus-secret-value" "$DB" "$DB-wal" 2>/dev/null
  fts_ok
  run "$MEM" history "$id"
  [ "$output" = "#$id was deleted for good on $(date -u +%F), reason: pasted a secret" ]
  run "$MEM" forget --hard "$id"
  [ "$status" -eq 1 ]
  run "$MEM" forget --hard 999
  [ "$status" -eq 1 ]
}

@test "forget --hard works on a forgotten observation" {
  id="$("$MEM" add --kind note --title x)"
  "$MEM" forget "$id" --reason "first" >/dev/null
  run "$MEM" forget --hard "$id"
  [ "$status" -eq 0 ]
  [ "$(sqlite3 -separator '|' "$DB" "select reason, hard from forgotten")" = "first|1" ]
}

@test "update, forget, and history are safe with quotes and semicolons" {
  t="it's \"fine\"); DROP TABLE observations; --"
  id="$("$MEM" add --kind note --title start)"
  "$MEM" update "$id" --title "$t" --body "a'b; DELETE FROM seen;" --tags "x'y" --reason "r'; DROP TABLE forgotten; --" >/dev/null
  [ "$(sqlite3 "$DB" "select title from observations where id=$id")" = "$t" ]
  [ "$(sqlite3 "$DB" "select body from observations where id=$id")" = "a'b; DELETE FROM seen;" ]
  [ "$(sqlite3 "$DB" "select reason from observation_history")" = "r'; DROP TABLE forgotten; --" ]
  "$MEM" history "$id" | grep -qF "reason: r'; DROP TABLE forgotten; --"
  "$MEM" forget "$id" --reason "q\"; DROP TABLE observations; --" >/dev/null
  [ "$(sqlite3 "$DB" "select reason from forgotten")" = "q\"; DROP TABLE observations; --" ]
  [ "$(sqlite3 "$DB" "select count(*) from observations")" = "1" ]
  fts_ok
}

@test "an existing database gains the new tables with no data loss" {
  # A database from before update and forget: the schema without the two new tables.
  sed '/^-- Older versions of an observation/,/^);$/d; /^-- Tombstones from/,/^);$/d; /observation_history_obs/d' \
    "$GTM_ROOT/system/memory.d/schema.sql" > "$BATS_TEST_TMPDIR/old.sql"
  ! grep -q 'forgotten\|observation_history' "$BATS_TEST_TMPDIR/old.sql"
  sqlite3 "$DB" < "$BATS_TEST_TMPDIR/old.sql"
  sqlite3 "$DB" "insert into observations (kind, title, body) values ('note', 'legacy', 'wallaby');
                 insert into seen (job, product, item_key, observation_id) values ('j', 'p', 'k', 1);"
  run "$MEM" search wallaby
  [ "$(echo "$output" | jq -r .title)" = "legacy" ]
  [ "$(sqlite3 "$DB" "select count(*) from sqlite_master where name in ('observation_history', 'forgotten')")" = "2" ]
  "$MEM" update 1 --title "legacy v2" --reason migrated >/dev/null
  [ "$(sqlite3 -separator '|' "$DB" "select title, body from observations")" = "legacy v2|wallaby" ]
  [ "$(sqlite3 "$DB" "select count(*) from seen")" = "1" ]
  # Running it again changes nothing.
  "$MEM" recent >/dev/null
  [ "$(sqlite3 "$DB" "select count(*) from observation_history")" = "1" ]
}

@test "search --scored adds rank, product, and text" {
  "$MEM" add --kind note --title "Kiwi plan" --body "Kiwi details" --product acme >/dev/null
  run "$MEM" search kiwi --scored
  [ "$status" -eq 0 ]
  echo "$output" | jq -e '.rank > 0 and .product == "acme" and (.text | contains("kiwi details"))' >/dev/null
}

# --- sqlite3 without FTS5 ---------------------------------------------------------------------

@test "fallback search ranks title matches first, ignores case, keeps current versions only" {
  export GTM_SQLITE_NO_FTS=1
  t="$("$MEM" add --kind note --title "Wombat Pricing" --body "notes from the call")"
  b="$("$MEM" add --kind note --title "Weekly notes" --body "the WOMBAT pricing page moved")"
  d="$("$MEM" add --kind note --title "Misc" --body "pricing only")"
  c="$("$MEM" add --kind note --title "Pricing call" --body "agenda")"
  run "$MEM" search wombat PRICING
  [ "$status" -eq 0 ]
  # Both words in the title, then one title word (newest first on a tie) and both body words, then one body word.
  [ "$(echo "$output" | jq -r .id | tr '\n' ' ')" = "$t $c $b $d " ]
  [ "$(echo "$output" | head -1 | jq -c 'keys')" = '["created_at","id","kind","snippet","title"]' ]
  [ "$(echo "$output" | sed -n 3p | jq -r .snippet)" = "the WOMBAT pricing page moved" ]
  run "$MEM" search wombat pricing --limit 1
  [ "$(echo "$output" | jq -r .id)" = "$t" ]
  "$MEM" forget "$b" --reason wrong >/dev/null
  "$MEM" add --kind note --title "Misc v2" --body "nothing" --supersedes "$d" >/dev/null
  [ "$("$MEM" search wombat pricing | jq -r .id | tr '\n' ' ')" = "$t $c " ]
  [ "$("$MEM" search wombat pricing --all | wc -l | tr -d ' ')" = "4" ]
  run "$MEM" search wombat pricing --scored
  [ "$(echo "$output" | head -1 | jq -c 'keys')" = '["created_at","id","kind","product","rank","snippet","text","title"]' ]
  [ "$(echo "$output" | head -1 | jq -r '.rank > 0 and .id == '"$t")" = true ]
  [ "$(echo "$output" | wc -l | tr -d ' ')" = "2" ]
}

@test "fallback search snippet shows the text around the match" {
  export GTM_SQLITE_NO_FTS=1
  "$MEM" add --kind note --title "Long" --body "$(printf 'filler %.0s' $(seq 1 30))the aardvark clause $(printf 'tail %.0s' $(seq 1 30))" >/dev/null
  s="$("$MEM" search aardvark | jq -r .snippet)"
  [[ "$s" == ...*"the aardvark clause"*... ]]
  [ "${#s}" -le 126 ]
}

@test "a database made without FTS5 gains the index later and finds older rows" {
  sqlite_has_fts5 || skip "this sqlite3 has no FTS5"
  old="$(GTM_SQLITE_NO_FTS=1 "$MEM" add --kind note --title "Old note" --body "capybara facts")"
  [ "$(sqlite3 "$DB" "select count(*) from sqlite_master where name = 'observations_fts'")" = "0" ]
  # FTS5 shows up (say, Homebrew sqlite first on PATH): the index is made and rebuilt.
  [ "$(GTM_SQLITE_NO_FTS=0 "$MEM" search capybara | jq -r .id)" = "$old" ]
  [ "$(sqlite3 "$DB" "select count(*) from sqlite_master where name = 'observations_fts'")" = "1" ]
  GTM_SQLITE_NO_FTS=0 fts_ok
  # Writes without FTS5 after that mark the index stale; the next run with FTS5 catches up.
  new="$(GTM_SQLITE_NO_FTS=1 "$MEM" add --kind note --title "New note" --body "capybara zorilla")"
  GTM_SQLITE_NO_FTS=1 "$MEM" update "$old" --body "agouti facts" --reason renamed >/dev/null
  [ "$(sqlite3 "$DB" "select value from memory_meta where key = 'fts_stale'")" = "1" ]
  [ "$(GTM_SQLITE_NO_FTS=0 "$MEM" search capybara | jq -r .id)" = "$new" ]
  [ "$(GTM_SQLITE_NO_FTS=0 "$MEM" search agouti | jq -r .id)" = "$old" ]
  [ "$(sqlite3 "$DB" "select count(*) from memory_meta where key = 'fts_stale'")" = "0" ]
  GTM_SQLITE_NO_FTS=0 fts_ok
  # A hard delete without FTS5 drops the index, so the deleted text is not left behind in it.
  GTM_SQLITE_NO_FTS=1 "$MEM" forget --hard "$new" >/dev/null
  [ "$(sqlite3 "$DB" "select count(*) from sqlite_master where name like 'observations_fts%'")" = "0" ]
  [ "$(sqlite3 "$DB" "pragma integrity_check")" = "ok" ]
  [ -z "$(GTM_SQLITE_NO_FTS=0 "$MEM" search zorilla)" ]
  [ "$(GTM_SQLITE_NO_FTS=0 "$MEM" search agouti | jq -r .id)" = "$old" ]
  GTM_SQLITE_NO_FTS=0 fts_ok
}

@test "a database with the old index triggers keeps working without FTS5" {
  sqlite_has_fts5 || skip "this sqlite3 has no FTS5"
  # The schema before this change: the index kept in step by triggers, no memory_meta.
  sqlite3 "$DB" < "$GTM_ROOT/system/memory.d/schema.sql"
  sqlite3 "$DB" "drop table memory_meta;
    create virtual table observations_fts using fts5(title, body, tags, content = 'observations', content_rowid = 'id');
    create trigger observations_ai after insert on observations begin
      insert into observations_fts(rowid, title, body, tags) values (new.id, new.title, new.body, new.tags); end;
    create trigger observations_ad after delete on observations begin
      insert into observations_fts(observations_fts, rowid, title, body, tags) values ('delete', old.id, old.title, old.body, old.tags); end;
    create trigger observations_au after update on observations begin
      insert into observations_fts(observations_fts, rowid, title, body, tags) values ('delete', old.id, old.title, old.body, old.tags);
      insert into observations_fts(rowid, title, body, tags) values (new.id, new.title, new.body, new.tags); end;
    insert into observations (kind, title, body) values ('note', 'legacy', 'wallaby');"
  # A sqlite3 without FTS5 could not run those triggers, so they are dropped on first use.
  id="$(GTM_SQLITE_NO_FTS=1 "$MEM" add --kind note --title "added later" --body "quoll")"
  [ "$(sqlite3 "$DB" "select count(*) from sqlite_master where type = 'trigger'")" = "0" ]
  [ "$(GTM_SQLITE_NO_FTS=1 "$MEM" search wallaby | jq -r .title)" = "legacy" ]
  [ "$(GTM_SQLITE_NO_FTS=1 "$MEM" search quoll | jq -r .id)" = "$id" ]
  # Back on a sqlite3 with FTS5, both rows are in the index.
  [ "$(GTM_SQLITE_NO_FTS=0 "$MEM" search quoll | jq -r .id)" = "$id" ]
  [ "$(GTM_SQLITE_NO_FTS=0 "$MEM" search wallaby | jq -r .title)" = "legacy" ]
  [ "$(sqlite3 "$DB" "select count(*) from observations")" = "2" ]
  GTM_SQLITE_NO_FTS=0 fts_ok
}

# A memory folder for prefs-check tests: note <file> <name> <description> [trust]
note() {
  printf -- '---\nname: %s\ndescription: %s\ntype: feedback\n%s---\n\nBody.\n' "$2" "$3" "${4:+trust: $4
}" > "$GTM_ROOT/memory/$1"
}

@test "prefs-check is clean for an indexed, distinct set" {
  rm -f "$GTM_ROOT"/memory/*.md
  note concise.md "Concise output" "Keep replies short"
  note dashes.md "No em dashes" "Use commas or periods in their place"
  printf '# Memory index\n\n- [Concise output](concise.md) - Keep replies short\n- [No em dashes](dashes.md) - Use commas\n' > "$GTM_ROOT/memory/MEMORY.md"
  run "$MEM" prefs-check
  [ "$status" -eq 0 ]
  [[ "$output" == ok:* ]]
}

@test "prefs-check lists unindexed, missing, tentative, and duplicate notes" {
  rm -f "$GTM_ROOT"/memory/*.md
  note concise.md "Concise output" "Keep replies short and lead with the answer"
  note short-replies.md "Short replies" "Keep replies short, lead with the answer, skip recaps"
  note sam.md "Sam owns pricing" "Sam on the sales team owns pricing questions" tentative
  note orphan.md "Orphan rule" "Nobody indexed this one"
  printf '# Memory index\n\n- [Concise output](concise.md) - x\n- [Short replies](short-replies.md) - x\n- [Sam](sam.md) - x\n- [Gone](gone.md) - x\n- [Site](https://example.com) - external\n' > "$GTM_ROOT/memory/MEMORY.md"
  run "$MEM" prefs-check
  [ "$status" -eq 1 ]
  echo "$output" | grep -qx "INDEX POINTS AT MISSING memory/gone.md"
  echo "$output" | grep -qx "NOT IN INDEX memory/orphan.md"
  echo "$output" | grep -qx "TENTATIVE memory/sam.md: Sam on the sales team owns pricing questions"
  echo "$output" | grep -qx "LIKELY DUPLICATE memory/concise.md memory/short-replies.md: shared words keep replie short lead answer"
  [ "$(echo "$output" | grep -c 'LIKELY DUPLICATE')" = "1" ]
  [ "$(echo "$output" | grep -c 'example.com')" = "0" ]
}

@test "prefs-check runs with the none backend" {
  set_conf MEMORY_BACKEND none
  run "$MEM" prefs-check
  [ "$status" -eq 0 ]
}

@test "postgres backend update, forget, and history" {
  [ -n "${GTM_TEST_PG_URL:-}" ] || skip "GTM_TEST_PG_URL not set"
  set_conf MEMORY_BACKEND postgres
  printf "SECRET_CMD='printf %%s \"\$GTM_TEST_PG_URL\"'\n" >> "$GTM_CONF"
  export GTM_TEST_PG_URL
  psql "$GTM_TEST_PG_URL" -X -q -c 'drop table if exists observation_history, forgotten, observations, seen, runs, decisions cascade' >/dev/null
  id="$("$MEM" add --kind note --title A --body "wombat here" --trust guess --product acme)"
  t="it's \"fine\"); DROP TABLE observations; --"
  [ "$("$MEM" update "$id" --title "$t" --body "numbat here" --reason "r'; --")" = "$id" ]
  "$MEM" update "$id" --trust verified --reason checked >/dev/null
  [ -z "$("$MEM" search wombat)" ]
  [ "$("$MEM" search numbat | jq -r .title)" = "$t" ]
  "$MEM" search numbat --scored | jq -e '.rank > 0 and .product == "acme"' >/dev/null
  run "$MEM" history "$id"
  [ "$(echo "$output" | sed -n 2p)" = "  body: numbat here" ]
  [ "$(echo "$output" | sed -n 3p)" = "- was trust \"guess\" until $(date -u +%F), reason: checked" ]
  [ "$(echo "$output" | sed -n 4p)" = "- was title \"A\", body \"wombat here\" until $(date -u +%F), reason: r'; --" ]
  run "$MEM" update 999 --title x --reason r
  [ "$status" -eq 1 ]
  keep="$("$MEM" add --kind note --title keep --body numbat)"
  [ "$("$MEM" forget "$id" --reason wrong)" = "$id" ]
  [ "$("$MEM" search numbat | jq -r .id)" = "$keep" ]
  [ "$("$MEM" recent | jq -r .id)" = "$keep" ]
  [ "$("$MEM" search numbat --all | wc -l | tr -d ' ')" = "2" ]
  run "$MEM" forget "$id" --reason again
  [ "$status" -eq 1 ]
  "$MEM" mark-seen j p k --observation "$id"
  [ "$("$MEM" forget --hard "$id")" = "$id" ]
  [ "$(psql "$GTM_TEST_PG_URL" -X -At -c "select count(*) from observations where id=$id")" = "0" ]
  [ "$(psql "$GTM_TEST_PG_URL" -X -At -c "select count(*) from observation_history")" = "0" ]
  [ "$(psql "$GTM_TEST_PG_URL" -X -At -c "select reason || '|' || hard from forgotten")" = "wrong|true" ]
  run "$MEM" history "$id"
  [ "$output" = "#$id was deleted for good on $(date -u +%F), reason: wrong" ]
  run "$MEM" forget --hard "$id"
  [ "$status" -eq 1 ]
}
