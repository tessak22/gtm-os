# shellcheck shell=bash
# Words to avoid, from the store context: the bullets under a "Words to avoid" heading
# (voice.md with local files, the wordsToAvoid field with hosted Quiver). Parenthetical
# notes are dropped, "a / b" lists both, and phrases over six words are skipped.
# A phrase's first word may take a plural or verb ending (leverage, leverages, leveraged).
# Decisions lines, code, URLs, and "quoted text" are not checked. If the store cannot
# give context, this rule is skipped: the runner reports store problems on its own.

chk_words_to_avoid_terms() { # <product> -> one phrase per line
  local ctx raw piece
  ctx="$("$CHK_ROOT/system/store" context "$1" 2>/dev/null)"
  [ -n "$ctx" ] || return 0
  printf '%s\n' "$ctx" | awk '
    /^#+[ \t]+[Ww]ords to avoid[ \t]*$/ { on = 1; next }
    on && /^#/ { on = 0 }
    on && /^[ \t]*[-*][ \t]+/ { sub(/^[ \t]*[-*][ \t]+/, ""); print }' |
  while IFS= read -r raw; do
    raw="$(printf '%s' "$raw" | sed -E 's/\([^)]*\)//g')"
    printf '%s\n' "$raw" | awk '{ n = split($0, a, / +\/ +/); for (i = 1; i <= n; i++) print a[i] }' | while IFS= read -r piece; do
      piece="$(printf '%s' "$piece" | sed -E 's/^[[:space:]]+//; s/[[:space:].]+$//')"
      [ -n "$piece" ] || continue
      [ "$(printf '%s\n' "$piece" | wc -w | tr -d ' ')" -le 6 ] || continue
      printf '%s\n' "$piece"
    done
  done
}

chk_words_to_avoid_pattern() { # <phrase> -> extended regex
  local first rest pat w
  first="${1%% *}"; rest=""
  [ "$first" = "$1" ] || rest="${1#* }"
  pat="$(printf '%s' "$first" | sed -E 's/[][\.^$*+?(){}|/]/\\&/g')"
  if [[ "$first" =~ ^[A-Za-z]+$ ]]; then pat="$pat(s|es|d|ed|ing)?"; fi
  for w in $rest; do
    pat="${pat}[[:space:]]+$(printf '%s' "$w" | sed -E 's/[][\.^$*+?(){}|/]/\\&/g')"
  done
  printf '(^|[^[:alnum:]_-])%s($|[^[:alnum:]_-])' "$pat"
}

check_words_to_avoid() {
  local file="$1" product="$3" prose term n text
  [ -n "$product" ] || return 0
  prose="$CHK_TMP/words-prose"
  chk_prose "$file" --no-decisions --no-urls > "$prose"
  while IFS= read -r term; do
    while IFS=: read -r n text; do
      [ -n "$n" ] || continue
      chk_fail words-to-avoid "line $n: $term: $(chk_excerpt "$text")"
    done < <(grep -niE -- "$(chk_words_to_avoid_pattern "$term")" "$prose")
  done < <(chk_words_to_avoid_terms "$product")
}
