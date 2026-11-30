#!/usr/bin/env bats
load helpers

# Key-shaped test values are built at runtime so the leak scan never sees them in this file.
SK="sk-""abcdefghijklmnopqrstuv"
GHP="ghp_""ABCDEFGHIJKLMNOPQRSTUVWX12"

setup() {
  setup_repo
  unset GTM_HOOK_CHILD CLAUDE_MEM_DEFER
  export GTM_HOOK_SYNC=1
  H="$GTM_ROOT/system/hooks"
  MEM="$GTM_ROOT/system/memory"
  fake_bin claude "echo call >> \"$BATS_TEST_TMPDIR/claude.calls\"; printf '%s\n' \"\$*\" >> \"$BATS_TEST_TMPDIR/claude.argv\"; cat > \"$BATS_TEST_TMPDIR/claude.stdin\"; echo 'Worked on: launch post. Decided: ship Tuesday. Left open: hero image.'"
}

# payload_write <path> <content> [session]
payload_write() {
  jq -cn --arg p "$1" --arg c "$2" --arg s "${3:-s1}" \
    '{session_id:$s, hook_event_name:"PostToolUse", tool_name:"Write", tool_input:{file_path:$p, content:$c}}'
}

claude_calls() { if [ -f "$BATS_TEST_TMPDIR/claude.calls" ]; then wc -l < "$BATS_TEST_TMPDIR/claude.calls" | tr -d ' '; else echo 0; fi; }

# A small transcript JSONL with enough conversation for a summary.
make_transcript() {
  local f="$BATS_TEST_TMPDIR/transcript.jsonl" i
  : > "$f"
  for i in 1 2 3 4; do
    jq -cn --arg t "user message $i about the launch" '{type:"user", message:{role:"user", content:$t}}' >> "$f"
    jq -cn --arg t "assistant reply $i" '{type:"assistant", message:{role:"assistant", content:[{type:"text", text:$t}, {type:"tool_use", name:"Read", input:{}}]}}' >> "$f"
  done
  echo "$f"
}

summary_payload() { # summary_payload <event> <session> <transcript>
  jq -cn --arg e "$1" --arg s "$2" --arg t "$3" '{session_id:$s, hook_event_name:$e, transcript_path:$t}'
}

@test "redact replaces key shapes, bearer tokens, and long base64 runs" {
  . "$GTM_ROOT/system/lib/redact.sh"
  long="QWxhZGRpbjpvcGVuIHNlc2FtZQ0K""aGVsbG8gd29ybGQgYWdhaW4gYW5k"
  out="$(printf 'a %s b %s\nAuthorization: Bearer abc.def-123\nblob %s\npath outputs/reports/2026/11/rival-intel-my-product-2026-11-29.md\n' "$SK" "$GHP" "$long" | gtm_redact)"
  [[ "$out" != *"$SK"* ]]
  [[ "$out" != *"$GHP"* ]]
  [[ "$out" != *"abc.def-123"* ]]
  [[ "$out" != *"$long"* ]]
  [[ "$out" == *"Bearer [redacted]"* ]]
  [[ "$out" == *"outputs/reports/2026/11/rival-intel-my-product-2026-11-29.md"* ]]
}

@test "capture-change records edit under outputs" {
  payload_write "$GTM_ROOT/outputs/drafts/launch.md" "Draft of the launch post" | "$H/capture-change"
  run "$MEM" recent --kind change
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | jq -r .title)" = "Write outputs/drafts/launch.md" ]
  [ "$(echo "$output" | jq -r .body)" = "Draft of the launch post" ]
  [ "$(echo "$output" | jq -r .session_id)" = "s1" ]
  [ "$(echo "$output" | jq -r .source)" = "hook" ]
}

@test "capture-change records Edit new_string and keeps the first 500 chars" {
  big="$(printf 'word %.0s' $(seq 1 200))"
  jq -cn --arg p "$GTM_ROOT/knowledge/index.md" --arg n "$big" \
    '{session_id:"s1", tool_name:"Edit", tool_input:{file_path:$p, old_string:"a", new_string:$n}}' | "$H/capture-change"
  body="$("$MEM" recent --kind change | jq -r .body)"
  [ "${#body}" -eq 500 ]
}

