#!/usr/bin/env bats
load helpers

# A fully configured fixture: profile filled in, secrets resolve, schedules and skill links
# installed, every tool on PATH (claude and gh are fakes).
setup() {
  setup_repo
  DOC="$GTM_ROOT/system/doctor"
  set_conf ENABLED_JOBS "rival-intel weekly-report"
  set_conf SECRET_CMD 'echo fake-value'
  fill_profile my-product
  # shellcheck disable=SC2016 # the fake's script text is single-quoted on purpose
  fake_bin claude 'if [ "$1 $2" = "mcp list" ]; then cat "$HOME/mcp-list.txt" 2>/dev/null; fi; exit 0'
  fake_bin gh 'exit 0'
  fake_schedule
  link_skills
}

fill_profile() {
  local f
  mkdir -p "$GTM_ROOT/profile/$1"
  for f in product audience voice competitors sources; do
    printf '# %s\n\nFilled in.\n' "$f" > "$GTM_ROOT/profile/$1/$f.md"
  done
}

# A stand-in system/schedule whose list prints every enabled job as installed.
# The real one (if present) is kept as schedule.real for link-skills.
fake_schedule() {
  if [ -f "$GTM_ROOT/system/schedule" ] && ! grep -q 'stand-in' "$GTM_ROOT/system/schedule"; then
    mv "$GTM_ROOT/system/schedule" "$GTM_ROOT/system/schedule.real"
  fi
  cat > "$GTM_ROOT/system/schedule" <<'EOF'
#!/usr/bin/env bash
# stand-in
. "$GTM_ROOT/system/lib/config.sh"; gtm_load_conf
[ "$1" = list ] || exit 0
for j in $ENABLED_JOBS; do echo "dev.gtm-os.$j  installed"; done
EOF
  chmod +x "$GTM_ROOT/system/schedule"
}

# The real link-skills when it is there; otherwise links by folder name.
link_skills() {
  local d j
  if [ -x "$GTM_ROOT/system/schedule.real" ]; then
    "$GTM_ROOT/system/schedule.real" link-skills >/dev/null
    return
  fi
  mkdir -p "$GTM_ROOT/.claude/skills"
  for d in "$GTM_ROOT"/skills/*/; do
    [ -f "$d/SKILL.md" ] || continue
    ln -sfn "../../skills/$(basename "$d")" "$GTM_ROOT/.claude/skills/$(basename "$d")"
  done
  for j in "$GTM_ROOT"/jobs/*/; do
    [ -f "$j/SKILL.md" ] || continue
    ln -sfn "../../jobs/$(basename "$j")" "$GTM_ROOT/.claude/skills/$(basename "$j")"
  done
}

