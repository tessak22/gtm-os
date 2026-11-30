# Checks per stage and the scoring rule

Part of the `journey-audit` job. Exit conditions and default benchmarks are in `skills/job-conventions/journey.md`; the product's audience profile can override them. Each check below is pass or fail with the URL that shows it.

| Stage | Walk it by | Checks |
|---|---|---|
| Discovery | Search the problem in the audience's own words (from the context), then open the start page and the main repo README | The product shows up for the problem search; the first screen names the job and the audience; the README's first screen has what it is, how to install, and a first call; no dead links in the hero |
| First Impression | Read the first screen and the navigation; find pricing and docs | Pricing loads without sign-in; the free tier or trial is stated; limits are stated; a playground, demo, or try-it path exists |
| Onboarding Setup | Follow the main call to action up to the sign-up form; read the install and key setup docs | The sign-up asks only for what it says it needs (record the fields); key setup is explained; prerequisites and versions are listed before the install step; the install command is the same on every page that shows it |
| First Value | Read the quickstart from top to bottom as printed | The code is complete (imports present, no undefined names); placeholders are marked and explained; every step is stated; the expected output is shown; the docs say what success looks like |
| Adoption | From the quickstart, find a second example and the reference | A second, different example is one click from the quickstart; the API or CLI reference lists every endpoint or command with parameters; an error reference exists and says what to fix for a bad key, a bad parameter, and a bad input |
| Expansion | Find the changelog, limits, plans, and production guidance | A dated changelog; a versioning or breaking-change policy; rate limits, retries, and timeouts documented; the upgrade path between plans stated; a status page or support path |
| Advocacy | Find where to ask, share, and see others | A community or support channel linked from the homepage or docs; a public way to report a bug or ask for a feature; named users, case studies, or community projects shown |

Onboarding Setup and First Value usually stop at the sign-up form, because the job never signs up. Record "stopped at sign-up", the fields the form asks for, and the time to reach it. Score what you could check; a check you could not reach is "not checked", not a fail.

## Severity

| Severity | Meaning |
|---|---|
| Blocker | A new developer cannot go on without help that no public page gives |
| Slow | They go on, but lose more than two minutes or have to retry |
| Rough | They notice it; no measurable cost |

## Score, 1 to 5

| Score | Rule |
|---|---|
| 5 | Every check passes and the stage is under its benchmark |
| 4 | Every check passes, over the benchmark |
| 3 | One check fails |
| 2 | Two checks fail |
| 1 | Three or more fail, or the stage cannot be completed from public pages for a reason the product controls (a dead link, a missing page) |

A stage that stops only because the job may not sign up is scored on the checks it reached, and marked "stopped at sign-up". The total is the sum of the seven scores, out of 35.
