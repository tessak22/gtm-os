---
name: weekly-report
description: "Monday weekly marketing report per product: the Five Key Numbers, one milestone metric per developer journey stage (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy), conversion between stages, and time to value, week over week with a 4-week trend, plus signals from the week's job reports. Numbers come from optional read-only analytics connectors and the person's manual scorecard (outputs/weekly-numbers.md); when that is empty and no connector answers, the report still ships and raises a decision to fill it in. Saves one report through the store, ends with a Decisions block. Use for 'weekly marketing report', 'Monday report', 'weekly scorecard'."
---

# Weekly marketing report (Mondays)

Load `job-conventions` first and run its Step 0 for the product. Never silent: the report ships even when sources fail (say which). Why: a missing report hides that a source broke.

## Inputs

- `product`: from the job facts.
- Windows, from the job facts: this week = the last full Monday to Sunday; last week = the 7 days before; 4-week trend = four full weeks ending this week.

## What the scorecard holds

Three blocks, in this order, defined in [metrics.md](metrics.md):

1. **The Five Key Numbers:** new developers from new accounts, average product usage per developer, developers running in production, developers from mid-market to enterprise accounts, total developers in the community.
2. **The journey:** one milestone metric for each of the seven stages, in journey order with these names (`skills/job-conventions/journey.md`), and the conversion from each stage to the next.
3. **Time to value:** median and 75th percentile, signup to First Value.

Why: these show whether developers arrive, get value, and stay.

## Data rules

- Missing = **unavailable**, never zero. Say which source failed. Why: a zero reads as a real collapse.
- Every rate shows numerator, denominator, window: "28% (19 of 67 signups, Sep 28 to Oct 4)". Why: a bare percent hides the base and the week.
- Week over week as absolute and percent; percent only when last week is 10 or more. Why: on small numbers a percent swing is noise.
- A stage with no number stays "unavailable"; never fill it in from the stages around it. Why: interpolating invents a conversion rate.
- Label each conversion by how it was measured: "cohort" (from a connector, per [metrics.md](metrics.md)) or "weekly flow" (this week's counts, manual scorecard). Why: the two are not comparable.
- Facts only. Recommendations go in Decisions. Why: prose never gets a yes or no.
- Label search numbers "provisional" if the window ended under 3 days ago, ad conversions under 7. Why: they keep filling in.
- Max 40 tool calls. Why: keeps a run bounded.

## Sources

1. **Manual scorecard.** The weekly numbers file named in the job facts. Read the `## Week of <this week's Monday>` section and the three before it. An empty Value cell is unavailable; the Source column is the metric's source. Never edit this file. Why: it is the person's own record.
2. **Analytics connectors (optional, reads only).** Only the tools listed in the job facts. Why: a report can never change the person's analytics setup. Follow [metrics.md](metrics.md) for the queries. When a connector and the scorecard disagree, show the connector number and note the difference in Sources and gaps.
3. **The store.** This week's and next week's calendar and published content (files: `outputs/drafts/` front matter; Quiver: `get_content_calendar`, `list_content`), campaigns (Quiver), tasks (`system/store tasks <product>` or `get_this_week`).
4. **This week's job reports.** Titles and summary lines only, through the store's prior-report path. The newest journey-audit report gives the walked time to value; show it beside the measured one, labeled.
5. **Targets and revenue.** Targets from `profile/<product>/strategy.md` (Quiver: the `Strategy and Targets` artifact); revenue influence only from a CRM connector in the facts. Both per [metrics.md](metrics.md). Why: unsourced targets mislead.

## Anomaly check

For each metric with both weeks available, a drop of 15% or more on a last-week base of 10 or more is an anomaly. So is a stage conversion that falls 10 or more points on a base of 30 or more. Each anomaly gets a line at the top of the Headline and a decision.

## Report

Under 1,000 words, in the sections and order [report-format.md](report-format.md) gives. Save through the store per `job-conventions` (job `weekly-report`).

## Decisions

- **Numbers missing.** When the job facts say the weekly numbers file is empty for this week and no connector returned numbers, raise this first (exact format, since code parses it):

```
- D1 | <product> | weekly-report | Fill in outputs/weekly-numbers.md for the week of <Monday>, then rerun weekly-report? | recommend: yes | evidence: outputs/weekly-numbers.md | artifact: <saved report path or URL>
```

  Use the exact file path from the job facts. Why: products can have their own numbers file.
- **Anomalies.** One decision per anomaly, around a concrete next step, largest drop first, with the wording in [report-format.md](report-format.md).
- **No milestone events.** When four or more stages are unavailable two weeks running, one decision: run the tracking-plan skill. Why: without events the journey cannot be measured.
- Otherwise only where a number crosses a line the person would act on. Evidence is the metric's source or the job report.

## Which note to open for which task

| Task | Open |
|---|---|
| Definitions, connector queries, conversion, and time to value | [metrics.md](metrics.md) |
| Writing and saving the report (sections, decisions, `log_performance`) | [report-format.md](report-format.md) |
| Checking your report before you finish | [expectations.md](expectations.md) |
| Seeing the blank weekly numbers form the person fills in | [weekly-numbers.template.md](weekly-numbers.template.md) |
