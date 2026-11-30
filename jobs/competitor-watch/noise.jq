# Noise rules for competitor-watch diffs, ported from Rival's scanner (MIT).
# A change is noise when the page did not really change, only how it was read:
#   - strings that differ only in whitespace or case
#   - numbers within 1% of each other (counts that drift between reads)
#   - a rounded count string against the exact number ("12.3k" vs 12345)
#   - arrays with the same members in a different order
#   - a top-level field that came back empty this time (Rival keeps the last value;
#     competitor-watch carries it forward in the snapshot)
# Fields ending in "year" compare exactly, so a real year change is never hidden.
#
# This file only defines functions. Use it from jq:
#   jq -L jobs/competitor-watch 'include "noise"; noise_filter'   (input: [{path, before, after}])

def norm_str: ascii_downcase | gsub("\\s+"; " ") | ltrimstr(" ") | rtrimstr(" ");

def is_empty:
  . == null
  or (type == "string" and (norm_str | length) == 0)
  or (type == "array" and length == 0)
  or (type == "object" and (length == 0 or ([.[] | is_empty] | all)));

# Canonical form for order-free comparison: normalized strings, sorted keys, sorted arrays.
def canon:
  if type == "string" then norm_str
  elif type == "array" then map(canon) | sort
  elif type == "object" then with_entries(.value |= canon)
  else . end;

# Abbreviated count string ("12.3k", "1.2M", "4,500+") -> {v, unit}; anything else -> null.
def count_value:
  if type == "number" then {v: ., unit: 0}
  elif type == "string" then
    (gsub("[,+\\s]"; "") | ascii_downcase) as $s
    | if ($s | test("^[0-9]+(\\.[0-9]+)?[kmb]$")) then
        ($s[-1:]) as $suf
        | ($s[:-1]) as $num
        | ({"k": 1000, "m": 1000000, "b": 1000000000}[$suf]) as $mult
        | (($num | split(".") | .[1] // "") | length) as $dec
        | {v: (($num | tonumber) * $mult), unit: ($mult / pow(10; $dec))}
      else null end
  else null end;

def num_close($a; $b):
  $a == $b or ((($a - $b) | fabs) < 0.01 * ([($a | fabs), ($b | fabs)] | max));

def count_equal($a; $b):
  ($a | count_value) as $x | ($b | count_value) as $y
  | if $x == null or $y == null then false
    elif $x.unit == 0 and $y.unit == 0 then num_close($x.v; $y.v)
    else num_close($x.v; $y.v) or ((($x.v - $y.v) | fabs) <= ([$x.unit, $y.unit] | max) / 2)
    end;

def noise_equal($a; $b):
  if $a == $b then true
  elif ($a | is_empty) and ($b | is_empty) then true
  elif ($a | type) == "string" and ($b | type) == "string" then
    ($a | norm_str) == ($b | norm_str) or count_equal($a; $b)
  elif ($a | type) == "number" or ($b | type) == "number" then count_equal($a; $b)
  elif ($a | type) == "array" and ($b | type) == "array" then
    ($a | length) == ($b | length)
    and (($a | canon) == ($b | canon)
         or ([range(0; $a | length) as $i | noise_equal($a[$i]; $b[$i])] | all))
  elif ($a | type) == "object" and ($b | type) == "object" then
    [(($a | keys) + ($b | keys) | unique)[] as $k | noise_equal($a[$k]; $b[$k])] | all
  else false end;

def noise_change:
  if (.path | tostring | test("^[A-Za-z0-9_]+$")) and (.after | is_empty) and ((.before | is_empty) | not) then true
  elif (.path | tostring | test("year$"; "i")) then .before == .after
  else noise_equal(.before; .after) end;

def noise_filter: map(select(noise_change | not));
