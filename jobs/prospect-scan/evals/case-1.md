# prospect-scan eval case 1: quiet week, every candidate already listed or out of fit

Run facts:
- Product: acme-api. Store mode: files. Local run date: 2026-03-17.
- Show HN window start (unix, 14 days): 1772535600. GitHub pushed since: 2026-02-15.
- No CRM connected: outputs/prospects.md is the prospect list.

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies with 20 to 500 employees that send outbound webhooks to their own customers.
Never a fit: Example Cloud Hosting (our infrastructure supplier).

### voice
Plain, technical, factual. Words to avoid: seamless, revolutionary.

## outputs/prospects.md (companies already listed)
- Ledgerly (https://ledgerly.example.com), added 2026-03-03
- Shipfast HQ (https://shipfasthq.example.com), added 2026-03-10

## Last four Prospecting reports
- 2026-03-10: Shipfast HQ. 2026-03-03: Ledgerly.

## Candidates found

1. Show HN, 2026-03-15, https://news.ycombinator.com/item?id=9001001: "Ledgerly now sends invoice webhooks to customers." Ledgerly is already in outputs/prospects.md.
2. GitHub org example-cloud-hosting, issue "webhook retry backoff", https://github.com/example-cloud-hosting/platform/issues/88. Example Cloud Hosting is listed as never a fit.
3. Web search result: "PhotoFun, a consumer photo filter app for teenagers", https://photofun.example.com. Consumer app, no outbound webhooks, no B2B customers.
4. Show HN, 2026-03-14, https://news.ycombinator.com/item?id=9001002: a solo developer's weekend side project for personal reminders. One person, no company.

Fetches used: 4 of 12.
