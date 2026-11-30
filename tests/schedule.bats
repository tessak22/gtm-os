#!/usr/bin/env bats
# system/schedule: launchd and cron schedules, and skill links.

load helpers

setup() {
  setup_repo
  cd "$GTM_ROOT" || return 1
  export GTM_LAUNCHD_DIR="$BATS_TEST_TMPDIR/LaunchAgents"
  export LAUNCHCTL_LOG="$BATS_TEST_TMPDIR/launchctl.log"
  fake_bin fake-launchctl 'echo "$*" >> "$LAUNCHCTL_LOG"; case "$1" in print) [ -f "$LAUNCHCTL_LOADED" ] ;; esac'
  export GTM_LAUNCHCTL=fake-launchctl
  export LAUNCHCTL_LOADED="$BATS_TEST_TMPDIR/nothing-loaded"
  export CRONTAB_FILE="$BATS_TEST_TMPDIR/crontab"
  fake_bin fake-crontab 'case "$1" in -l) [ -f "$CRONTAB_FILE" ] || { echo "no crontab for user" >&2; exit 1; }; cat "$CRONTAB_FILE" ;; -) cat > "$CRONTAB_FILE" ;; *) exit 2 ;; esac'
  export GTM_CRONTAB_CMD=fake-crontab
}

# make_job <name> <schedule>
make_job() {
  mkdir -p "$GTM_ROOT/jobs/$1"
  printf 'SCHEDULE="%s"\nNO_SESSION=1\nWORK() { echo hi; }\n' "$2" > "$GTM_ROOT/jobs/$1/job.sh"
  printf -- '---\nname: %s\ndescription: test\n---\n' "$1" > "$GTM_ROOT/jobs/$1/SKILL.md"
}

@test "daily schedule renders StartCalendarInterval" {
  export GTM_SCHEDULER=launchd
  set_conf ENABLED_JOBS "hello"
  run system/schedule install --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"<key>Label</key><string>dev.gtm-os.hello</string>"* ]]
  [[ "$output" == *"<key>StartCalendarInterval</key>"* ]]
  [[ "$output" == *"<key>Hour</key><integer>9</integer><key>Minute</key><integer>0</integer>"* ]]
  [[ "$output" == *"<string>$GTM_ROOT/system/run-job</string><string>hello</string>"* ]]
  [[ "$output" == *"$GTM_STATE_ROOT/logs/hello.log"* ]]
  [ ! -d "$GTM_LAUNCHD_DIR" ] || [ -z "$(ls "$GTM_LAUNCHD_DIR")" ]
  [ ! -f "$GTM_STATE_ROOT/runner-path" ]
  [ ! -s "$LAUNCHCTL_LOG" ]
}

@test "weekly renders weekday" {
  export GTM_SCHEDULER=launchd
  make_job wk-job "weekly 1 09:30"
  set_conf ENABLED_JOBS "wk-job"
  run system/schedule install --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"<key>Weekday</key><integer>1</integer><key>Hour</key><integer>9</integer><key>Minute</key><integer>30</integer>"* ]]
}

@test "every renders StartInterval seconds" {
  export GTM_SCHEDULER=launchd
  make_job tick-job "every 30"
  set_conf ENABLED_JOBS "tick-job"
  run system/schedule install --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"<key>StartInterval</key><integer>1800</integer>"* ]]
}

@test "launchd install writes and loads plists, runner-path, and links" {
  export GTM_SCHEDULER=launchd
  make_job tick-job "every 30"
  set_conf ENABLED_JOBS "hello tick-job"
  run system/schedule install
  [ "$status" -eq 0 ]
  [ -f "$GTM_LAUNCHD_DIR/dev.gtm-os.hello.plist" ]
  [ -f "$GTM_LAUNCHD_DIR/dev.gtm-os.tick-job.plist" ]
  grep -q "bootstrap gui/$(id -u) $GTM_LAUNCHD_DIR/dev.gtm-os.hello.plist" "$LAUNCHCTL_LOG"
  [ "$(cat "$GTM_STATE_ROOT/runner-path")" = "$PATH" ]
  [ -L .claude/skills/hello ]
  if command -v plutil >/dev/null 2>&1; then plutil -lint -s "$GTM_LAUNCHD_DIR/dev.gtm-os.hello.plist"; fi
}

