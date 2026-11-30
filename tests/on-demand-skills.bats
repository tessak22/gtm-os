#!/usr/bin/env bats
# On-demand skills (Task 17): front matter, leak scan, voices, no source-repo paths.

ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

ON_DEMAND="blog-author external-publication-editor writing-clearly-and-concisely content-publish content-distribute content-performance competitor-teardown trace tech-writing changelog readme-writer docs-review accuracy-review tracking-plan journey-metrics strategy dogfooding developer-evaluation you-asked-we-built revenue-influence docs-audit"

@test "every on-demand skill has name and description front matter" {
  for s in $ON_DEMAND; do
    f="$ROOT/skills/$s/SKILL.md"
    [ -f "$f" ] || { echo "missing $f"; return 1; }
    [ "$(head -1 "$f")" = "---" ] || { echo "no front matter: $s"; return 1; }
    fm="$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")"
    echo "$fm" | grep -q "^name: $s\$" || { echo "bad name: $s"; return 1; }
    echo "$fm" | grep -q "^description: ." || { echo "no description: $s"; return 1; }
  done
}

@test "leak scan clean on skills and voices" {
  run "$ROOT/system/checks/leak-scan" "$ROOT/skills" "$ROOT/profile/voices" "$ROOT/knowledge/editorial-principles.md"
  echo "$output"
  [ "$status" -eq 0 ]
}

@test "no em dashes in on-demand skills, voices, or editorial principles" {
  for s in $ON_DEMAND; do
    run grep -rn $'\xe2\x80\x94' "$ROOT/skills/$s"
    [ "$status" -ne 0 ] || { echo "$output"; return 1; }
  done
  run grep -rn $'\xe2\x80\x94' "$ROOT/profile/voices" "$ROOT/knowledge/editorial-principles.md" "$ROOT/skills/THIRD-PARTY.md"
  [ "$status" -ne 0 ]
}

@test "blog-author reads the voices directory" {
  grep -q 'profile/voices/' "$ROOT/skills/blog-author/SKILL.md"
  grep -q 'profile/voices/' "$ROOT/skills/blog-author/workflow-stages.md"
}

@test "blog-author technical accuracy points to accuracy-review" {
  grep -q 'accuracy-review' "$ROOT/skills/blog-author/SKILL.md"
  grep -q 'accuracy-review' "$ROOT/skills/blog-author/quality-criteria.md"
}

@test "editorial skills read knowledge/editorial-principles.md" {
  grep -q 'knowledge/editorial-principles.md' "$ROOT/skills/external-publication-editor/SKILL.md"
  [ -f "$ROOT/knowledge/editorial-principles.md" ]
}

@test "no skill references reference/, internal/, or blog/voices" {
  for s in $ON_DEMAND; do
    run grep -rnE '(^|[^A-Za-z0-9_-])(reference|internal)/|blog/voices' "$ROOT/skills/$s"
    [ "$status" -ne 0 ] || { echo "$output"; return 1; }
  done
}

@test "voices folder has a README and an example profile with the six sections" {
  [ -f "$ROOT/profile/voices/README.md" ]
  f="$ROOT/profile/voices/example-author.md"
  for h in "## Identity" "## Signature phrases" "## Sentence patterns" "## Vocabulary, use" "## Vocabulary, avoid" "## Banned phrases"; do
    grep -q "^$h" "$f" || { echo "missing $h"; return 1; }
  done
}

@test "content skills never publish or post themselves" {
  for s in content-publish content-distribute; do
    grep -qi "never publish" "$ROOT/skills/$s/SKILL.md" || { echo "$s lacks never-publish rule"; return 1; }
  done
}

@test "skills not ported are listed in THIRD-PARTY.md" {
  f="$ROOT/skills/THIRD-PARTY.md"
  [ -f "$f" ]
  grep -q "vbf-messaging" "$f"
}
