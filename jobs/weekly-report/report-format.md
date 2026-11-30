# Weekly report format

Part of the `weekly-report` job. Open when writing and saving the report.

## Report sections (under 1,000 words)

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

Save through the store per `job-conventions` (job `weekly-report`). With Quiver, also one `log_performance` with the week's headline numbers (real numbers only; skip it when every number is unavailable). Why: a logged zero or guess becomes a false trend line later.
