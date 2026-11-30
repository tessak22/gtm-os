# shellcheck shell=bash
# Banned phrasing from jobs/<job>/expectations.md: on lines starting "Never:" (optionally
# as a "- " bullet), each `backticked phrase` is a banned literal, matched in any case.

# shellcheck disable=SC2016
check_never_lines() {
  local file="$1" job="$2" exp lit n text prose
  [ -n "$job" ] || return 0
  exp="$CHK_ROOT/jobs/$job/expectations.md"
  [ -f "$exp" ] || return 0
  prose="$CHK_TMP/never-prose"
  chk_prose "$file" > "$prose"
  while IFS= read -r lit; do
    lit="${lit#\`}"; lit="${lit%\`}"
    [ -n "$lit" ] || continue
    while IFS=: read -r n text; do
      [ -n "$n" ] || continue
      chk_fail never-lines "line $n: \`$lit\` (Never line in jobs/$job/expectations.md): $(chk_excerpt "$text")"
    done < <(grep -niF -- "$lit" "$prose")
  done < <(grep -E '^[[:space:]]*(-[[:space:]]*)?Never:' "$exp" | grep -oE '`[^`]+`')
}
