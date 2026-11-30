---
name: competitor-teardown
description: "Hands-on teardown of one competitor: walk what is public without signing up or paying (site, pricing, docs, quickstart, playground, changelog), time the path to first value, and score nine categories with sourced facts: company profile, digital presence, social presence, review-site metrics, pricing including cost at scale, growth signals, community health, product stack, and recent updates. Ends with where they are ahead and where you are ahead, tied to your positioning. Saves the teardown through the store. Use for 'tear down <competitor>', 'competitor teardown', 'how does <competitor> compare', or monthly on the next competitor in rotation."
---

# Competitor teardown

A teardown is internal research. It names competitors, so nothing from it goes into public content without a separate decision to write a comparison piece (and that piece follows `knowledge/editorial-principles.md`, principle 2).

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one and none was named).
- `competitor`: optional. Without it, use the rotation in Step 1.

## Step 0: context

`system/store context <product>`: positioning, category, key differentiators, audience, competitors. Stop and pass the message on if it exits 3 or 4.

## Step 1: pick the competitor

1. Candidates come only from the store: in files mode, the competitors section of the context (`profile/<product>/competitors.md`); in hosted Quiver mode, `list_competitors` plus companies named in the context's competitive landscape. Drop entries that are categories rather than companies ("build it in-house", "cloud providers"). Never pick from memory or old reports.
2. Rotation: read earlier teardowns (files mode: `system/store prior-report <product> competitor-teardown` and older files beside it; hosted Quiver: `list_artifacts` for titles starting "Competitor Teardown"). Pick the first candidate never torn down; otherwise the one torn down longest ago.
3. Prior context: earlier teardowns of this competitor and recent competitor-watch or rival-intel reports that mention it. Reuse nothing you have not re-verified.

## Step 2: use the product (no sign-up, no payment, no credentials)

Hard rules:

- Never create an account with the person's identity or work email, never enter payment details, never accept terms on anyone's behalf, never use a competitor API key.
- Never install or run a competitor's packages or code on this machine.
- If a step needs sign-up, stop there and record what the sign-up asks for (fields, card required or not, SSO options) and how long it took to reach it.

Walk what is public, timing each step: landing page, pricing page (toggle monthly and annual, move any usage sliders), docs home, quickstart, API or product reference, playground or demo if it runs without sign-in, status page, changelog. Use the harness's web fetch for pages. If the person has connected a browser tool (see `docs/connectors.md`), use it for pages that need JavaScript, for interactive pricing, and for screenshots. Walk the quickstart by reading it: record each step, the install command, what a key or sign-up requires, and the time to reach the first runnable call.

## Step 3: score the nine categories

Each category: the facts with source URLs and the date read, then a 1 to 5 score for the competitor's strength there (5 strongest) with one line on why. Unknown is "not found", never a guess.

| # | Category | What to collect |
|---|---|---|
| 1 | Company profile | Founded, HQ, headcount range, funding rounds and investors (press releases, their About page, public databases), leadership |
| 2 | Digital presence | Site structure, positioning line, category claim, docs quality from the walk, time to first value from Step 2 |
| 3 | Social presence | Main channels (X, LinkedIn, YouTube, Discord): follower counts and posting cadence over the last 30 days, with the date read |
| 4 | Review-site metrics | G2, Capterra, Trustpilot, Product Hunt: rating, review count, top praise and complaint themes, with URLs; "no listing" when absent |
| 5 | Pricing | Plans, free tier, billing unit, overage; cost at scale for your audience's typical workload, showing the arithmetic; enterprise terms |
| 6 | Growth signals | Open roles by function, recent funding, partnerships and integrations, GitHub stars (`gh repo view <owner>/<repo> --json stargazerCount`) compared with the last teardown |
| 7 | Community health | GitHub issue and PR response times, open issue count, contributors, forum or Discord activity, community-made content |
| 8 | Product stack | SDK languages, protocols, integrations, hosting regions, compliance claims as stated |
| 9 | Recent updates | Changelog and blog over the last 60 days: date, change, URL |

For category 5, take the typical workload from the context (for example "10,000 API calls a month" or "25 seats"). If the context does not give one, ask once and offer to add it to the product profile.

End with **Where they are ahead** and **Where we are ahead**, factual and sourced, tied to the positioning and differentiators in the context. No ranking language beyond the scores, no spin.

## Step 4: save and decide

Save through the store:

- **Hosted Quiver:** `save_artifact`, title `Competitor Teardown: <Competitor> YYYY-MM-DD`, left in draft.
- **Files mode:** `system/store save-report <product> competitor-teardown <file>`.

Keep it under about 12,000 characters. Reference screenshots by what they show; do not embed them.

```
# Competitor Teardown: <Competitor> (<product>), YYYY-MM-DD

Overall: <sum>/45 | Hands-on: <what was used, where sign-up stopped it> | Time to first value: <n> s or "blocked at <step>"

| # | Category | Score | Key facts |

## 1. Company profile
... through ...
## 9. Recent updates
## Where they are ahead
## Where we are ahead
## Coverage
<What could not be checked, and why.>
```

Decisions, in the exact format from `skills/job-conventions/SKILL.md`: always one to review the teardown (recommend yes, evidence the competitor's pricing or docs URL). At most one follow-up when the facts support it: start watching this competitor (files mode, a proposed edit to `profile/<product>/competitors.md`; hosted Quiver, the person adds it, since this skill never calls `add_competitor`), or a positioning update if the competitive landscape in the context is out of date (files mode, a proposed profile edit; hosted Quiver, `propose_context_update`, never apply).

```
- D1 | <product> | competitor-teardown | Review the <Competitor> teardown? | recommend: yes | evidence: <pricing or docs url> | artifact: <saved location>
```
