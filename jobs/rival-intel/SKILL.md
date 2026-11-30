---
name: rival-intel
description: "Daily or weekly competitor intelligence for one product: competitor-watch diffs (files mode) or hosted Quiver's watched competitors and scan change logs (quiver mode) are the primary signal, framed by the competitive landscape in the product context. Dedupes against the prior report, saves a Rival Intel report through the store, ends with a Decisions block. Use for 'rival intel', 'competitor digest', 'weekly competitive summary'. Competitor moves only; community talk belongs to community-signals."
---

# Rival intel

Load `job-conventions` first and run its Step 0 (`system/store context <product>`). The product, its positioning, audience, competitors, voice, and words to avoid all come from that context. This skill names none of them. Why: one skill serves every product, and the context is the only place those facts are kept current.

## Inputs

- `product`: one product from `os.conf` (the runner passes it as `GTM_PRODUCT`).
- `mode`: `daily` (24-hour window, silent below 2 new meaningful signals) or `weekly` (7-day window, never silent; a quiet week is one line). The runner says which; on Mondays it is weekly first, then daily.
- Windows come from the run facts at the end of the prompt. Use them instead of computing your own. Why: every job in a run then agrees on the same window, and reruns cover the same span.

## Step 1: Competitor frame

The competitor list and its frames (primary, secondary, adjacent, or however the context groups them) come only from the store context. Never take a competitor list from this skill, an older report, or memory. Why: lists change; a stale list watches the wrong companies and misses new ones.

Files mode reads competitor-watch change files; Quiver mode reads the tracked competitors and their change logs. The exact files and calls are in [sources.md](sources.md).

- Never call `run_competitor_scan`, `add_competitor`, `update_competitor`, `remove_competitor`, or `set_competitive_intel`. Raise a Decision instead. Why: what to watch, and how often, costs money and is the person's call.
- Group everything by the frames in the context's competitive landscape. Why: the frames say how close each rival is, which sets how much a move matters.

## Step 2: Prior report

Read the newest prior report for this job through the store (`system/store prior-report <product> rival-intel` in files mode; `list_artifacts` and `get_artifact` in quiver mode). Daily: the newest Rival Intel report (plus a same-day Weekly Competitive Summary on Mondays). Weekly: the previous Weekly Competitive Summary. Skip anything already reported unless there is a new development. Use the prior report only to dedupe. Why: repeats waste the person's attention, and old framing should not carry into today's facts.

## Step 3: Pull signals

Change files or Quiver change logs first, then optional connectors (MentionDrop, Product Hunt, read only), then a direct check of unwatched primary competitors. Details in [sources.md](sources.md).

- Direct checks: max 5 web fetches per run. Why: keeps the run short and the fetch load on competitor sites light.
- Connectors are read only. Never call any Product Hunt launch, submit, update, ad, or feedback tool. Why: jobs draft and propose; they never act in public or spend.

## Step 4: Filter

Meaningful: pricing, hero messaging, positioning or category claims, new features or endpoints, deprecations, sales or GTM hiring, distribution moves (integrations, marketplaces, partnerships), launches aimed at the product's audience.

Not meaningful: data format artifacts, metric drops to 0, label swaps, star or follower rounding, minor nav changes, intermediate scanner revisions (report the net change across a two-hour window). competitor-watch already drops most of these; drop any that remain. Why: scanner noise looks like change and buries the moves that matter.

New = not in the prior report (or a new development on something that was). Count only new, meaningful signals against the silent threshold. Why: the threshold measures news, not activity.

## Step 5: Report

Use the template in [report-format.md](report-format.md). Daily mode with fewer than 2 new meaningful signals: only the silent line, no report. Why: a daily report with nothing in it trains the person to skip the report.

## Step 6: Write back

- Save through the store per `job-conventions` (title `Rival Intel YYYY-MM-DD`, weekly `Weekly Competitive Summary YYYY-MM-DD`; quiver mode artifact type `competitor_analysis`).
- Weekly only, at most one context proposal, when a signal shows the competitive landscape or "why alternatives fall short" in the context is factually out of date: in quiver mode `propose_context_update` (complete field value, source URL as rationale, never apply); in files mode a Decision line proposing the exact edit to `profile/<product>/competitors.md` or `product.md`. Why: positioning changes are the person's decision, and one well-sourced proposal a week is easy to review.

## Decisions

Typical items:
- Watch an unwatched primary-frame competitor that had High signals two weeks running (the person adds it to `profile/<product>/competitors.md` or in Quiver; the job never does).
- Approve the context proposal.
- Respond to a pricing or positioning move with a specific asset (a comparison page, a docs update, a post).

Evidence is the competitor's page, never the report. Why: the person should check the source itself before acting.

## Which note to open for which task

| Task | Open |
|---|---|
| Reading competitor changes in files or Quiver mode, connectors, and direct checks | [sources.md](sources.md) |
| Writing the report | [report-format.md](report-format.md) |
| Checking your report before you finish | [expectations.md](expectations.md) |
