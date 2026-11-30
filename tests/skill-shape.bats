#!/usr/bin/env bats
# Every skill and job follows one shape: a short SKILL.md that is always read,
# notes beside it that are opened only when needed, and a table linking them.

ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

MAX_BYTES=6000

# Every folder that holds a SKILL.md, under skills/ and jobs/.
skill_dirs() {
  local f
  for f in "$ROOT"/skills/*/SKILL.md "$ROOT"/jobs/*/SKILL.md; do
    [ -f "$f" ] && dirname "$f"
  done
}

# Notes in a skill folder: sibling .md files other than SKILL.md and README.md.
# Files in subfolders (evals/, schemas/, scripts/) are not notes.
notes_in() {
  local f name
  for f in "$1"/*.md; do
    [ -f "$f" ] || continue
    name="$(basename "$f")"
    case "$name" in SKILL.md|README.md) continue ;; esac
    printf '%s\n' "$name"
  done
}

# Relative link targets in a markdown file, without #fragments.
local_links() {
  grep -o '\]([^)]*)' "$1" | sed -e 's/^](//' -e 's/)$//' -e 's/#.*$//' | while IFS= read -r t; do
    case "$t" in ''|http://*|https://*|mailto:*) continue ;; esac
    printf '%s\n' "$t"
  done
}

@test "every SKILL.md is at most $MAX_BYTES bytes" {
  bad=""
  while IFS= read -r d; do
    size=$(wc -c < "$d/SKILL.md" | tr -d ' ')
    [ "$size" -le "$MAX_BYTES" ] || bad="$bad ${d#"$ROOT"/}/SKILL.md($size)"
  done < <(skill_dirs)
  [ -z "$bad" ] || { echo "over $MAX_BYTES bytes:$bad"; return 1; }
}

@test "every note linked from a SKILL.md exists" {
  bad=""
  while IFS= read -r d; do
    while IFS= read -r t; do
      [ -e "$d/$t" ] || bad="$bad ${d#"$ROOT"/}/SKILL.md->$t"
    done < <(local_links "$d/SKILL.md")
  done < <(skill_dirs)
  [ -z "$bad" ] || { echo "broken links:$bad"; return 1; }
}

@test "every note in a skill folder is linked from its SKILL.md" {
  bad=""
  while IFS= read -r d; do
    while IFS= read -r n; do
      grep -qF "]($n)" "$d/SKILL.md" || bad="$bad ${d#"$ROOT"/}/$n"
    done < <(notes_in "$d")
  done < <(skill_dirs)
  [ -z "$bad" ] || { echo "notes not linked from SKILL.md:$bad"; return 1; }
}

@test "every skill folder with notes has a 'Which note to open' section" {
  bad=""
  while IFS= read -r d; do
    [ -n "$(notes_in "$d")" ] || continue
    grep -q '^## Which note to open' "$d/SKILL.md" || bad="$bad ${d#"$ROOT"/}"
  done < <(skill_dirs)
  [ -z "$bad" ] || { echo "no 'Which note to open' section:$bad"; return 1; }
}

@test "no em dashes in skill notes" {
  run grep -rn $'\xe2\x80\x94' "$ROOT/skills" "$ROOT/jobs" "$ROOT/tests/skill-shape.bats"
  [ "$status" -ne 0 ] || { echo "$output"; return 1; }
}
