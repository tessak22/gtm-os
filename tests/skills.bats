#!/usr/bin/env bats
# Shared skills, operating rules, and the knowledge skeleton.

load helpers

setup() {
  setup_repo
  cd "$GTM_ROOT" || return 1
}

# Skills written with this test. Path checks cover these files.
MY_SKILLS="job-conventions morning setup kb-health knowledge state-of-work add-a-job"

# Paths other parts of the build create. Treated as existing even before they land.
# Shell glob patterns, matched against the path with any trailing slash removed.
PLANNED_PATHS="
system/run-job
system/schedule
system/decisions
system/review
system/store
system/secret
system/memory
system/doctor
system/state-of-work
system/eval
system/checks/run
system/checks/leak-scan
docs
docs/*.md
jobs
jobs/*
memory
memory/MEMORY.md
profile/voices
profile/voices/*
skills/review
skills/review/SKILL.md
knowledge/competitors
knowledge/competitors/*
profile
profile/my-product
profile/my-product/*
"

is_planned() {
  local p="$1" pat
  local -a pats
  # Split on whitespace without expanding the globs against the disk.
  read -r -d '' -a pats <<< "$PLANNED_PATHS" || true
  for pat in "${pats[@]}"; do
    # shellcheck disable=SC2254
    case "$p" in $pat) return 0 ;; esac
  done
  return 1
}

@test "AGENTS.md under 8000 bytes" {
  [ -f AGENTS.md ]
  size=$(wc -c < AGENTS.md | tr -d ' ')
  [ "$size" -lt 8000 ]
}

@test "CLAUDE.md imports AGENTS.md" {
  grep -q '^@AGENTS.md' CLAUDE.md
}

@test "every SKILL.md has name and description front matter" {
  count=0
  for f in skills/*/SKILL.md; do
    [ -f "$f" ] || continue
    count=$((count + 1))
    dir="$(basename "$(dirname "$f")")"
    [ "$(head -n 1 "$f")" = "---" ] || { echo "no front matter: $f"; return 1; }
    fm="$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")"
    echo "$fm" | grep -q "^name: $dir\$" || { echo "name missing or not '$dir': $f"; return 1; }
    echo "$fm" | grep -q '^description: ..*' || { echo "description missing: $f"; return 1; }
  done
  [ "$count" -ge 6 ]
}

@test "no skill references a path that does not exist" {
  bad=""
  for s in $MY_SKILLS; do
    f="skills/$s/SKILL.md"
    [ -f "$f" ] || { echo "missing $f"; return 1; }
    # Every backticked span; first word that is not a VAR=value prefix.
    while IFS= read -r span; do
      word=""
      read -r -a words <<< "$span" || true
      for w in "${words[@]}"; do
        case "$w" in *=*) continue ;; esac
        word="$w"; break
      done
      [ -n "$word" ] || continue
      case "$word" in
        AGENTS.md|CLAUDE.md|os.conf) ;;
        profile/*|jobs/*|skills/*|memory/*|knowledge/*|system/*|docs/*|tests/*) ;;
        *) continue ;;
      esac
      # Placeholders and globs are patterns, not paths.
      case "$word" in *'<'*|*'>'*|*'*'*|*'{'*|*'$'*) continue ;; esac
      p="${word%/}"
      p="${p%.}"
      p="${p%,}"
      [ -e "$p" ] && continue
      is_planned "$p" && continue
      bad="$bad $f:$p"
    done < <(grep -o '`[^`]*`' "$f" | tr -d '`')
  done
  [ -z "$bad" ] || { echo "missing paths:$bad"; return 1; }
}

@test "knowledge skeleton exists" {
  [ -f knowledge/index.md ]
  [ -f knowledge/friction.md ]
  [ -f knowledge/inbox/.gitkeep ]
  [ -f knowledge/decisions/.gitkeep ]
}

@test "decisions line format is written exactly in job-conventions" {
  grep -qF -- '- D<n> | <product> | <skill> | <question>? | recommend: yes|no | evidence: <url> | artifact: <url-or-path>' skills/job-conventions/SKILL.md
}

@test "morning records approvals before acting" {
  grep -q 'system/decisions approve' skills/morning/SKILL.md
  grep -q 'system/decisions approved' skills/morning/SKILL.md
}

@test "no em dashes in files from this task" {
  run grep -n "$(printf '\342\200\224')" AGENTS.md CLAUDE.md knowledge/index.md knowledge/friction.md \
    skills/job-conventions/SKILL.md skills/morning/SKILL.md skills/setup/SKILL.md \
    skills/kb-health/SKILL.md skills/state-of-work/SKILL.md skills/add-a-job/SKILL.md
  [ "$status" -eq 1 ]
}
