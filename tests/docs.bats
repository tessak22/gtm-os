#!/usr/bin/env bats
# Docs: commands named in setup.md exist, relative links resolve, no em dashes, leak scan clean.

load helpers

# Captured before setup_repo points HOME at a temp dir, so the local private denylist is still found.
ORIG_HOME="$HOME"

DOC_FILES="README.md docs/setup.md docs/how-it-works.md docs/quiver.md docs/memory.md docs/customize.md docs/connectors.md docs/troubleshooting.md docs/my-setup.md"

# system/ paths other parts of the build create, possibly at the same time as these docs.
PLANNED_SYSTEM="system/run-job system/schedule system/doctor system/state-of-work"

# Claude Code's own slash commands, not GTM OS skills.
BUILTIN_SLASH="/exit /mcp /plugin /help /login /config"

setup() {
  setup_repo
  cd "$GTM_ROOT" || return 1
}

@test "every doc file exists" {
  for f in $DOC_FILES; do
    [ -f "$f" ] || { echo "missing $f"; return 1; }
  done
}

@test "every system command in setup.md exists" {
  bad=""
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    [ -e "$p" ] && continue
    case " $PLANNED_SYSTEM " in *" $p "*) continue ;; esac
    bad="$bad $p"
  done < <(grep -oE 'system/[A-Za-z0-9_./-]*[A-Za-z0-9_-]' docs/setup.md | sort -u)
  [ -z "$bad" ] || { echo "missing:$bad"; return 1; }
}

@test "every slash command in setup.md is a skill or a Claude Code builtin" {
  bad=""
  while IFS= read -r cmd; do
    case " $BUILTIN_SLASH " in *" $cmd "*) continue ;; esac
    name="${cmd#/}"
    [ -f "skills/$name/SKILL.md" ] || [ -f "jobs/$name/SKILL.md" ] || bad="$bad $cmd"
  done < <(grep -oE '`/[a-z][a-z-]*`' docs/setup.md | tr -d '`' | sort -u)
  [ -z "$bad" ] || { echo "unknown:$bad"; return 1; }
}

@test "every relative link in the docs resolves" {
  bad=""
  for f in $DOC_FILES; do
    dir="$(dirname "$f")"
    while IFS= read -r target; do
      case "$target" in http://*|https://*|mailto:*|'#'*) continue ;; esac
      path="${target%%#*}"
      [ -n "$path" ] || continue
      [ -e "$dir/$path" ] || bad="$bad $f->$target"
    done < <(grep -oE '\]\([^)[:space:]]+\)' "$f" | sed -E 's/^\]\((.*)\)$/\1/')
  done
  [ -z "$bad" ] || { echo "broken:$bad"; return 1; }
}

@test "anchors in links between docs exist" {
  bad=""
  for f in $DOC_FILES; do
    dir="$(dirname "$f")"
    while IFS= read -r target; do
      case "$target" in http://*|https://*) continue ;; *'#'*) ;; *) continue ;; esac
      path="${target%%#*}"; anchor="${target#*#}"
      if [ -z "$path" ]; then file="$f"; else file="$dir/$path"; fi
      [ -f "$file" ] || continue
      # GitHub-style slugs: lowercase, drop punctuation except hyphens, spaces to hyphens.
      if ! grep -E '^#{1,6} ' "$file" | sed -E 's/^#+ //' | tr '[:upper:]' '[:lower:]' \
          | sed -E 's/[^a-z0-9 _-]//g; s/ /-/g' | grep -qx -- "$anchor"; then
        bad="$bad $f->$target"
      fi
    done < <(grep -oE '\]\([^)[:space:]]+\)' "$f" | sed -E 's/^\]\((.*)\)$/\1/')
  done
  [ -z "$bad" ] || { echo "broken anchors:$bad"; return 1; }
}

@test "no em dashes in the docs" {
  # shellcheck disable=SC2086
  run grep -n "$(printf '\342\200\224')" $DOC_FILES
  [ "$status" -eq 1 ]
}

@test "leak scan clean on the docs (my-setup allowlist applies)" {
  args=()
  if [ -z "${LEAK_DENYLIST:-}" ] && [ -f "$ORIG_HOME/.config/gtm-os/leak-denylist.txt" ]; then
    args=(--denylist "$ORIG_HOME/.config/gtm-os/leak-denylist.txt")
  fi
  # shellcheck disable=SC2086
  run system/checks/leak-scan "${args[@]}" $DOC_FILES
  echo "$output"
  [ "$status" -eq 0 ]
}

@test "my-setup allowlist lines cover only docs/my-setup.md" {
  run grep -q "^docs/my-setup.md$(printf '\t')" system/checks/leak-allowlist.txt
  [ "$status" -eq 0 ]
  # Every term allowed for my-setup actually appears in it.
  while IFS=$'\t' read -r glob term; do
    [ "$glob" = "docs/my-setup.md" ] || continue
    grep -qiF -- "$term" docs/my-setup.md || { echo "unused allowlist term: $term"; return 1; }
  done < system/checks/leak-allowlist.txt
}
