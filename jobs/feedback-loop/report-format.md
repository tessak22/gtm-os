# Feedback loop report format

Part of the `feedback-loop` job. Title: `Feedback Loop YYYY-MM-DD`. Save through the store per `job-conventions` (job `feedback-loop`; Quiver tags `gtm-job`, `feedback-loop`, the product). Under about 12,000 characters.

```
# Feedback Loop: <product>, YYYY-MM-DD

## Captured
| Record | Type | Theme | Source |      (new records today; sources skipped and why, in one line)

## Route
One "Draft issue" block per offered theme (format in route-and-close.md), plus voices that joined routed themes.

## Close
One block per shipped theme: the work link, then each reply draft in plain text with the thread URL above it.
Closed, not shipped: one line each.

## Trends                (Mondays only)
| Theme | Total | This week | Prior week | Last seen | Rising |
Rising themes first. Then ideas kept this week, and open work by theme with its status.

## Coverage
Sources read, connectors used or missing, anything unreachable.
```

## Decisions

```
- D1 | <product> | feedback-loop | File the drafted bug issue "<title>" in your tracker? | recommend: yes | evidence: <public source URL, or the record path> | artifact: <saved report path or URL>
- D2 | <product> | feedback-loop | Post the drafted reply on <issue URL> now that the fix shipped? | recommend: yes | evidence: <issue URL> | artifact: <saved report path or URL>
- D3 | <product> | feedback-loop | Send the drafted follow-up to whoever raised "<title>" now that it shipped? | recommend: yes | evidence: <work URL> | artifact: <saved report path or URL>
- D4 | <product> | feedback-loop | Share this week's feedback trends with your product team? | recommend: yes | evidence: <newest record on the top rising theme> | artifact: <saved report path or URL>
```

Recommend yes for a reproducible bug, a concrete docs gap, or a theme with two or more voices; no when the record is vague. At most one trends decision, Mondays only, when a theme is rising.
