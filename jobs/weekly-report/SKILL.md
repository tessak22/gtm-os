---
name: weekly-report
description: "Monday weekly marketing report per product: one scorecard, facts only, week over week with a 4-week trend, plus signals from the week's job reports. Numbers come from optional read-only analytics connectors and the person's manual scorecard (outputs/weekly-numbers.md); when that is empty and no connector answers, the report still ships and raises a decision to fill it in. Saves one report through the store, ends with a Decisions block. Use for 'weekly marketing report', 'Monday report', 'weekly scorecard'."
---

# Weekly marketing report (Mondays)

Load `job-conventions` first and run its Step 0 for the product. Never silent: the report ships even when sources fail (say which).

## Inputs

- `product`: from the job facts.
- Windows, from the job facts: this week = the last full Monday to Sunday; last week = the 7 days before; 4-week trend = four full weeks ending this week.

## Data rules

- Missing = **unavailable**, never zero. Say which source failed.
- Every rate shows numerator, denominator, window: "28% (19 of 67 signups, Sep 28 to Oct 4)".
- Week over week as absolute and percent; percent only when last week is 10 or more.
- Facts only. No recommendations in the body (they go in Decisions).
- Label search numbers "provisional" if the window ended under 3 days ago, ad conversions under 7.
- Max 40 tool calls.

## Sources

1. **Manual scorecard.** The weekly numbers file named in the job facts (`outputs/weekly-numbers-<product>.md` or `outputs/weekly-numbers.md`). Read the `## Week of <this week's Monday>` section and the three before it. Each row is one metric; an empty Value cell is unavailable. Use the Source column as the metric's source. Never edit this file.
2. **Analytics connectors (optional, reads only).** Only the tools listed in the job facts. One bounded aggregate query per metric; state the definition next to any unclear number. Exclude internal and test accounts when the connector allows it, and say how. When a connector and the manual scorecard disagree, show the connector number and note the difference in Sources and gaps.
3. **The store.** Content calendar for this week and next and content published this week (files: `outputs/drafts/` front matter `publish_date` and `published`; Quiver: `get_content_calendar`, `list_content`), active campaigns (Quiver), tasks (`system/store tasks <product>` output or Quiver `get_this_week`).
4. **This week's job reports.** The week's reports from the other jobs (rival-intel, community-signals, prospect-scan, event-brief, social-pipeline, sponsorships, content-recycle): titles and summary lines only, through the store's prior-report path.

## Anomaly check

For each metric with both weeks available, a drop of 15% or more on a last-week base of 10 or more is an anomaly. Each anomaly gets a line at the top of the Headline and a decision.

## Report (under 1,000 words)

```
# Weekly Marketing Report: <Mon date> (<product>, week of <start> to <end>)

## Headline
Three lines: biggest changes, each a number with its change and source. Any 15%+ drop comes first.

## Scorecard
| Metric | This week | Last week | Change | 4-week trend |
One row per metric from the scorecard and connectors. Unavailable cells say "unavailable".

## Acquisition            (top sources, pages, search queries, only when a connector returned them)
## Shipped last week      (content published, with links)
## Signals                (2 or 3 facts from the week's job reports, each linked)
## This week              (calendar and planned items)
## Sources and gaps       (each source used, each that failed or was empty, and why)
```

Save through the store per `job-conventions` (job `weekly-report`). With Quiver, also one `log_performance` with the week's headline numbers (real numbers only; skip it when every number is unavailable).

## Decisions

- **Numbers missing.** When the job facts say the weekly numbers file is empty for this week and no connector returned numbers, raise this first:

```
- D1 | <product> | weekly-report | Fill in outputs/weekly-numbers.md for the week of <Monday>, then rerun weekly-report? | recommend: yes | evidence: outputs/weekly-numbers.md | artifact: <saved report path or URL>
```

  Use the exact file path from the job facts. On a yes, the morning skill opens the file for the person and, once they say it is filled in, reruns `FORCE=1 system/run-job weekly-report <product>`.
- **Anomalies.** One decision per anomaly, worded around a concrete next step, ordered by largest percentage drop:

```
- D2 | <product> | weekly-report | Add a task to investigate the 55% week-over-week drop in activation (6 of 79 new accounts, from 12 of 71)? | recommend: yes | evidence: <source link for that metric> | artifact: <saved report path or URL>
```

- Otherwise only where a number crosses a line the person would act on: a target off pace, a source broken two weeks running, an open decision from the week's job reports still pending. Evidence is the metric's source or the job report.
