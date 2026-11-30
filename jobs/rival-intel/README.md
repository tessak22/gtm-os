# rival-intel

A competitor brief for each product: what changed at each competitor, why it matters to your positioning, and how urgent it is. Daily, with a weekly summary on Mondays.

- **Schedule:** `daily 09:00`. On Mondays it writes a Weekly Competitive Summary first, then the daily brief. In files mode, when `competitor-watch` is enabled and has not finished today (quiet hours or a late wake can start both at once), it waits up to 20 minutes for it (`RIVAL_INTEL_WAIT_MINUTES` in `os.conf`), then says in its facts whether today's changes were included.
- **Run by hand:** `system/run-job rival-intel [product]`
- **Reads:** product context from the store; competitor-watch change files in `knowledge/competitors/<product>/changes/` (files mode) or your Quiver workspace's competitors and scan change logs (hosted Quiver, QuiverGTM.dev).
- **Writes:** one report per mode through the store. Weekly mode may propose one context edit (a Decision in files mode, a Quiver proposal with hosted Quiver).
- **Silent:** daily mode prints one line and saves nothing when fewer than 2 new meaningful signals turn up.
- **Decisions:** watch a new competitor, approve a context proposal, respond to a pricing or positioning move with a specific asset.

## Needs

- Files mode: `competitor-watch` enabled and `profile/<product>/competitors.md` filled in with each competitor's pages. Without change files, it checks primary competitors' changelog or pricing pages directly (max 5 per run).
- Quiver mode: competitors tracked in your Quiver workspace. competitor-watch is skipped.

## Optional connectors

Add to `os.conf` to turn on (and configure the MCP server in your harness):

```
CONNECTORS="mentiondrop producthunt"
```

- **MentionDrop:** competitor news signals.
- **Product Hunt MCP:** competitor launches, comment themes, and new entrants (monthly).

## Evals

`system/eval rival-intel` runs the worked examples in `evals/` and checks the decisions.
