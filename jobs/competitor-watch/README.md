# competitor-watch

Every morning, reads each competitor page you list (homepage, pricing, changelog, docs, blog, careers, GitHub, About page), saves what it finds as JSON, and records what changed since the last read. `rival-intel` turns those changes into the competitor report.

Brought in from Rival (MIT): the page types, the extraction schemas, and the rules for ignoring changes that are only noise.

- **Schedule:** `daily 08:50` (before `rival-intel`)
- **Run by hand:** `system/run-job competitor-watch [product]`
- **Reads:** `profile/<product>/competitors.md`
- **Writes:** `knowledge/competitors/<product>/<competitor>/<type>.json` (the latest read of each page) and `knowledge/competitors/<product>/changes/<date>.json` (everything that changed that day)
- **First run:** saves the first read of every page. There is nothing to compare yet, so no changes file.
- **Decisions:** only when you need to fix something, such as a page URL that moved.

## Needs

List your competitors in `profile/<product>/competitors.md`, one heading per competitor and one line per page:

```
## Acme Crawl
- homepage: https://acme.example.com
- pricing: https://acme.example.com/pricing
- changelog: https://acme.example.com/changelog
- github: https://github.com/acme/crawl
```

Page types: `homepage`, `pricing`, `changelog`, `docs`, `blog`, `careers`, `github`, `profile` (the About page). List only the pages that matter; three or four per competitor is plenty.

## What counts as a change

A change is a field whose value really moved: a new price, a new tier, a rewritten headline, a new changelog entry, a new open role. These are ignored as noise:

- text that differs only in spacing or capitalization
- numbers within 1% (star counts drift between reads)
- a rounded count against the exact number ("12.3k" and 12,345)
- the same list in a different order
- a field that came back empty this time (the last value is kept)

## Sample changes file

`knowledge/competitors/my-product/changes/2026-11-29.json`:

```json
[
  {
    "competitor": "Acme Crawl",
    "type": "pricing",
    "url": "https://acme.example.com/pricing",
    "changes": [
      { "path": "tiers[name=Pro].price", "before": "$49/mo", "after": "$59/mo" },
      { "path": "has_free_tier", "before": true, "after": false }
    ]
  },
  {
    "competitor": "Acme Crawl",
    "type": "changelog",
    "url": "https://acme.example.com/changelog",
    "changes": [
      { "path": "recent_features", "before": ["Batch mode"], "after": ["Webhooks", "Batch mode"] }
    ]
  }
]
```

## How pages are read

By default the session reads each page with the harness's built-in web fetch and fills in the schema for its type (`schemas/<type>.json`).

For steadier results on pages that need JavaScript, you can switch extraction to a web extraction API that takes a URL and a JSON schema (the same schemas) and returns matching JSON. Optional, never required:

```
# os.conf
EXTRACT_BACKEND="api"
EXTRACT_API_URL="<your provider's extract endpoint>"
```

Then store the key: `system/secret set extract-api-key`. See `docs/connectors.md` for the request shape. The job calls the API itself before the session starts, and the session only retries the pages that failed.

## With hosted Quiver

Hosted Quiver ([QuiverGTM.dev](https://www.quivergtm.dev/)) watches competitors for you and keeps the change logs in your workspace. With `QUIVER="hosted"` for a product, this job is skipped for it (`competitor-watch <product>: skipped, Quiver watches competitors`) and `rival-intel` reads Quiver's scans instead.

## Files

- `job.sh`: schedule, the page list and API extraction (`PRE`), and the compare and save step (`POST`)
- `SKILL.md`: what the session does for each page
- `parse-competitors.sh`: turns `competitors.md` into a page list
- `diff.sh` and `noise.jq`: the field-level compare and the noise rules
- `schemas/`: one JSON Schema per page type
