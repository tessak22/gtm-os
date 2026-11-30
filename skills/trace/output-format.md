# Output format

Part of the `trace` skill. Open when printing the profile.

```json
{
  "meta": {
    "input": "...",
    "kind": "person | company",
    "steps_run": ["validate", "surface", "github", "web", "confirm"],
    "match_status": "verified | probable | unverified_candidates",
    "errors": [],
    "generated_at": "YYYY-MM-DDTHH:MM:SSZ"
  },
  "profile": {
    "<field>": { "value": "...", "confidence": 0.85, "sources": ["https://..."], "conflict": null }
  },
  "candidates": []
}
```

- Every field has `value`, `confidence` (0 to 1), `sources` (URLs), and `conflict` (null, or the competing value when sources disagree).
- After the JSON, say in one line which steps ran, which failed, and what a connected enrichment tool would add.
- Do not invent fields the sources did not return.
