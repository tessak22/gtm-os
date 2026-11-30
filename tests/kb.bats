#!/usr/bin/env bats
# system/kb: knowledge base mechanics.
load helpers

setup() {
  setup_repo
  KB="$GTM_ROOT/system/kb"
}

note() { # note <path> <review_by>
  mkdir -p "$(dirname "$GTM_ROOT/knowledge/$1")"
  printf -- '---\nsource: a call\ndate: 2026-11-01\ntrust: reported\nreview_by: %s\n---\n# x\n' "$2" > "$GTM_ROOT/knowledge/$1"
}

@test "check passes on a fresh repo" {
  run "$KB" check
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"every note has a line"* ]]
}

@test "new writes front matter and an index line, and check stays clean" {
  run "$KB" new boiler-advice --about "what the plumber said about the boiler" --source "plumber visit" --trust verified
  [ "$status" -eq 0 ]
  [ "$output" = "knowledge/boiler-advice.md" ]
  f="$GTM_ROOT/knowledge/boiler-advice.md"
  grep -q '^source: plumber visit$' "$f"
  grep -q '^trust: verified$' "$f"
  grep -q '^review_by: [0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}$' "$f"
  grep -qF -- '- `boiler-advice.md`: what the plumber said about the boiler' "$GTM_ROOT/knowledge/index.md"
  run "$KB" list
  [[ "$output" == *"boiler-advice.md: what the plumber said"* ]]
  run "$KB" check
  [ "$status" -eq 0 ]
}

@test "new lines stay inside the Notes section, in order" {
  "$KB" new a-note --about "first" --source s >/dev/null
  "$KB" new b-note --about "second" --source s >/dev/null
  run awk '/^## /{ sect = $0 } /^- `[ab]-note.md`/ { print sect "|" $0 }' "$GTM_ROOT/knowledge/index.md"
  [ "${lines[0]}" = '## Notes|- `a-note.md`: first' ]
  [ "${lines[1]}" = '## Notes|- `b-note.md`: second' ]
}

@test "new requires about and source, and refuses bad or reserved paths" {
  run "$KB" new x --source s;               [ "$status" -eq 2 ]
  run "$KB" new x --about a;                [ "$status" -eq 2 ]
  run "$KB" new "Bad Name" --about a --source s; [ "$status" -eq 2 ]
  run "$KB" new inbox/x --about a --source s;    [ "$status" -eq 2 ]
  run "$KB" new ../x --about a --source s;       [ "$status" -eq 2 ]
  run "$KB" new x --about a --source s --trust maybe; [ "$status" -eq 2 ]
}

@test "new refuses to overwrite a note" {
  "$KB" new dup --about a --source s >/dev/null
  run "$KB" new dup --about a --source s
  [ "$status" -eq 2 ]
  [[ "$output" == *"already exists"* ]]
}

@test "decision notes get front matter but no index line" {
  run "$KB" new decisions/2026-12-01-pricing --about "pricing call" --source "team meeting"
  [ "$status" -eq 0 ]
  ! grep -q 'decisions/' <(awk '/^## Notes/{on=1;next} /^## /{on=0} on' "$GTM_ROOT/knowledge/index.md")
  run "$KB" check
  [ "$status" -eq 0 ]
}

@test "check flags missing front matter, past review, bad trust, missing lines, and broken links" {
  printf '# no front matter\nSee [x](missing.md).\n' > "$GTM_ROOT/knowledge/loose.md"
  note old.md 2020-01-01
  sed -i.bak 's/^trust: reported/trust: maybe/' "$GTM_ROOT/knowledge/old.md"
  run "$KB" check
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"FRONT MATTER loose.md missing: source date trust review_by"* ]]
  [[ "$output" == *"PAST old.md (review_by 2020-01-01)"* ]]
  [[ "$output" == *"BAD TRUST old.md: maybe"* ]]
  [[ "$output" == *"NO LINE loose.md"* ]]
  [[ "$output" == *"BROKEN LINK loose.md -> missing.md"* ]]
}

@test "due lists notes coming up for review" {
  note soon.md "$(date -v+5d +%F 2>/dev/null || date -d '+5 days' +%F)"
  note later.md 2099-01-01
  run "$KB" due --days 14
  [[ "$output" == *"soon.md"* ]]
  [[ "$output" != *"later.md"* ]]
}
