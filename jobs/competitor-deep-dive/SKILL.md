---
name: competitor-deep-dive
description: "Monthly competitor deep dive for one product: in the first-Monday week of each month, tear down the next competitor in rotation with the competitor-teardown skill (public pages only, nine scored categories), time each of the seven journey stages, and compare those times stage by stage with your own newest journey audit. Saves one teardown through the store and raises a decision to review it. Runs from jobs/competitor-deep-dive/job.sh; also use for 'monthly competitor deep dive', 'which competitor is next', 'deep dive on <competitor>'."
---

# Competitor deep dive (monthly)

Load `job-conventions` first and run its Step 0, then load the `competitor-teardown` skill and follow it. This skill wins on the job-specific steps below. Never silent: a teardown ships every month, even when sign-up stops the walk early (say where). Why: the rotation only works when every month covers one competitor.

## Steps

1. **Pick the competitor.** If the facts name one the person picked, use it. Otherwise use the facts: the first candidate with no earlier teardown, else the one torn down longest ago (Quiver mode: `list_competitors` and `list_artifacts` titles starting `Competitor Teardown`). Drop categories that are not companies. Why: one rotation across both on-demand and monthly teardowns means no competitor goes stale.
2. **Tear it down** with the `competitor-teardown` skill: walk, time each stage, score the nine categories.
3. **Compare stage by stage** with the table in [comparison.md](comparison.md): their time per stage beside yours from the newest journey audit named in the facts. Why: a single time-to-value number hides which stage the gap is in.
4. **Save** through the store with job name `competitor-deep-dive` (files mode: `system/store save-report <product> competitor-deep-dive <file>`), title `Competitor Teardown: <Competitor> YYYY-MM-DD`. Why: the runner checks the reports this job saves, and the shared title keeps the rotation in one list.
5. **Decide** with the wording in [comparison.md](comparison.md).

## Rules, and why

1. **All the teardown's hands-on limits apply:** no sign-up with the person's identity, no payment, no terms accepted, no competitor key, no competitor code run or installed. Why: those commit the person or reveal who is looking.
2. **Same stop events as your own audit.** Each stage ends at its "done when" line in `skills/job-conventions/journey.md`, or the product's override. Why: different stop events make the two columns incomparable.
3. **"Not walked" is a value.** Where public pages end, the stage reads "not walked: <where it stopped>", never a guess. Why: an estimated time looks the same as a measured one once written down.
4. **Your times come only from your newest journey-audit report.** None yet: compare with the default benchmarks and label the column "benchmark". Why: re-walking your own product is journey-audit's job.
5. **Facts, not ranking language.** "Their First Value took 4 minutes; ours took 11" is the finding. Why: the teardown informs decisions; spin makes it useless for that.
6. **Never call `add_competitor`, `update_competitor`, `run_competitor_scan`, or `apply_context_update`.** Why: the competitor list and positioning are the person's to change.
7. **Internal research only.** Nothing from it goes into public content without a separate comparison-piece decision. Why: naming competitors in public has its own rules (`knowledge/editorial-principles.md`).

## Which note to open for which task

| Task | Open |
|---|---|
| The stage-by-stage comparison table and the decision wording | [comparison.md](comparison.md) |
| Checking your report before you finish | [expectations.md](expectations.md) |
