# Company: the sequence

Part of the `trace` skill. Open when tracing a company from a domain or URL.

From a domain or URL:

| Step | What | How |
|---|---|---|
| 1 surface | Name, one-line description, category claim | Fetch the homepage |
| 2 firmographics | HQ, founded, headcount range, funding, leadership | About, careers, and press pages; public press releases; harness web search |
| 3 product | What they sell, who to, pricing model, tech signals (docs, SDKs, integrations, status page) | Fetch pricing, docs, and integrations pages |
| 4 GitHub | Public org, notable repos, stars, recent activity | `gh api orgs/<org>`, `gh api orgs/<org>/repos?sort=pushed` |
| 5 signals | Recent funding, hiring by function, launches, partnerships in the last 6 months, each with a link and date | Harness web search with the company name and each signal type |
| 6 fit | How well they match the audience in the product context, with a short reason | `system/store context <product>`; score 1 to 5 against the audience definition |
