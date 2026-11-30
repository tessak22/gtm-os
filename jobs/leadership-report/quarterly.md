# Quarterly mode: the business impact report

Part of the `leadership-report` job. Open when the job facts say `Mode: quarterly`. Everything in `SKILL.md` and [sources.md](sources.md) still applies; this note adds what a quarter needs.

## Period values

- Build the quarter from the weekly reports whose week starts inside the quarter, with the same rules as a month: sums for counts, weekly averages for per-user numbers, summed numerators over summed denominators for rates. Do the same for the quarter before. Why: the quarter must agree with the weekly and monthly reports already sent.
- Read the three monthly leadership reports of the quarter (titled `Leadership Report <Month YYYY>`; skip any `Business Impact Report`) for their bets and their Shipped sections. Use their numbers only to cross-check; a number that disagrees with the weekly rows goes in Sources and gaps. Why: one number, one source.
- Say how many weeks each quarter had data for. Why: a quarter with five weeks of numbers is not comparable with one that has thirteen.

## The Five Key Numbers and the journey

- The Five Key Numbers, in the order of `jobs/weekly-report/metrics.md`, quarter against quarter.
- All seven journey stages in order (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy), with the count that reached each stage and the conversion to the next. Keep the weekly reports' label: "cohort" or "weekly flow". Never fill a missing stage from the stages around it. Why: an interpolated stage invents a conversion rate.

## Time to value trend

- One row per month: the measured median and 75th percentile as the weekly reports give them (list the weekly values; never average medians into a quarter median). With an analytics connector, query the quarter median once with the method in `skills/journey-metrics/method.md` and label it. Why: an average of medians is not a median.
- Beside it, the newest walked time from `journey-audit` in each month, labeled "walked". Why: walked and measured start at different points (`skills/job-conventions/journey.md`).

## Bets and results

For each bet the monthly reports named, one line: the bet, the number it was meant to move, and that number's change over the quarter with its source. A bet with no number behind it says "no measure written". Why: leadership reads the quarter for which bets paid off.

## Targets by company stage

Read the company stage and the Targets table in `profile/<product>/strategy.md` (Quiver: the `Strategy and Targets` artifact). For each target: the target, the period it names, the current value, and "on track", "behind", or "met", by comparing the value with the target only. No stage file: say so once and mark every target unknown. Why: the stage sets which numbers matter; a pace or forecast nobody wrote is invented.

## Decision

One line, "Polish and send the <Qn YYYY> business impact report?", plus at most one anomaly line for a quarter-over-quarter drop of 15% or more on a base of 10 or more that no weekly or monthly report raised.
