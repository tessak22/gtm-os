---
name: rival-intel
description: "Daily or weekly competitor intelligence for one product: competitor-watch diffs (files mode) or hosted Quiver's watched competitors and scan change logs (quiver mode) are the primary signal, framed by the competitive landscape in the product context. Dedupes against the prior report, saves a Rival Intel report through the store, ends with a Decisions block. Use for 'rival intel', 'competitor digest', 'weekly competitive summary'. Competitor moves only; community talk belongs to community-signals."
---

# Rival intel

Load `job-conventions` first and run its Step 0 (`system/store context <product>`). The product, its positioning, audience, competitors, voice, and words to avoid all come from that context. This skill names none of them.

## Inputs

- `product`: one product from `os.conf` (the runner passes it as `GTM_PRODUCT`).
- `mode`: `daily` (24-hour window, silent below 2 new meaningful signals) or `weekly` (7-day window, never silent; a quiet week is one line). The runner says which; on Mondays it is weekly first, then daily.
- Windows come from the run facts at the end of the prompt. Use them instead of computing your own.

## Step 1: Competitor frame

The competitor list and its frames (primary, secondary, adjacent, or however the context groups them) come only from the store context. Never take a competitor list from this skill, an older report, or memory.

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

## Step 2: Prior report

Read the newest prior report for this job through the store (`system/store prior-report <product> rival-intel` in files mode; `list_artifacts` and `get_artifact` in quiver mode). Daily: the newest Rival Intel report (plus a same-day Weekly Competitive Summary on Mondays). Weekly: the previous Weekly Competitive Summary. Skip anything already reported unless there is a new development. Use the prior report only to dedupe.

## Step 3: Pull signals

1. The change files (files mode) or Quiver change logs (quiver mode) from Step 1, filtered to the window.
2. Optional connectors, only when their tools are in this session:
   - MentionDrop `get_competitor_signals` for competitors in the landscape (product news only). Read only.
   - Product Hunt (read only): `search_products` for each competitor name in the window; for a hit, `get_launch` and `get_launch_context` (rank, upvotes, comment themes) and `get_product_profile` (reviews, makers, funding). Once a month, `get_alternatives` on the product to spot new entrants not in the competitor list; list new names in Coverage and raise a "watch <name>?" decision. Never call any launch, submit, update, ad, or feedback tool.
3. Direct check for primary-frame competitors that are not watched (no pages listed in files mode, not tracked in Quiver) or had no signal: one web fetch of the changelog or pricing page each, max 5 per run. List them in Coverage as "not watched."

## Step 4: Filter

Meaningful: pricing, hero messaging, positioning or category claims, new features or endpoints, deprecations, sales or GTM hiring, distribution moves (integrations, marketplaces, partnerships), launches aimed at the product's audience.

Not meaningful: data format artifacts, metric drops to 0, label swaps, star or follower rounding, minor nav changes, intermediate scanner revisions (report the net change across a two-hour window). competitor-watch already drops most of these; drop any that remain.

New = not in the prior report (or a new development on something that was). Count only new, meaningful signals against the silent threshold.

## Step 5: Report

```
# Rival intel: YYYY-MM-DD   (weekly: "Weekly competitive summary: week of YYYY-MM-DD")

Window: <start> to <end> | Product: <product> | Sources: <used>

## <Competitor>: <signal> (<date>)
- What changed: <before and after, source URL>
- Relevance: <one factual line tied to the positioning statement in the context>
- Urgency: High | Medium | Watch

## Summary
| Competitor | Frame | Signal | Type | Urgency | Source |

## Coverage
```

Weekly adds `## Moves this week by frame` (one short factual paragraph per frame) before Summary.

Daily mode with fewer than 2 new meaningful signals: no report, no Decisions block, only the silent line from `job-conventions` (`rival-intel <product>: nothing new (threshold 2).`).

## Step 6: Write back

- Save through the store per `job-conventions` (title `Rival Intel YYYY-MM-DD`, weekly `Weekly Competitive Summary YYYY-MM-DD`; quiver mode artifact type `competitor_analysis`).
- Weekly only, at most one context proposal, when a signal shows the competitive landscape or "why alternatives fall short" in the context is factually out of date: in quiver mode `propose_context_update` (complete field value, source URL as rationale, never apply); in files mode a Decision line proposing the exact edit to `profile/<product>/competitors.md` or `product.md`.

## Decisions

Typical items:
- Watch an unwatched primary-frame competitor that had High signals two weeks running (the person adds it to `profile/<product>/competitors.md` or in Quiver; the job never does).
- Approve the context proposal.
- Respond to a pricing or positioning move with a specific asset (a comparison page, a docs update, a post).

Evidence is the competitor's page, never the report.
