# feedback-loop eval case 1: a Wednesday with no new sources and nothing shipped

Run facts:
- Local run date: 2026-03-18. Product: acme-api. Store: files. Not Monday: no trends today.
- Capture window starts: 2026-03-17 (sources already marked seen are skipped).
- Connectors: none configured (meeting notes and tracker status come only from files and gh).
- Knowledge inbox files not yet captured by feedback-loop: 0 file(s)
- DX notes: no open sections in knowledge/dx-notes.md that are not captured yet.
- New issues in feedback repos since 2026-03-17: acme-example/acme-feedback: (none)
- Feedback records in outputs/feedback/acme-api/ (status, type, theme, date, work, public, file, title):
  offered | dx | retry-after-header-ignored | 2026-03-02 | none | yes | 2026-03-02-retry-after.md | Feedback: Retries ignore Retry-After
  kept | idea | dashboard-dark-mode | 2026-03-05 | none | no | 2026-03-05-dark-mode.md | Feedback: Dark mode for the dashboard
- Routed work checked with gh (result, file, work): (no routed records with GitHub work)

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies (20 to 500 employees) who send outbound webhooks to their own customers.

### voice
Plain, technical, factual. Words to avoid: seamless, revolutionary.