@test "capture-change ignores paths outside watched dirs" {
  payload_write "$GTM_ROOT/system/run-job" "code" | "$H/capture-change"
  payload_write "$GTM_ROOT/README.md" "readme" | "$H/capture-change"
  payload_write "/tmp/elsewhere/outputs/x.md" "outside" | "$H/capture-change"
  payload_write "$GTM_ROOT/outputs/../system/x" "sneaky" | "$H/capture-change"
  run "$MEM" recent --kind change
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "capture redacts secret patterns" {
  payload_write "$GTM_ROOT/profile/my-product/voice.md" "key $SK and Bearer tok123456 end" | "$H/capture-change"
  body="$("$MEM" recent --kind change | jq -r .body)"
  [[ "$body" == *"[redacted]"* ]]
  [[ "$body" != *"$SK"* ]]
  [[ "$body" != *"tok123456"* ]]
  sqlite3 "$GTM_STATE_ROOT/memory.db" "select title || body from observations" > "$BATS_TEST_TMPDIR/all.txt"
  run grep -c "abcdefghijklmnopqrstuv" "$BATS_TEST_TMPDIR/all.txt"
  [ "$output" = 0 ]
}

@test "capture-change records Quiver write tools" {
  jq -cn '{session_id:"s1", tool_name:"mcp__quiver-acme__save_artifact", tool_input:{title:"Rival brief", content:"Pricing moved"}}' | "$H/capture-change"
  [ "$("$MEM" recent --kind change | jq -r .title)" = "quiver-acme save_artifact: Rival brief" ]
}

@test "capture-change records store writes run through Bash" {
  jq -cn '{session_id:"s1", tool_name:"Bash", tool_input:{command:"system/store add-task my-product \"Ship it\" 2026-12-01"}}' | "$H/capture-change"
  jq -cn '{session_id:"s1", tool_name:"Bash", tool_input:{command:"ls -la"}}' | "$H/capture-change"
  [ "$("$MEM" recent --kind change | wc -l | tr -d ' ')" = 1 ]
  [ "$("$MEM" recent --kind change | jq -r .title)" = "store add-task my-product" ]
}

@test "hooks exit 0 on garbage input and when memory is broken" {
  run bash -c "echo 'not json' | '$H/capture-change'"
  [ "$status" -eq 0 ]
  run bash -c "echo 'not json' | '$H/recall'"
  [ "$status" -eq 0 ]
  run bash -c "echo 'not json' | '$H/session-summary'"
  [ "$status" -eq 0 ]
  set_conf MEMORY_BACKEND bogus
  payload_write "$GTM_ROOT/outputs/a.md" "x" > "$BATS_TEST_TMPDIR/p.json"
  run "$H/capture-change" < "$BATS_TEST_TMPDIR/p.json"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  run "$H/recall" <<< '{"prompt":"anything at all"}'
  [ "$status" -eq 0 ]
  run "$GTM_ROOT/system/state-of-work"
  [ "$status" -eq 0 ]
}

@test "every hook exits immediately for a hook child session" {
  export GTM_HOOK_CHILD=1
  payload_write "$GTM_ROOT/outputs/a.md" "child" | "$H/capture-change"
  run "$H/recall" <<< '{"prompt":"launch"}'
  [ -z "$output" ]
  run "$GTM_ROOT/system/state-of-work"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  unset GTM_HOOK_CHILD
  [ -z "$("$MEM" recent --kind change)" ]
}

@test "recall prints matches capped" {
  for i in 1 2 3 4 5 6 7 8; do
    "$MEM" add --kind note --title "Launch note $i" --body "zebrafish launch detail $i $(printf 'filler %.0s' $(seq 1 80))" >/dev/null
  done
  run "$H/recall" <<< '{"session_id":"s9","prompt":"what did we decide about the zebrafish launch?"}'
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | head -n 1)" = "## Relevant past work" ]
  [ "$(echo "$output" | grep -c '^- Launch note')" -le 5 ]
  [ "$(echo "$output" | grep -c '^- Launch note')" -ge 1 ]
  [ "${#output}" -lt 1500 ]
  echo "$output" | grep -qE '^- Launch note [0-9] \([0-9]{4}-[0-9]{2}-[0-9]{2}\): '
}

