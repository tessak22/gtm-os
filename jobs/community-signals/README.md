# community-signals

Daily community listening for each product: conversations on Hacker News, Reddit, GitHub, and dev.to from people who fit your audience, with short reply drafts you post yourself.

- **Schedule:** `daily 09:10`
- **Run by hand:** `system/run-job community-signals [product]`
- **Reads:** product context from the store, including the sources section (keywords, subreddits, dev.to tags, GitHub repos); your scheduled and published content; the prior report.
- **Searches:** HN Algolia, Reddit JSON, the dev.to API, and `gh search` (read only), over a 48-hour window. No keys needed.
- **Dedupes:** `system/memory seen` and `mark-seen`, so a thread shows up once.
- **Writes:** one report through the store, up to 3 research entries (`knowledge/inbox/`, or Quiver research with hosted Quiver), and seen marks in memory.
- **Silent:** one line and no report when fewer than 2 new, relevant signals turn up.
- **Decisions:** one per reply worth posting today, plus at most one product request worth an issue.

## Needs

Fill in `profile/<product>/sources.md` (files mode) with the places your audience talks and the words they use. With hosted Quiver (QuiverGTM.dev), the same comes from your workspace context.

## Optional connectors

Add to `os.conf` to turn on (and configure the MCP server in your harness):

```
CONNECTORS="mentiondrop producthunt"
```

- **MentionDrop:** mentions and pain signals across more sites.
- **Product Hunt MCP:** comment threads on launches where your audience asks about the problem you solve.

## Evals

`system/eval community-signals` runs the worked examples in `evals/` and checks the decisions.
