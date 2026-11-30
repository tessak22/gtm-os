---
name: content-performance
description: "Log how each published piece did over the last 7 days, per piece and per channel: pageviews and visitors by UTM source from the person's analytics tool (if connected) or numbers they paste in, plus social numbers when a connector returns them. Writes one metric snapshot per piece through the store (hosted Quiver log_content_metrics, or a dated report in files mode) and suggests at most two follow-up pieces where one channel clearly outperformed. Never fabricates a number. Use for 'how did our posts do', 'log content metrics', 'content performance this week'."
---

# Content performance

A weekly look at how published content performed, logged so later decisions (what to recycle, where to distribute) rest on real numbers. Facts, not opinions. Never fabricate, estimate, or round a number you did not get from a source. Why: these numbers steer what gets recycled and where it gets distributed; a made-up number steers those choices wrong.

## Step 0: context

`system/store context <product>` for the product and audience. Stop and pass the message on if it exits 3 or 4.

## Step 1: get the numbers

Use the first source that works, and say which one you used. Why: numbers from different tools do not compare, so the reader needs to know where these came from.

1. **An analytics connector** the person set up (see `docs/connectors.md`): last 7 days of pageviews and unique visitors per page, broken down by `utm_source` (or referrer when there is no UTM). Read-only queries only. Why: this skill reports; it has no reason to change the analytics setup.
2. **Numbers the person pastes or exports** (a CSV, a screenshot of the dashboard, a table).
3. **Nothing available:** stop. Print `content-performance: no analytics source, nothing logged.` and raise one decision asking the person to connect an analytics tool or paste last week's numbers.

If the analytics tool only counts visitors who accepted analytics cookies, every count is a floor. Say so once in the notes. Why: otherwise the counts read as total traffic.

Optional: social numbers (impressions, reactions, shares) from a connected social or scheduling tool, matched to pieces by link. Skip quietly if it errors, and note it. Why: social numbers are optional, so a failure should not stop the log, but the gap should be visible.

## Step 2: match numbers to pieces

- The list of published pieces: hosted Quiver content with a publish date in the past; files mode, files in `outputs/drafts/` with `published: true` or a past `publish_date`.
- Match by slug or URL path. List any page with traffic that matches no piece.

## Step 3: log

For each piece with at least one pageview:

- **Hosted Quiver:** one `log_content_metrics` with the slug, pageviews (sum), unique visitors (sum), social shares only when a connector returned a real number, and notes: `<source> 7d to <date>. By channel (visitors): devto 4, hn 12, direct 30, ...`.
- **Files mode:** one report saved with `system/store save-report <product> content-performance <file>`: a table with piece, pageviews, visitors, best channel, and the per-channel breakdown, plus the source and date range.

Never log a field you did not get from a source. Why: a logged zero or guess looks like a real measurement later.

## Step 4: output

Print one line: `content-performance: logged <n> pieces; top by visitors: <slug> (<n>, best channel <c>), ...`

Raise a decision only when a piece's best channel brought more visitors than its direct traffic. At most two, in the exact format from `skills/job-conventions/SKILL.md`. Why: only a clear channel win is worth the person's attention, and the morning queue parses the format.

```
- D1 | <product> | content-performance | Draft another <best channel> piece from "<title>"? | recommend: yes | evidence: <post url> | artifact: <report or none>
```
