# rival-intel eval case 2: daily mode, only noise and already-reported items

Run facts:
- Product: acme-api. Store mode: files. Mode: DAILY. Local run date: 2026-03-12 (Thursday).
- Daily window: 2026-03-11T09:00:00Z to 2026-03-12T09:00:00Z.

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks.
Positioning statement: Acme API is the webhook delivery layer for SaaS teams that want reliable outbound events without running their own queue.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies with 20 to 500 employees.

### competitors
## Hookline (primary)
- pricing: https://hookline.example.com/pricing
- docs: https://hookline.example.com/docs
## Relaybox (primary)
- github: https://github.com/relaybox-example/relaybox
- careers: https://relaybox.example.com/careers

### voice
Plain, technical, factual. Words to avoid: seamless, revolutionary.

## Prior report (outputs/reports/2026/03/rival-intel-acme-api-2026-03-11.md), summary table

| Competitor | Frame | Signal | Type | Urgency | Source |
|---|---|---|---|---|---|
| Hookline | primary | Growth tier cut from $99 to $49 a month, included events doubled to 1M | pricing | High | https://hookline.example.com/pricing |
| Parsewell | primary | Parsewell Deliver generally available, free up to 100,000 events | launch | High | https://parsewell.example.com/changelog |

## competitor-watch change file knowledge/competitors/acme-api/changes/2026-03-12.json

```json
[
  {"competitor": "Relaybox", "type": "github", "url": "https://github.com/relaybox-example/relaybox",
   "path": "stars", "before": 4230, "after": 4240},
  {"competitor": "Hookline", "type": "docs", "url": "https://hookline.example.com/docs",
   "path": "nav[3].label", "before": "API Reference", "after": "API reference"},
  {"competitor": "Relaybox", "type": "careers", "url": "https://relaybox.example.com/careers",
   "path": "open_roles_count", "before": 6, "after": 0},
  {"competitor": "Hookline", "type": "pricing", "url": "https://hookline.example.com/pricing",
   "path": "tiers[1].price_monthly", "before": 99, "after": 49}
]
```

Note: the Relaybox careers page returned an empty roles list this run; last week's snapshot listed the same 6 roles, all still linked from the homepage.
