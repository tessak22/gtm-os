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
  [ "$tables" = "decisions observations observations_fts runs seen" ]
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
  [ "$(echo "$output" | jq -r .table | sort | tr '\n' ' ')" = "decisions observations runs seen " ]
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
  psql "$GTM_TEST_PG_URL" -X -q -c 'drop table if exists observations, seen, runs, decisions cascade' >/dev/null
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
