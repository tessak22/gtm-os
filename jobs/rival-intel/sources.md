# Sources: competitor frame and signals

Steps 1 and 3 of rival-intel in detail.

## Step 1: Competitor frame, by mode

**Files mode** (`GTM_STORE_MODE=files`):
- The `competitors` section of the context lists each competitor and its watched pages (homepage, pricing, changelog, docs, blog, careers, GitHub, social).
- `competitor-watch` runs before this job and writes one change file per run: `knowledge/competitors/<product>/changes/<date>.json`. Each holds every field-level change from that run: competitor, page type, URL, field path, before, after. Read the files whose date falls inside the window (the run facts list the newest ones).
- The latest snapshot per page is `knowledge/competitors/<product>/<competitor-slug>/<type>.json`. Read it when a diff needs surrounding context.
- No change files yet (first run, or competitor-watch is not enabled): say so in Coverage and fall back to Step 3's direct check for every primary competitor.

**Quiver mode** (`GTM_STORE_MODE=quiver`), on the product's workspace:
- `list_competitors`: the tracked list, last scan, what changed, brief artifact id.
- `get_competitive_intel`: scan cadence. If it is `off`, say so in Coverage; do not change it.
- `get_competitor` for each competitor scanned inside the window: field-level before and after.
- Never call `run_competitor_scan`, `add_competitor`, `update_competitor`, `remove_competitor`, or `set_competitive_intel`. Raise a Decision instead.

Group everything by the frames in the context's competitive landscape.

## Step 3: Pull signals

1. The change files (files mode) or Quiver change logs (quiver mode) from Step 1, filtered to the window.
2. Optional connectors, only when their tools are in this session:
   - MentionDrop `get_competitor_signals` for competitors in the landscape (product news only). Read only.
   - Product Hunt (read only): `search_products` for each competitor name in the window; for a hit, `get_launch` and `get_launch_context` (rank, upvotes, comment themes) and `get_product_profile` (reviews, makers, funding). Once a month, `get_alternatives` on the product to spot new entrants not in the competitor list; list new names in Coverage and raise a "watch <name>?" decision. Never call any launch, submit, update, ad, or feedback tool.
3. Direct check for primary-frame competitors that are not watched (no pages listed in files mode, not tracked in Quiver) or had no signal: one web fetch of the changelog or pricing page each, max 5 per run. List them in Coverage as "not watched."
