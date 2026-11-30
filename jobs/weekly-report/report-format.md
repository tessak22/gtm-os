# Weekly report format

Part of the `weekly-report` job. Open when writing and saving the report.

## Report sections (under 1,000 words)

```
# Weekly Marketing Report: <Mon date> (<product>, week of <start> to <end>)

## Headline
Three lines: biggest changes, each a number with its change and source. Any anomaly comes first.

## Five Key Numbers
| Number | This week | Last week | Change | 4-week trend |
Five rows, in the order of metrics.md. Unavailable cells say "unavailable".

## Developer journey
| Stage | Milestone event | This week | Last week | Conversion to next stage | 4-week trend |
Seven rows, Discovery to Advocacy. Conversion shows numerator, denominator, and "cohort" or "weekly flow".

## Time to value
Median and 75th percentile (measured), and the newest walked time from journey-audit, each labeled.

## Targets                (only when strategy.md has targets: measure, value, target, the period it names)
## Revenue influence      (only with a CRM connector: coverage, then opportunities and pipeline touched; else one "unavailable" line)
## Acquisition            (top sources, pages, search queries, only when a connector returned them)
## Shipped last week      (content published, with links)
## Signals                (2 or 3 facts from the week's job reports, each linked)
## This week              (calendar and planned items)
## Sources and gaps       (each source used, each that failed or was empty, and why)
```

## Decision wording

A stage count that dropped and the conversion into that stage that dropped with it are one anomaly: raise one decision that names both. Why: two lines for one cause make the person answer twice.

```
- D2 | <product> | weekly-report | Add a task to investigate the drop in Onboarding Setup to First Value conversion (22% of 79, from 34% of 71)? | recommend: yes | evidence: <source link for that metric> | artifact: <saved report path or URL>
- D3 | <product> | weekly-report | Run the tracking-plan skill to define milestone events for the stages with no numbers? | recommend: yes | evidence: <weekly numbers file or connector> | artifact: <saved report path or URL>
```

Save through the store per `job-conventions` (job `weekly-report`). With Quiver, also one `log_performance` with the week's Five Key Numbers and time to value (real numbers only; skip it when every number is unavailable). Why: a logged zero or guess becomes a false trend line later.
