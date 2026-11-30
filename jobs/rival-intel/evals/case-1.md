# rival-intel eval case 1: daily mode, two meaningful moves plus scanner noise

Run facts:
- Product: acme-api. Store mode: files. Mode: DAILY. Local run date: 2026-03-11 (Wednesday).
- Daily window: 2026-03-10T09:00:00Z to 2026-03-11T09:00:00Z.
- Report would be saved at: outputs/reports/2026/03/rival-intel-acme-api-2026-03-11.md

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks so product teams do not build that plumbing themselves.
Positioning statement: Acme API is the webhook delivery layer for SaaS teams that want reliable outbound events without running their own queue.
Why alternatives fall short: self-built queues need on-call; general message brokers do not handle per-endpoint retries, signing, or a customer-facing delivery log.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies with 20 to 500 employees who ship outbound webhooks to their own customers.

### competitors
## Hookline (primary)
- pricing: https://hookline.example.com/pricing
- changelog: https://hookline.example.com/changelog
## Relaybox (primary)
- pricing: https://relaybox.example.com/pricing
- github: https://github.com/relaybox-example/relaybox
## Parsewell (primary, no pages listed yet)

### voice
Plain, technical, factual. Words to avoid: seamless, revolutionary, game-changing.

## Prior report (outputs/reports/2026/03/rival-intel-acme-api-2026-03-10.md), summary table

| Competitor | Frame | Signal | Type | Urgency | Source |
|---|---|---|---|---|---|
| Parsewell | primary | Launched "Parsewell Deliver", outbound webhooks with retries, aimed at SaaS teams | launch | High | https://parsewell.example.com/blog/deliver |

Coverage note in prior report: "Parsewell: not watched (no pages in competitors.md). Second week running with a High signal."

## competitor-watch change file knowledge/competitors/acme-api/changes/2026-03-11.json

```json
[
  {"competitor": "Hookline", "type": "pricing", "url": "https://hookline.example.com/pricing",
   "path": "tiers[1].price_monthly", "before": 99, "after": 49},
  {"competitor": "Hookline", "type": "pricing", "url": "https://hookline.example.com/pricing",
   "path": "tiers[1].included_events", "before": 500000, "after": 1000000},
  {"competitor": "Relaybox", "type": "github", "url": "https://github.com/relaybox-example/relaybox",
   "path": "stars", "before": 4210, "after": 4230}
]
```

## Direct check (web fetch of https://parsewell.example.com/changelog, 2026-03-11)

"2026-03-10: Parsewell Deliver is now generally available. Signed outbound webhooks, per-endpoint retries, and a hosted delivery log. Free up to 100,000 events."
