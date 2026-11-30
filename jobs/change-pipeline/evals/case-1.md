# change-pipeline eval case 1: only internal changes merged

Run facts:
- Local run date: 2026-03-18. Product: acme-api. Store: files.
- Product repos: acme-example/acme-api acme-example/acme-node. Window: merged or published since 2026-03-17; changes already handled are left out.
- New changes (3): kind, repo, number or tag, date, url, title, labels or prerelease, files:
  pr | acme-example/acme-api | 512 | 2026-03-17 | https://github.com/acme-example/acme-api/pull/512 | ci: cache Go modules in the test workflow | ci | .github/workflows/test.yml
  pr | acme-example/acme-node | 88 | 2026-03-17 | https://github.com/acme-example/acme-node/pull/88 | chore(deps): bump vitest from 1.4.0 to 1.5.0 | dependencies | package.json, package-lock.json
  pr | acme-example/acme-api | 513 | 2026-03-18 | https://github.com/acme-example/acme-api/pull/513 | refactor: split the queue worker into two files, no behavior change | refactor | internal/queue/worker.go, internal/queue/retry.go

## Context (from system/store context acme-api)

### product
Acme API is a hosted webhook delivery API for SaaS engineering teams. It signs, queues, retries, and logs outbound webhooks.

### audience
Engineering leads and senior backend engineers at B2B SaaS companies (20 to 500 employees) who send outbound webhooks to their own customers.

### voice
Plain, technical, factual. Words to avoid: seamless, revolutionary.