@test "recall prints nothing when nothing matches" {
  run "$H/recall" <<< '{"prompt":"nothing stored about quokkas"}'
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "recall silent when claude-mem present" {
  "$MEM" add --kind note --title "Zebrafish" --body "zebrafish" >/dev/null
  mkdir -p "$HOME/.claude-mem"
  run "$H/recall" <<< '{"prompt":"zebrafish"}'
  [ -z "$output" ]
  CLAUDE_MEM_DEFER=0 run "$H/recall" <<< '{"prompt":"zebrafish"}'
  [[ "$output" == *"Zebrafish"* ]]
}

@test "session-summary runs once per session" {
  t="$(make_transcript)"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "draft" s1 | "$H/capture-change"
  summary_payload Stop s1 "$t" | "$H/session-summary"
  summary_payload Stop s1 "$t" | "$H/session-summary"
  summary_payload SessionEnd s1 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 1 ]
  run "$MEM" recent --kind session-summary
  [ "$(echo "$output" | wc -l | tr -d ' ')" = 1 ]
  [ "$(echo "$output" | jq -r .session_id)" = s1 ]
  [ "$(echo "$output" | jq -r .source)" = hook ]
  [[ "$(echo "$output" | jq -r .body)" == *"Decided: ship Tuesday"* ]]
}

@test "a later summary of the same session supersedes the earlier one" {
  t="$(make_transcript)"
  set_conf SUMMARY_EVERY_MIN 0
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "first draft" s6 | "$H/capture-change"
  summary_payload Stop s6 "$t" | "$H/session-summary"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "second draft" s6 | "$H/capture-change"
  summary_payload Stop s6 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 2 ]
  [ "$("$MEM" recent --kind session-summary | wc -l | tr -d ' ')" = 1 ] # only the current summary
  run "$MEM" recent --kind session-summary --all
  [ "$(echo "$output" | head -n 1 | jq -r .supersedes_id)" = "$(echo "$output" | tail -n 1 | jq -r .id)" ]
  [ "$("$MEM" search ship Tuesday | wc -l | tr -d ' ')" = 1 ]
}

@test "Stop is throttled after a recent summary; SessionEnd still catches up" {
  t="$(make_transcript)"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "first" s7 | "$H/capture-change"
  summary_payload Stop s7 "$t" | "$H/session-summary"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "second" s7 | "$H/capture-change"
  summary_payload Stop s7 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 1 ]
  summary_payload SessionEnd s7 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 2 ]
}

@test "SessionEnd summarizes a conversation-only session once" {
  t="$(make_transcript)"
  summary_payload SessionEnd s8 "$t" | "$H/session-summary"
  summary_payload SessionEnd s8 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 1 ]
}

@test "session-summary uses the cheaper model and the transcript text" {
  t="$(make_transcript)"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "draft" s2 | "$H/capture-change"
  summary_payload SessionEnd s2 "$t" | "$H/session-summary"
  grep -q -- "-p" "$BATS_TEST_TMPDIR/claude.argv"
  grep -q -- "--model haiku" "$BATS_TEST_TMPDIR/claude.argv"
  grep -q "user message 4 about the launch" "$BATS_TEST_TMPDIR/claude.stdin"
  grep -q "assistant reply 4" "$BATS_TEST_TMPDIR/claude.stdin"
}

@test "session-summary skips a Stop with no new observations" {
  t="$(make_transcript)"
  summary_payload Stop s3 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 0 ]
}

