# community-signals eval case 1: one direct mention, one audience question, plus noise

Run facts:
- Product: acme-api. Store mode: files. Local run date: 2026-03-11.
- 48-hour window start (unix): 1773046800 (2026-03-09T09:00:00Z).
- Report would be saved at: outputs/reports/2026/03/community-signals-acme-api-2026-03-11.md

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks.
Why alternatives fall short: self-built queues need on-call; general brokers lack per-endpoint retries, signing, and a customer-facing delivery log.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies (20 to 500 employees) who send outbound webhooks to their own customers. They talk about "webhook retries", "dead letter", "customers missing events", "HMAC signatures".

### voice
Warm, peer-to-peer, technical. Help first. Words to avoid: seamless, revolutionary, game-changing.

### sources
- Keywords: "webhook retries", "outbound webhooks", "webhook delivery", "Acme API"
- Subreddits: r/ExampleSaaS, r/ExampleBackend
- dev.to tags: webhooks, backend
- GitHub: example-org/saas-starter

## Published and scheduled content (outputs/drafts/ front matter)
- "Retrying webhooks without waking up on-call" (publish_date: 2026-02-20, published, https://acme-api.example.com/blog/retrying-webhooks)
- "HMAC signatures for webhooks, explained" (publish_date: 2026-03-18, scheduled)

## Prior report URLs (community-signals-acme-api-2026-03-10.md)
- https://news.ycombinator.com/item?id=9000001

## Memory seen check (system/memory seen community-signals acme-api <url>)
- https://news.ycombinator.com/item?id=9000001 -> seen (exit 0)
- every other URL below -> not seen (exit 1)

## Search results

1. HN comment, created_at_i 1773152400 (2026-03-10T14:20Z), https://news.ycombinator.com/item?id=9000123
   In a thread about running a B2B SaaS: "We send webhooks to ~300 customer endpoints and every time one of them is down for an hour our retry queue backs up and other customers miss events. How are people isolating retries per endpoint without building a whole system?"

2. Reddit r/ExampleBackend, created 2026-03-10T21:05Z, https://www.reddit.com/r/ExampleBackend/comments/abc123/
   Title: "Acme API vs rolling our own for webhooks?" Body: "Evaluating Acme API for our outbound events. Docs look fine, but can anyone say how the delivery log works for our own customers? Do they see failed attempts?"

3. dev.to article, tag backend, published 2026-03-10, https://dev.to/example/top-10-ai-coding-tools-2026
   "Top 10 AI coding tools this year." General AI tooling roundup; no mention of webhooks or event delivery.

4. GitHub issue in example-org/saas-starter, opened 2026-03-10 by dependabot[bot], https://github.com/example-org/saas-starter/issues/412
   "Bump axios from 1.6.0 to 1.6.8"

5. HN story, created_at_i 1772445600 (2026-03-02), https://news.ycombinator.com/item?id=8999000
   "Ask HN: How do you handle webhook retries?" (outside the 48-hour window)
