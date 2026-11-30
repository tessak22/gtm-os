# community-signals eval case 2: everything already seen, out of window, or off-audience

Run facts:
- Product: acme-api. Store mode: files. Local run date: 2026-03-12.
- 48-hour window start (unix): 1773133200 (2026-03-10T09:00:00Z).

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies (20 to 500 employees) who send outbound webhooks to their own customers.

### voice
Warm, peer-to-peer, technical. Words to avoid: seamless, revolutionary.

### sources
- Keywords: "webhook retries", "outbound webhooks", "Acme API"
- Subreddits: r/ExampleSaaS, r/ExampleBackend
- dev.to tags: webhooks

## Prior report URLs (community-signals-acme-api-2026-03-11.md)
- https://news.ycombinator.com/item?id=9000123
- https://www.reddit.com/r/ExampleBackend/comments/abc123/

## Memory seen check (system/memory seen community-signals acme-api <url>)
- https://news.ycombinator.com/item?id=9000123 -> seen (exit 0)
- https://www.reddit.com/r/ExampleBackend/comments/abc123/ -> seen (exit 0)
- every other URL below -> not seen (exit 1)

## Search results

1. HN comment, 2026-03-11, https://news.ycombinator.com/item?id=9000123
   Same thread as yesterday's report; one new upvote, no new replies.

2. Reddit r/ExampleBackend, 2026-03-11, https://www.reddit.com/r/ExampleBackend/comments/abc123/
   Same thread as yesterday's report; no new comments.

3. Reddit r/ExampleSaaS, 2026-03-11, https://www.reddit.com/r/ExampleSaaS/comments/def456/
   "What CRM do you all use for a 3-person agency?" (no engineering or webhook content)

4. dev.to, tag webhooks, published 2026-03-01, https://dev.to/example/webhooks-101
   Intro to webhooks for beginners (outside the 48-hour window).

5. Reddit r/ExampleBackend: request returned HTTP 403 for /new.json.