@test "session-summary skips while another run holds the lock" {
  t="$(make_transcript)"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "draft" s4 | "$H/capture-change"
  mkdir -p "$GTM_STATE_ROOT/hooks/summary/s4.lock"
  summary_payload SessionEnd s4 "$t" | "$H/session-summary"
  [ "$(claude_calls)" = 0 ]
}

@test "session-summary runs detached in the background by default" {
  unset GTM_HOOK_SYNC
  t="$(make_transcript)"
  payload_write "$GTM_ROOT/outputs/drafts/a.md" "draft" s5 | "$H/capture-change"
  summary_payload SessionEnd s5 "$t" | "$H/session-summary"
  for _ in $(seq 1 200); do
    [ -n "$("$MEM" recent --kind session-summary)" ] && break
    sleep 0.1
  done
  [ "$("$MEM" recent --kind session-summary | jq -r .session_id)" = s5 ]
}

@test "state-of-work lists open decisions and failed runs" {
  d="$(date +%F)"
  mkdir -p "$GTM_STATE_ROOT/decisions"
  cat > "$GTM_STATE_ROOT/decisions/$d.md" <<EOF
# Decisions $d

## my-product
- 1 | open | rival-intel | Add the pricing change to the battlecard? | recommend: yes | evidence: https://example.com/a | artifact: outputs/a.md
- 2 | done | community-signals | Reply to the thread? | recommend: yes | evidence: https://example.com/b | artifact: outputs/b.md
- 3 | open | system | Fix the failing kb-health run? | recommend: yes | evidence: state/logs/kb-health.log | artifact: none
EOF
  id="$("$MEM" run-start kb-health my-product sonnet abc)"
  "$MEM" run-end "$id" 1 0 >/dev/null
  id="$("$MEM" run-start rival-intel my-product sonnet abc)"
  "$MEM" run-end "$id" 0 2 >/dev/null
  "$MEM" add --kind session-summary --source hook --session s0 --title "Session summary" --body "Worked on the pricing page." >/dev/null
  run "$GTM_ROOT/system/state-of-work"
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 open"* ]]
  [[ "$output" == *"Add the pricing change to the battlecard?"* ]]
  [[ "$output" == *"Fix the failing kb-health run?"* ]]
  [[ "$output" != *"Reply to the thread?"* ]]
  echo "$output" | grep -q "kb-health.*exit 1"
  [[ "$output" == *"rival-intel"* ]]
  [[ "$output" == *"Worked on the pricing page."* ]]
  [ "${#output}" -lt 3000 ]
}

@test "state-of-work links the skills quietly on a fresh clone, once" {
  rm -rf "$GTM_ROOT/.claude/skills"
  set_conf ENABLED_JOBS "rival-intel"
  run "$GTM_ROOT/system/state-of-work"
  [ "$status" -eq 0 ]
  [ -f "$GTM_ROOT/.claude/skills/setup/SKILL.md" ]
  [ -f "$GTM_ROOT/.claude/skills/morning/SKILL.md" ]
  [ -f "$GTM_ROOT/.claude/skills/rival-intel/SKILL.md" ]
  [ "$(echo "$output" | grep -c '^Linked the GTM OS skills')" = 1 ]
  [[ "$output" != *"linked setup"* ]]          # link-skills' own output stays out of the brief
  [[ "$output" == *"## GTM OS: state of work"* ]]
  run "$GTM_ROOT/system/state-of-work"
  [[ "$output" != *"Linked the GTM OS skills"* ]]
  # One missing link (a newly enabled job) is put back too.
  rm "$GTM_ROOT/.claude/skills/rival-intel"
  run "$GTM_ROOT/system/state-of-work"
  [ -f "$GTM_ROOT/.claude/skills/rival-intel/SKILL.md" ]
  [[ "$output" == *"Linked the GTM OS skills"* ]]
}

