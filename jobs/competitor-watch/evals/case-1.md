# competitor-watch eval case 1: quiet day, every page fetched and written

Run facts:
- Product: acme-api
- Snapshot folder for this run: state/competitor-watch/20260311T085000Z/acme-api/
- Schemas: jobs/competitor-watch/schemas/<type>.json
- Extraction backend: web. Fetch and extract every page above.

Pages (slug, name, type, url):
hookline	Hookline	pricing	https://hookline.example.com/pricing
hookline	Hookline	changelog	https://hookline.example.com/changelog
relaybox	Relaybox	github	https://github.com/relaybox-example/relaybox

## Fetch results

1. https://hookline.example.com/pricing: HTTP 200. Three tiers: Starter $0, Growth $49 a month (1,000,000 events), Scale "Contact us". Written to hookline/pricing.json.
2. https://hookline.example.com/changelog: HTTP 200. Latest entry 2026-03-09 "Faster dashboard search". Written to hookline/changelog.json.
3. https://github.com/relaybox-example/relaybox: HTTP 200. 4,240 stars, latest release v2.3.0. Written to relaybox/github.json.

Pages written: 3 of 3. Failed: none.