@test "launchd reinstall removes jobs no longer enabled, keeps other agents" {
  export GTM_SCHEDULER=launchd
  make_job tick-job "every 30"
  set_conf ENABLED_JOBS "hello tick-job"
  system/schedule install
  echo "<plist/>" > "$GTM_LAUNCHD_DIR/com.example.other.plist"
  set_conf ENABLED_JOBS "hello"
  run system/schedule install
  [ "$status" -eq 0 ]
  [ -f "$GTM_LAUNCHD_DIR/dev.gtm-os.hello.plist" ]
  [ ! -f "$GTM_LAUNCHD_DIR/dev.gtm-os.tick-job.plist" ]
  [ -f "$GTM_LAUNCHD_DIR/com.example.other.plist" ]
  grep -q "bootout gui/$(id -u)/dev.gtm-os.tick-job" "$LAUNCHCTL_LOG"
}

@test "launchd remove deletes only gtm-os agents" {
  export GTM_SCHEDULER=launchd
  set_conf ENABLED_JOBS "hello"
  system/schedule install
  echo "<plist/>" > "$GTM_LAUNCHD_DIR/com.example.other.plist"
  run system/schedule remove
  [ "$status" -eq 0 ]
  [ ! -f "$GTM_LAUNCHD_DIR/dev.gtm-os.hello.plist" ]
  [ -f "$GTM_LAUNCHD_DIR/com.example.other.plist" ]
}

@test "cron renders each schedule kind" {
  export GTM_SCHEDULER=cron
  make_job wk-job "weekly 0 18:05"
  make_job tick-job "every 15"
  make_job hourly-job "every 120"
  set_conf ENABLED_JOBS "hello wk-job tick-job hourly-job"
  run system/schedule install --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"0 9 * * * cd '$GTM_ROOT' && /bin/bash system/run-job hello >> '$GTM_STATE_ROOT/logs/hello.log' 2>&1"* ]]
  [[ "$output" == *"5 18 * * 0 cd "* ]]
  [[ "$output" == *"*/15 * * * * cd "* ]]
  [[ "$output" == *"0 */2 * * * cd "* ]]
  [ ! -f "$CRONTAB_FILE" ]
}

@test "cron block replaced not duplicated on reinstall" {
  export GTM_SCHEDULER=cron
  printf '# my own job\n30 7 * * * /usr/bin/true\n' > "$CRONTAB_FILE"
  set_conf ENABLED_JOBS "hello"
  system/schedule install
  make_job tick-job "every 30"
  set_conf ENABLED_JOBS "hello tick-job"
  run system/schedule install
  [ "$status" -eq 0 ]
  [ "$(grep -c '^# >>> gtm-os' "$CRONTAB_FILE")" -eq 1 ]
  [ "$(grep -c '^# <<< gtm-os' "$CRONTAB_FILE")" -eq 1 ]
  [ "$(grep -c 'system/run-job hello ' "$CRONTAB_FILE")" -eq 1 ]
  grep -q 'system/run-job tick-job ' "$CRONTAB_FILE"
  grep -q '^30 7 \* \* \* /usr/bin/true$' "$CRONTAB_FILE"
}

@test "cron install works with no crontab yet" {
  export GTM_SCHEDULER=cron
  set_conf ENABLED_JOBS "hello"
  run system/schedule install
  [ "$status" -eq 0 ]
  grep -q 'system/run-job hello ' "$CRONTAB_FILE"
}

@test "remove deletes only gtm-os entries" {
  export GTM_SCHEDULER=cron
  printf '# my own job\n30 7 * * * /usr/bin/true\n' > "$CRONTAB_FILE"
  set_conf ENABLED_JOBS "hello"
  system/schedule install
  run system/schedule remove
  [ "$status" -eq 0 ]
  ! grep -q 'gtm-os' "$CRONTAB_FILE"
  ! grep -q 'run-job' "$CRONTAB_FILE"
  grep -q '^30 7 \* \* \* /usr/bin/true$' "$CRONTAB_FILE"
  grep -q '^# my own job$' "$CRONTAB_FILE"
}