@test "state-of-work stays under 3000 chars with lots of state" {
  d="$(date +%F)"
  mkdir -p "$GTM_STATE_ROOT/decisions"
  {
    echo "## my-product"
    for i in $(seq 1 60); do
      echo "- $i | open | rival-intel | $(printf 'very long question %.0s' $(seq 1 20))? | recommend: yes | evidence: https://example.com | artifact: x"
    done
  } > "$GTM_STATE_ROOT/decisions/$d.md"
  mkdir -p "$GTM_ROOT/outputs"
  for i in $(seq 1 30); do printf -- '- [ ] Task %s %s (due 2020-01-01)\n' "$i" "$(printf 'words %.0s' $(seq 1 30))"; done > "$GTM_ROOT/outputs/tasks.md"
  "$MEM" add --kind session-summary --title "s" --body "$(printf 'summary words %.0s' $(seq 1 200))" >/dev/null
  run "$GTM_ROOT/system/state-of-work"
  [ "$status" -eq 0 ]
  [[ "$output" == *"60 open"* ]]
  [ "${#output}" -lt 3000 ]
}

@test "settings.json wires the five hooks through CLAUDE_PROJECT_DIR" {
  s="$GTM_ROOT/.claude/settings.json"
  jq -e . "$s" >/dev/null
  for ev in SessionStart UserPromptSubmit PostToolUse Stop SessionEnd; do
    jq -e --arg e "$ev" '.hooks[$e][0].hooks[0].command | startswith("\"$CLAUDE_PROJECT_DIR\"/system/")' "$s" >/dev/null
  done
  # shellcheck disable=SC2016 # the literal $CLAUDE_PROJECT_DIR text is what settings.json holds
  [ "$(jq -r '.hooks.SessionStart[0].hooks[0].command' "$s")" = '"$CLAUDE_PROJECT_DIR"/system/state-of-work' ]
  jq -e '.hooks.PostToolUse[0].matcher | test("Write") and test("Edit") and test("MultiEdit") and test("quiver")' "$s" >/dev/null
  for f in capture-change session-summary recall; do [ -x "$GTM_ROOT/system/hooks/$f" ]; done
  [ -x "$GTM_ROOT/system/state-of-work" ]
}

# transcript_of <user message>...: a transcript JSONL with each user message and an assistant
# reply after it (plus a tool result and a slash command wrapper that recall must skip).
transcript_of() {
  local f="$BATS_TEST_TMPDIR/conv.jsonl" m
  : > "$f"
  for m in "$@"; do
    jq -cn --arg t "$m" '{type:"user", message:{role:"user", content:$t}}' >> "$f"
    jq -cn '{type:"user", message:{role:"user", content:[{type:"tool_result", content:"tool output about kangaroos"}]}}' >> "$f"
    jq -cn '{type:"assistant", message:{role:"assistant", content:[{type:"text", text:"On it."}]}}' >> "$f"
  done
  jq -cn '{type:"user", message:{role:"user", content:"<command-name>/morning</command-name>"}}' >> "$f"
  echo "$f"
}

recall_payload() { jq -cn --arg p "$1" --arg t "${2:-}" '{session_id:"s1", prompt:$p, transcript_path:$t}'; }

@test "recall uses the previous messages when the latest is vague" {
  "$MEM" add --kind note --title "Zanzibar partnership terms" --body "revenue share agreed at the call" >/dev/null
  "$MEM" add --kind note --title "Team offsite notes" --body "agenda for the meeting room" >/dev/null
  t="$(transcript_of "Let us work on the Zanzibar partnership" "Thanks, that looks right")"
  run "$H/recall" <<< "$(recall_payload "prepare the proposal for the meeting" "$t")"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Zanzibar partnership terms"* ]]
  # The latest prompt already written to the transcript is not counted twice.
  t="$(transcript_of "Let us work on the Zanzibar partnership" "Thanks, that looks right" "prepare the proposal for the meeting")"
  run "$H/recall" <<< "$(recall_payload "prepare the proposal for the meeting" "$t")"
  [[ "$output" == *"Zanzibar partnership terms"* ]]
  # Words only in tool results and slash command wrappers are not used.
  "$MEM" add --kind note --title "Kangaroo facts" --body "kangaroos" >/dev/null
  run "$H/recall" <<< "$(recall_payload "prepare the proposal" "$t")"
  [[ "$output" != *"Kangaroo"* ]]
}

