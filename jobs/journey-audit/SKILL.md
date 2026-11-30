---
name: journey-audit
description: "Weekly developer journey audit for one product: walk the public product as a brand-new developer through the seven stages (Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy), time each stage against its benchmark, score each 1 to 5 (total out of 35), log friction with source links, check speed and ease claims against the measured times, and end with up to five fix decisions. Full walk monthly, changed pages only in between. No sign-ups, logins, forms, or code runs: what needs the person becomes a decision. Use for 'journey audit', 'walk the onboarding', 'how long does it take a new developer to get value'."
---

# Developer journey audit

Load `job-conventions` first and run its Step 0. The stages, their exit conditions, and their default benchmarks are in `skills/job-conventions/journey.md`; the product's own overrides are in the `## Developer journey` section of the audience in the context. Why: one definition of the journey keeps this audit, the weekly report, and the tracking plan comparable.

## Rules, and why

1. **Walk the seven stages in order, with these names: Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy.** Why: a later stage is only reachable through the earlier ones, and the names match every other report.
2. **Act as a stranger.** Use only what a new developer can reach from a search and the start page: public pages, public docs, public repos. Why: knowledge the stranger lacks hides the friction they hit.
3. **Never sign up, log in, join a waitlist, submit a form, enter payment, post, or contact anyone.** Stop at the form and record what it asks for and how long it took to reach. Why: those act in the person's name or on a real system.
4. **What needs the person becomes a decision, never a workaround.** An account, a key, a login, an invite: record "stopped at <step>" and raise it. Why: a workaround hides the step a real developer has to take.
5. **Never run code or install packages.** Read the quickstart line by line and check it as printed: imports, placeholders, every step stated, expected output shown. Mark the run "not run (reading only)". Why: the job runs unattended, and code from a web page can do anything on this machine.
6. **Fix the stop event before you walk.** Each stage ends at its "done when" line. Why: moving the goalpost after a bad walk makes weeks incomparable.
7. **Time what a new developer would do, not your own thinking.** Run `date +%s` at the first page load of a stage and at its exit; waits count. Why: the benchmark is about their time.
8. **Every check is pass or fail with a URL.** Unknown is "not checked" with the reason. Why: the person checks the source before saying yes to a fix.
9. **Score each stage 1 to 5 by the rule in [stages.md](stages.md); the total is out of 35.** Why: a fixed rule keeps the trend line honest.
10. **In delta mode, walk only the stages the facts list; carry the rest forward marked "carried from <date>".** Why: re-walking unchanged pages costs money and finds nothing new.
11. **Facts, not blame.** Never frame a finding as something the team missed. Why: the report goes to the people who own the fix.
12. **At most 40 page reads per run.** Why: keeps a weekly run bounded in time and cost.

## Steps

1. **Scope.** From the facts: the mode, last week's scores, which pages changed, and new releases. Pick the stages to walk with [walk.md](walk.md).
2. **Walk.** Each stage in order, timing it and running its checks from [stages.md](stages.md). Log each friction point as it happens: URL, the text on screen, severity.
3. **Claim check.** For each speed or ease claim in the context ("first call in five minutes"), state the measured time from the same start and stop. A mismatch is a finding.
4. **Record.** Write the walk file (format in [walk.md](walk.md)) for every stage you walked.
5. **Report and decide.** Save the report in the layout of [report-format.md](report-format.md), then the Decisions block.

## Silent rule

Delta mode, and no stage needed a walk, or the walked stages show no new friction and no score change: write the walk file if you walked anything, save no report, and print only `journey-audit <product>: nothing new (threshold 1).`

## Decisions

Up to five fix decisions, ranked as [report-format.md](report-format.md) says, each a task to add: "Add a task to <the fix> (<stage>, <severity>)?" with the page where the friction happened as evidence. Plus, when they apply: one positioning decision for a claim the walk contradicts, and in full mode one decision for stages that stopped at a sign-up or login. Why: the person approves each fix, and stages the job cannot walk still need a human walk.

## Which note to open for which task

| Task | Open |
|---|---|
| Choosing stages in delta mode, walking, timing, the walk file | [walk.md](walk.md) |
| The checks per stage, severity, and the 1 to 5 scoring rule | [stages.md](stages.md) |
| The report layout, ranking fixes, and decision wording | [report-format.md](report-format.md) |
| Checking your report before you finish | [expectations.md](expectations.md) |
