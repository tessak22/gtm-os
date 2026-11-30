# content-recycle eval case 1: quiet week in Quiver mode, every due stage already raised

Run facts:
- Run date: 2026-03-20. Product: acme-api. Store: quiver.
- Stages: 2w at 14+ days after publish_date, 6w at 42+, 3m at 90+. Formats in order: thread, community answer, docs snippet, short video script.

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams.

### voice
Warm, peer-to-peer, technical. Words to avoid: seamless, revolutionary.

## Published content (list_content, status published)
- "Retrying webhooks without waking up on-call", slug retrying-webhooks, published 2026-02-20 (28 days ago), https://acme-api.example.com/blog/retrying-webhooks
- "HMAC signatures for webhooks, explained", slug hmac-signatures, published 2026-03-12 (8 days ago), https://acme-api.example.com/blog/hmac-signatures

## Prior content-recycle reports
- 2026-03-06: retrying-webhooks, stage 2w, format thread.

The 6w stage for retrying-webhooks arrives at 42 days; hmac-signatures reaches 2w at 14 days. Nothing else is published.