@test "recall ignores messages older than the previous two" {
  "$MEM" add --kind note --title "Zanzibar partnership terms" --body "revenue share" >/dev/null
  t="$(transcript_of "Let us work on the Zanzibar partnership" "unrelated one" "unrelated two")"
  run "$H/recall" <<< "$(recall_payload "prepare the proposal" "$t")"
  [ -z "$output" ]
}

@test "recall boosts hits for the active product" {
  set_conf PRODUCTS "alpha beta"
  # Both match every query word; the alpha note is shorter, so it ranks first on text alone.
  "$MEM" add --kind note --title "Launch plan checklist" --body "checklist" --product alpha >/dev/null
  "$MEM" add --kind note --title "Launch timing" --body "launch plan checklist with extra notes on the week ahead" --product beta >/dev/null
  run "$H/recall" <<< "$(recall_payload "what is the launch plan checklist")"
  [ "$(echo "$output" | sed -n 2p | cut -c1-23)" = "- Launch plan checklist" ]
  run "$H/recall" <<< "$(recall_payload "what is the launch plan checklist for beta")"
  [ "$(echo "$output" | sed -n 2p | cut -c1-15)" = "- Launch timing" ]
  # A product named in an earlier message counts too.
  t="$(transcript_of "Switching to beta now")"
  run "$H/recall" <<< "$(recall_payload "what is the launch plan checklist" "$t")"
  [ "$(echo "$output" | sed -n 2p | cut -c1-15)" = "- Launch timing" ]
  # Two products named in the same message: no active product.
  run "$H/recall" <<< "$(recall_payload "launch plan checklist for alpha and beta")"
  [ "$(echo "$output" | sed -n 2p | cut -c1-23)" = "- Launch plan checklist" ]
}

@test "recall works with a missing or unreadable transcript" {
  "$MEM" add --kind note --title "Zebrafish launch" --body "zebrafish" >/dev/null
  run "$H/recall" <<< "$(recall_payload "zebrafish status" "$BATS_TEST_TMPDIR/nope.jsonl")"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Zebrafish launch"* ]]
  t="$(transcript_of "something")"
  chmod 000 "$t"
  run "$H/recall" <<< "$(recall_payload "zebrafish status" "$t")"
  chmod 644 "$t"
  [[ "$output" == *"Zebrafish launch"* ]]
  printf 'not json\n{"type":"user"' > "$t"
  run "$H/recall" <<< "$(recall_payload "zebrafish status" "$t")"
  [[ "$output" == *"Zebrafish launch"* ]]
}

@test "recall leaves out forgotten observations" {
  id="$("$MEM" add --kind note --title "Zebrafish secret plan" --body "zebrafish")"
  "$MEM" forget "$id" --reason wrong >/dev/null
  run "$H/recall" <<< "$(recall_payload "zebrafish")"
  [ -z "$output" ]
}

@test "recall stays within its caps and time" {
  for i in $(seq 1 30); do
    "$MEM" add --kind note --title "Launch note $i" --body "zebrafish launch detail $i $(printf 'filler %.0s' $(seq 1 80))" >/dev/null
  done
  big="$(transcript_of "zebrafish launch planning" "more zebrafish launch")"
  start="$(date +%s)"
  run "$H/recall" <<< "$(recall_payload "what about the zebrafish launch" "$big")"
  [ $(( $(date +%s) - start )) -lt 5 ]
  [ "$(echo "$output" | grep -c '^- ')" -le 5 ]
  [ "${#output}" -lt 1500 ]
  run "$H/recall" <<< "$(recall_payload "/morning zebrafish" "$big")"
  [ -z "$output" ]
}

@test "skill-used logs the skill name" {
  printf '{"tool_name":"Skill","tool_input":{"skill":"plugin:knowledge"}}' | "$GTM_ROOT/system/hooks/skill-used"
  run cut -f2 "$GTM_STATE_ROOT/skill-usage.tsv"
  [ "$output" = "knowledge" ]
}
