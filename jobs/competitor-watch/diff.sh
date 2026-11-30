#!/usr/bin/env bash
# Field-level diff of two competitor page snapshots, with Rival's noise rules applied.
#
# Usage: jobs/competitor-watch/diff.sh <old.json> <new.json>
# Prints a JSON array: [{"path": "tiers[name=Pro].price", "before": "$49/mo", "after": "$59/mo"}]
# Paths use dots for keys and [i] for list positions. Lists of objects that share a
# name, title, version, or label are matched on it, so reordering them is not a change.
# Exit 0 with the array (possibly []), 2 on bad input.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$#" -ne 2 ]; then
  echo "usage: diff.sh <old.json> <new.json>" >&2
  exit 2
fi
for f in "$1" "$2"; do
  if ! jq -e . "$f" >/dev/null 2>&1; then
    echo "diff.sh: $f is missing or not valid JSON" >&2
    exit 2
  fi
done

jq -n -c -L "$HERE" --slurpfile old "$1" --slurpfile new "$2" '
include "noise";

def fmt_path($p):
  reduce $p[] as $s (""; if ($s | type) == "number" then . + "[\($s)]"
    elif ($s | type) == "object" then . + "[\($s.k)=\($s.v)]"
    elif . == "" then $s else . + "." + $s end);

# A key every element of both lists has, unique within each list.
def align_key($a; $b):
  first(("name", "title", "version", "label") as $k
    | select(($a + $b) | all(type == "object" and (.[$k] | type) == "string" and (.[$k] | norm_str) != ""))
    | select(([$a[] | .[$k] | norm_str] | unique | length) == ($a | length))
    | select(([$b[] | .[$k] | norm_str] | unique | length) == ($b | length))
    | $k) // null;

def dwalk($p; $a; $b):
  if $a == $b then empty
  elif ($a | type) == "object" and ($b | type) == "object" then
    (($a | keys) + ($b | keys) | unique)[] as $k | dwalk($p + [$k]; $a[$k]; $b[$k])
  elif ($a | type) == "array" and ($b | type) == "array" then
    if noise_equal($a; $b) then empty
    else align_key($a; $b) as $key
      | if $key != null then
          ([$a[], $b[]] | map(.[$key]) | map(norm_str) | unique)[] as $v
          | first(($a[] | select((.[$key] | norm_str) == $v)), null) as $x
          | first(($b[] | select((.[$key] | norm_str) == $v)), null) as $y
          | dwalk($p + [{k: $key, v: ($y // $x | .[$key])}]; $x; $y)
        elif ($a | length) == ($b | length) and (($a + $b) | all(type == "object")) then
          range(0; $a | length) as $i | dwalk($p + [$i]; $a[$i]; $b[$i])
        else {path: $p, before: $a, after: $b} end
    end
  else {path: $p, before: $a, after: $b} end;

[dwalk([]; $old[0]; $new[0]) | .path = fmt_path(.path)] | noise_filter
'
