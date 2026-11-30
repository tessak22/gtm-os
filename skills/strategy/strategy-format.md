# The strategy file

Part of the `strategy` skill. Files mode writes `profile/<product>/strategy.md`; Quiver mode saves the same text as the `Strategy and Targets` artifact. Keep the headings and the table columns: `weekly-report` and `leadership-report` read them.

```
# Strategy and targets

Written: YYYY-MM-DD
Company stage: <pre-launch | early | growth | scale>
Why this stage: <one or two sentences, with the numbers behind it>

## Targets

| Measure | Baseline | Baseline source | 30-day target | 90-day target | 365-day target |
|---|---|---|---|---|---|
| <a Five Key Number or a journey measure, named as the reports name it> | <number or unavailable> | <report path or URL> | <number or blank> | <number or blank> | <number or blank> |

## Bets

- <what the team will do>. Moves: <measure>. Check: <when the result shows, for example "the March monthly report">.

## Not this stage

- <work the team chose not to do yet, and why>
```

Rules for the table:

- Measure names match the report rows: the five names in `jobs/weekly-report/metrics.md`, "<Stage> to <next stage> conversion", "Median time to value (hours)", "Journey audit score", or a count the person tracks by hand (say where).
- A blank target cell means no target for that period. The reports show "target: unknown" there.
- Targets count from the Written date. Changing the Written date restarts every target in the table, so on a rerun confirm or reset each row with the person before you change it. Keep the old file in git history.
