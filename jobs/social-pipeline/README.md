# social-pipeline

Every Thursday, turns last week's and this week's content into LinkedIn and X drafts, plus forum answers for real questions the content answers. Drafts only: you post.

## Schedule

`weekly 4 09:40` (Thursdays).

## What it needs

Content with dates:

- **Without Quiver:** markdown files in `outputs/drafts/` with front matter. `publish_date` is required; the rest are optional.

```
---
title: How we cut cold starts in half
publish_date: 2026-12-02
published: true
url: https://example.com/blog/cold-starts
slug: cold-starts
campaign: winter-launch
lane: Prove
---
```

- **With Quiver:** the content calendar in your Quiver workspace.

No content in the window means no session and one line: `social-pipeline <product>: nothing new (threshold 1).`

Forum answers use the newest `community-signals` reports, so turn that job on for them.

Optional: social analytics through a read-only connector, for a "last week's results" table. List the tool names in `os.conf`:

```
TOOLS_social_pipeline="mcp__your-social-tool__get_analytics"
```

## Output

One `Social drafts` report saved through the store, and one decision per draft:

```
- D1 | my-product | social-pipeline | Post the LinkedIn draft for "How we cut cold starts in half" this week? | recommend: yes | evidence: https://example.com/blog/cold-starts | artifact: outputs/reports/2026/12/social-pipeline-my-product-2026-12-03.md
```