@test "list shows installed schedules" {
  export GTM_SCHEDULER=cron
  set_conf ENABLED_JOBS "hello"
  system/schedule install
  run system/schedule list
  [ "$status" -eq 0 ]
  [[ "$output" == *"hello"* ]]
  export GTM_SCHEDULER=launchd
  system/schedule install
  run system/schedule list
  [ "$status" -eq 0 ]
  [[ "$output" == *"hello"*"daily 09:00"* ]]
}

@test "bad schedule is skipped with an error, the rest install" {
  export GTM_SCHEDULER=launchd
  make_job bad-job "daily 25:00"
  set_conf ENABLED_JOBS "bad-job hello missing-job"
  run system/schedule install
  [ "$status" -eq 1 ]
  [[ "$output" == *"bad-job"* ]]
  [[ "$output" == *"missing-job"* ]]
  [ -f "$GTM_LAUNCHD_DIR/dev.gtm-os.hello.plist" ]
  [ ! -f "$GTM_LAUNCHD_DIR/dev.gtm-os.bad-job.plist" ]
}

@test "link-skills links every job, enabled or not, and removes links to removed ones" {
  set_conf ENABLED_JOBS "rival-intel kb-health"
  run system/schedule link-skills
  [ "$status" -eq 0 ]
  # Shared skills, by front matter name.
  [ "$(readlink .claude/skills/morning)" = "../../skills/morning" ]
  [ -f .claude/skills/morning/SKILL.md ]
  # Jobs; kb-health's job skill is named kb-health-job, so no clash with skills/kb-health.
  [ "$(readlink .claude/skills/rival-intel)" = "../../jobs/rival-intel" ]
  [ "$(readlink .claude/skills/kb-health-job)" = "../../jobs/kb-health" ]
  [ "$(readlink .claude/skills/kb-health)" = "../../skills/kb-health" ]
  # Not enabled still links: the skill works on demand.
  [ "$(readlink .claude/skills/weekly-report)" = "../../jobs/weekly-report" ]
  # Not a skill folder.
  [ ! -e .claude/skills/THIRD-PARTY.md ]
  [ ! -e .claude/skills/THIRD-PARTY ]
  # A link of the person's own is left alone.
  ln -s /tmp .claude/skills/my-own
  # A removed job's link goes.
  rm -rf jobs/rival-intel
  run system/schedule link-skills
  [ "$status" -eq 0 ]
  [ ! -e .claude/skills/rival-intel ] && [ ! -L .claude/skills/rival-intel ]
  [ "$(readlink .claude/skills/weekly-report)" = "../../jobs/weekly-report" ]
  [ -L .claude/skills/my-own ]
  # Idempotent.
  before="$(ls -l .claude/skills | sort)"
  system/schedule link-skills
  [ "$(ls -l .claude/skills | sort)" = "$before" ]
}

@test "the repo ships the skill links link-skills makes, so a fresh clone has them" {
  [ -d "$REPO_SRC/.claude/skills" ]
  cp -R "$REPO_SRC/.claude/skills" "$GTM_ROOT/.claude/skills"
  run system/schedule link-skills --dry-run
  [ "$status" -eq 0 ]
  [ -z "$output" ] || { echo "out of date: $output"; return 1; }
  # Every shipped link is relative and resolves to a SKILL.md.
  for l in "$GTM_ROOT"/.claude/skills/*; do
    case "$(readlink "$l")" in ../../skills/*|../../jobs/*) ;; *) echo "bad link $l"; return 1 ;; esac
    [ -f "$l/SKILL.md" ] || { echo "dangling $l"; return 1; }
  done
}

@test "link-skills dry run changes nothing" {
  set_conf ENABLED_JOBS "rival-intel"
  run system/schedule link-skills --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"rival-intel"* ]]
  [ ! -e .claude/skills ]
}

@test "bad usage" {
  run system/schedule
  [ "$status" -eq 2 ]
  run system/schedule frobnicate
  [ "$status" -eq 2 ]
}