# PATH with every command we have except the named ones.
path_without() {
  local dir f name keep="$BATS_TEST_TMPDIR/pathless"
  mkdir -p "$keep"
  IFS=: read -r -a dirs <<< "$PATH"
  for dir in "${dirs[@]}"; do
    [ -d "$dir" ] || continue
    for f in "$dir"/*; do
      name="$(basename "$f")"
      [ -x "$f" ] && [ ! -d "$f" ] || continue
      case " $* " in *" $name "*) continue ;; esac
      [ -e "$keep/$name" ] || ln -s "$f" "$keep/$name"
    done
  done
  echo "$keep"
}

@test "all ok on configured fixture" {
  run "$DOC"
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | grep -c '^fix')" = 0 ]
  echo "$output" | grep -q '^ok .*jq'
  echo "$output" | grep -q '^ok .*os.conf'
  echo "$output" | grep -q '^ok .*my-product'
  echo "$output" | grep -q '^ok .*memory'
  echo "$output" | grep -q '^ok .*schedule'
  echo "$output" | grep -q '^ok .*skill links'
}

@test "missing jq is a fix with install hint" {
  PATH="$(path_without jq)" run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix .*jq' | grep -qiE 'install jq: (brew|sudo apt-get) install jq'
}

@test "missing sqlite3 on Linux names the sqlite3 package" {
  fake_bin uname 'echo Linux'
  PATH="$(path_without sqlite3)" run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix .*sqlite3' | grep -q 'sudo apt-get install sqlite3$'
}

@test "missing gh is only a warning" {
  rm -f "$BATS_TEST_TMPDIR/bin/gh"
  PATH="$(path_without gh)" run "$DOC"
  [ "$status" -eq 0 ]
  echo "$output" | grep -qE '^warn .*gh'
}

@test "invalid os.conf is a fix and stops early" {
  set_conf QUIVER maybe
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -qE '^fix .*os.conf.*QUIVER'
}

@test "missing profile file is a fix naming the file" {
  rm "$GTM_ROOT/profile/my-product/voice.md"
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix ' | grep -q 'profile/my-product/voice.md'
}

@test "heavy schedule warns" {
  set_conf PRODUCTS "my-product second third"
  fill_profile second
  fill_profile third
  set_conf ENABLED_JOBS "rival-intel community-signals competitor-watch"
  fake_schedule
  link_skills
  run "$DOC"
  echo "$output" | grep -E '^warn ' | grep -q 'may use a lot of your Claude plan'
}

@test "light schedule does not warn" {
  run "$DOC"
  [ "$(echo "$output" | grep -c 'lot of your Claude plan')" = 0 ]
}

@test "quiver token missing is a fix with signup and secret steps" {
  set_conf QUIVER_my_product hosted
  set_conf QUIVER_URL_my_product "https://acme.quivergtm.dev"
  set_conf SECRET_CMD ""
  fake_bin uname 'echo Darwin'
  fake_bin security 'exit 44'
  run "$DOC"
  [ "$status" -eq 1 ]
  line="$(echo "$output" | grep -E '^fix .*Quiver API key')"
  [[ "$line" == *"quivergtm.dev"* ]]
  [[ "$line" == *"system/secret set quiver-my-product"* ]]
  [[ "$line" == *"macOS Keychain"* ]]
}

@test "off macOS with no SECRET_CMD, the secret hint says to set SECRET_CMD" {
  set_conf QUIVER_my_product hosted
  set_conf QUIVER_URL_my_product "https://acme.quivergtm.dev"
  set_conf SECRET_CMD ""
  fake_bin uname 'echo Linux'
  fake_bin security 'printf should-not-be-used'
  run "$DOC"
  [ "$status" -eq 1 ]
  line="$(echo "$output" | grep -E '^fix .*Quiver API key')"
  [[ "$line" == *"set SECRET_CMD in os.conf"* ]]
  [[ "$line" == *"docs/setup.md#secrets"* ]]
  [[ "$line" != *"Keychain"* ]]
}

@test "quiver MCP server not registered is a warning" {
  set_conf QUIVER_my_product hosted
  set_conf QUIVER_URL_my_product "https://acme.quivergtm.dev"
  export GTM_QUIVER_CURL="$REPO_SRC/tests/fixtures/quiver-mock.sh"
  run "$DOC"
  echo "$output" | grep -E '^warn ' | grep -q 'quiver-my-product'
  echo "quiver-my-product: https://acme.quivergtm.dev/api/mcp (HTTP) - Connected" > "$HOME/mcp-list.txt"
  run "$DOC"
  echo "$output" | grep -qE '^ok .*quiver-my-product'
  [ "$(echo "$output" | grep -E '^(warn|fix) ' | grep -c 'quiver-my-product')" = 0 ]
}

@test "quiver token missing with your own secret manager names the item" {
  set_conf QUIVER_my_product hosted
  set_conf QUIVER_URL_my_product "https://acme.quivergtm.dev"
  set_conf SECRET_CMD 'false'
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix .*Quiver API key' | grep -q 'item named quiver-my-product'
}

@test "secret named by an enabled job is checked" {
  mkdir -p "$GTM_ROOT/jobs/needs-key"
  printf 'SCHEDULE="weekly 1 09:00"\nNEEDS_SECRETS=(demo-api-key)\nPROMPT="x"\n' > "$GTM_ROOT/jobs/needs-key/job.sh"
  set_conf ENABLED_JOBS "needs-key"
  set_conf SECRET_CMD 'false'
  fake_schedule
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix ' | grep 'demo-api-key' | grep -q 'needs-key'
  set_conf SECRET_CMD 'echo fake-value'
  run "$DOC"
  echo "$output" | grep -qE '^ok .*demo-api-key'
}

@test "missing schedule tool is handled" {
  rm -f "$GTM_ROOT/system/schedule"
  run "$DOC"
  [ "$status" -eq 0 ]
  echo "$output" | grep -qE '^warn .*schedul'
}

@test "enabled job without a schedule is a fix" {
  # shellcheck disable=SC2016 # literal script text
  printf '#!/usr/bin/env bash\n[ "$1" = list ] && echo "dev.gtm-os.rival-intel"\nexit 0\n' > "$GTM_ROOT/system/schedule"
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix .*not scheduled' | grep 'weekly-report' | grep -q 'system/schedule install'
  [ "$(echo "$output" | grep -E '^fix .*not scheduled' | grep -c 'rival-intel')" = 0 ]
}

@test "enabled jobs with no GTM OS schedule installed at all is a warning, not a fix" {
  # shellcheck disable=SC2016 # literal script text
  printf '#!/usr/bin/env bash\n[ "$1" = list ] && echo "No GTM OS schedules installed (launchd). Turn them on with: system/schedule install"\nexit 0\n' > "$GTM_ROOT/system/schedule"
  run "$DOC"
  [ "$status" -eq 0 ]
  echo "$output" | grep -E '^warn .*not scheduled' | grep 'rival-intel' | grep 'weekly-report' | grep -q 'system/schedule install'
  [ "$(echo "$output" | grep -cE '^fix .*not scheduled')" = 0 ]
  printf '#!/usr/bin/env bash\nexit 0\n' > "$GTM_ROOT/system/schedule"
  run "$DOC"
  [ "$status" -eq 0 ]
  echo "$output" | grep -qE '^warn .*not scheduled'
}

@test "missing skill link is a fix" {
  rm "$GTM_ROOT/.claude/skills/weekly-report"
  [ ! -e "$GTM_ROOT/.claude/skills/weekly-report" ]
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix .*skill' | grep -q 'system/schedule link-skills'
  echo "$output" | grep -E '^fix .*skill' | grep -q 'new Claude Code session'
}

@test "skill links follow the SKILL.md front matter name" {
  set_conf ENABLED_JOBS "rival-intel kb-health"
  fake_schedule
  link_skills
  run "$DOC"
  [ "$(echo "$output" | grep -c 'skill links are current')" = 1 ]
  rm -f "$GTM_ROOT/.claude/skills/kb-health-job"
  run "$DOC"
  echo "$output" | grep -E '^(fix|warn) .*skill links' | grep -q 'kb-health-job'
}

@test "enabled job with no folder is a fix" {
  set_conf ENABLED_JOBS "rival-intel no-such-job"
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -E '^fix ' | grep -q 'no-such-job'
}

@test "memory without full-text search is a warning, not a fix" {
  GTM_SQLITE_NO_FTS=1 run "$DOC"
  [ "$status" -eq 0 ]
  echo "$output" | grep -qx 'ok    memory (sqlite) is reachable'
  echo "$output" | grep -qxF 'warn  memory search uses simple matching because this sqlite3 has no full-text search: for better recall install sqlite with FTS5 (macOS: brew install sqlite, then put it first on PATH)'
  if sqlite_has_fts5; then
    GTM_SQLITE_NO_FTS=0 run "$DOC"
    [ "$(echo "$output" | grep -c 'full-text search')" = 0 ]
  fi
}

@test "broken memory backend is a fix" {
  mkdir -p "$GTM_STATE_ROOT/memory.db"
  run "$DOC"
  [ "$status" -eq 1 ]
  echo "$output" | grep -qE '^fix .*memory'
}
