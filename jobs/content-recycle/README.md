# content-recycle

Every Friday, finds published pieces that reached 2 weeks, 6 weeks, or 3 months since they went live, and drafts each again in a format it has not used yet: an X or LinkedIn thread, a community answer, a docs snippet, or a short video script. Best performers first, at most 3 a week. Drafts only.

## Schedule

`weekly 5 09:25` (Fridays).

## What it needs

Published content:

- **Without Quiver:** files in `outputs/drafts/` with front matter `published: true` and `publish_date`. Optional: `slug` (defaults to the file name), `url`, and `score` (any number; higher recycles first).

```
---
title: How we cut cold starts in half
publish_date: 2026-10-14
published: true
url: https://example.com/blog/cold-starts
score: 12
---
```

- **With Quiver:** published content in your Quiver workspace; prior reports record which stages were done.

Without Quiver, the job remembers which stages and formats it raised in `state/content-recycle/<product>.tsv`. It records them only after a successful run, so a failed run tries again next week. Nothing due means no session and one line: `content-recycle <product>: nothing new (threshold 1).`

Community answers use the newest `community-signals` reports when that job is on.

## Output

One `Recycle Drafts` report saved through the store, and one decision per piece:

```
- D1 | my-product | content-recycle | Post the thread recycle of "How we cut cold starts in half" (6w)? | recommend: yes | evidence: https://example.com/blog/cold-starts | artifact: outputs/reports/2026/11/content-recycle-my-product-2026-11-27.md
```
