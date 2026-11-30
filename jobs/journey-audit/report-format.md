# Journey audit report format

Part of the `journey-audit` job. Open when writing and saving the report.

## Ranking the fixes

Group friction points that share a cause. Rank groups by severity (Blocker, then Slow, then Rough), then by stage order (an early blocker loses everything after it), then by minutes lost. Keep the top five as fixes. Each fix says what to change, on which page, who usually owns it (docs, product, website, API), and which measured time it removes. A fix without a page and an owner is not a fix.

## Report (under about 12,000 characters)

Title: `Journey Audit YYYY-MM-DD`. Save through the store per `job-conventions` (job `journey-audit`; Quiver artifact tags `gtm-job`, `journey-audit`, the product).

```
# Journey Audit: <product>, YYYY-MM-DD (<full|delta>)

Overall: <n>/35 (last run <n>/35 on <date>, or "first walk")
Time to value (walked): <mm:ss from first page load to First Value exit>, or "stopped at <stage>: <step>"

| Stage | Score | Time | Benchmark | vs last run | Walked or carried |
One row per stage, all seven, in journey order.

## <Stage>          (one section per walked stage, in order)
- One line per check: pass or fail, with the URL
- Timing: page loads and waits

## Friction log
| # | Stage | What happened | Severity | URL |
A friction point that matches an open DX note says "matches DX note <date>: <title>".

## Claims checked
Each speed or ease claim from the context, with the measured number from the same start and stop.

## Top fixes
Numbered, ranked as above.

## Not walked
Stages or steps that need the person (sign-up, login, payment) and what would unlock them.

## Coverage
Pages read and their status (changed, unchanged, error), stages carried and from when, tools that failed.
```

## Decisions

```
- D1 | <product> | journey-audit | Add a task to <the fix, imperative> (<stage>, <severity>)? | recommend: yes | evidence: <page url where it happened> | artifact: <saved report path or URL>
```

- Recommend yes for every Blocker and any fix that removes more than two minutes before First Value.
- A claim the walk contradicts: files mode, a decision proposing the exact edit to `profile/<product>/product.md`; Quiver mode, `propose_context_update` with the measured time as the reason (never apply), then a decision pointing at it.
- Full mode only, when Onboarding Setup or First Value stopped at a sign-up or login: `Walk Onboarding Setup and First Value yourself this week with a test account, using the checks in this report?` Evidence: the sign-up page.
