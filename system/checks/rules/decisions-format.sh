# shellcheck shell=bash
# Every line in the Decisions block uses the exact decision format, names a known product
# (or "all" or "system"), and numbers run D1, D2, D3 with no gaps.
#   - D<n> | <product> | <skill> | <question>? | recommend: yes|no | evidence: <url> | artifact: <url-or-path>

check_decisions_format() {
  local file="$1" n line expect=1 num prod ok p
  local re='^- D([0-9]+) [|] ([a-z0-9-]+) [|] [a-z0-9-]+ [|] [^|]+[?] [|] recommend: (yes|no) [|] evidence: [^ |]+ [|] artifact: [^ |]+( [|] [a-z_-]+: [^|]+)*$'
  while IFS=$'\t' read -r n line; do
    if [[ "$line" =~ $re ]]; then
      num="${BASH_REMATCH[1]}"; prod="${BASH_REMATCH[2]}"
      ok=0
      for p in $(gtm_products) all system; do [ "$p" = "$prod" ] && ok=1; done
      [ "$ok" -eq 1 ] || chk_fail decisions-format "line $n: product '$prod' is not in PRODUCTS (or all, system)"
      if [ "$num" -ne "$expect" ]; then
        chk_fail decisions-format "line $n: D$num where D$expect was expected"
      fi
      expect=$((num + 1))
    else
      chk_fail decisions-format "line $n: not in the decision format: $(chk_excerpt "$line")"
    fi
  done < <(chk_decisions "$file")
}
