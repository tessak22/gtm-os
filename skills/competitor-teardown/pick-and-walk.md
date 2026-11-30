# Picking the competitor and walking the product

Steps 1 and 2 of a teardown. The hands-on limits (no sign-up, no payment, no credentials, no competitor code) are rules in `SKILL.md`.

## Step 1: pick the competitor

1. Candidates come only from the store: in files mode, the competitors section of the context (`profile/<product>/competitors.md`); in hosted Quiver mode, `list_competitors` plus companies named in the context's competitive landscape. Drop entries that are categories rather than companies ("build it in-house", "cloud providers"). Never pick from memory or old reports.
2. Rotation: read earlier teardowns (files mode: `system/store prior-report <product> competitor-teardown` and older files beside it; hosted Quiver: `list_artifacts` for titles starting "Competitor Teardown"). Pick the first candidate never torn down; otherwise the one torn down longest ago.
3. Prior context: earlier teardowns of this competitor and recent competitor-watch or rival-intel reports that mention it. Reuse nothing you have not re-verified.

## Step 2: use the product

If a step needs sign-up, stop there and record what the sign-up asks for (fields, card required or not, SSO options) and how long it took to reach it.

Walk it as a new developer through the journey stages in `skills/job-conventions/journey.md`, in order, as far as public pages go: Discovery, First Impression, Onboarding Setup (up to the sign-up form), First Value (by reading the quickstart), then Adoption, Expansion, and Advocacy from the docs, changelog, and community links. Record the time for each stage against the same stop events the person's own journey audit uses, so the two compare. Pages to cover, timing each step: landing page, pricing page (toggle monthly and annual, move any usage sliders), docs home, quickstart, API or product reference, playground or demo if it runs without sign-in, status page, changelog. Use the harness's web fetch for pages. If the person has connected a browser tool (see `docs/connectors.md`), use it for pages that need JavaScript, for interactive pricing, and for screenshots. Walk the quickstart by reading it: record each step, the install command, what a key or sign-up requires, and the time to reach the first runnable call.
