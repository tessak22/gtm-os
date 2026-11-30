# shellcheck shell=bash
# No em dashes anywhere in an output, code blocks included.

check_em_dash() {
  local file="$1" dash n text
  dash="$(printf '\342\200\224')"
  while IFS=: read -r n text; do
    [ -n "$n" ] || continue
    chk_fail em-dash "line $n: $(chk_excerpt "$text")"
  done < <(LC_ALL=C grep -nF -- "$dash" "$file")
}
