---
name: trace
description: "Research a person (from an email address, a name and company, or a GitHub handle) or a company (from a domain) into a structured public profile with a confidence score and a source for every field. Runs a fixed sequence of public checks with the harness's web search and fetch plus the GitHub CLI, so it works with no paid keys; optional enrichment tools are used only when the person has connected them. Public data only; below the confidence threshold it returns candidates instead of guessing. Use for 'trace <email>', 'who is <person>', 'research <company>', 'enrich this lead', or to feed a prospect or signup brief."
---

# trace

Turns an email, a name, a GitHub handle, or a domain into a structured public profile. Same steps every time, so results are comparable. Public data only. Every field carries its sources and a confidence; nothing is filled in from inference alone.

## Rules

- **Public sources only.** No logging in to anything, no scraping behind a sign-in, no people-search or data-broker sites, no guessing personal emails or phone numbers.
- **Professional facts only.** Role, company, public work, public talks and writing, public code. Never home address, family, health, politics, religion, or anything else personal, even if a page shows it.
- **Below the threshold, return candidates.** If two or more people match and nothing separates them, list the candidates with what distinguishes each, and stop.
- **Where results go.** The profile is printed in the session. Saving it is a separate step the person asks for. In hosted Quiver mode, never write a private person's name, email, or handle into Quiver; use a short description ("the signup from a fintech startup") plus the record link in the person's CRM, if they keep one. In files mode, a saved profile goes to `knowledge/inbox/` with `trust: reported` and a `review_by` date.

## Person: the sequence

Run in order. Each step can add fields; a step that fails is recorded and skipped, never fatal.

| Step | What | How |
|---|---|---|
| 0 validate | Email syntax, the domain has mail servers, not a known disposable domain, free provider (gmail.com and similar) or company domain | `dig +short MX <domain>`; judgment on the domain |
| 1 surface | The company behind a company-domain email: name, one-line description, size signal | Web fetch of `https://<domain>` (title, meta description, about page) |
| 2 GitHub | Public profile matching the email, name, or handle: name, company, bio, location (city level only), blog link, notable repos, recent public activity | `gh api "search/users?q=<email> in:email"`, `gh api users/<handle>`, `gh api users/<handle>/repos?sort=pushed` |
| 3 web | Role and company from public pages: company team page, conference speaker pages, public talks, articles they wrote, podcast appearances | Harness web search for "<name>" "<company>", then fetch the top results that name both |
| 4 confirm | Cross-check: do at least two independent sources agree on name plus company or role? | Compare steps 1 to 3 |
| 5 optional enrichment | Email verification or professional enrichment | Only through a tool the person connected (see `docs/connectors.md`), and only after asking when it costs credits |

Match status:

- `verified`: two or more independent sources agree on identity, and the email domain matches the company.
- `probable`: one strong source (for example a GitHub profile that lists the email), not yet confirmed.
- `unverified_candidates`: below the threshold; return candidates.

## Company: the sequence

From a domain or URL:

| Step | What | How |
|---|---|---|
| 1 surface | Name, one-line description, category claim | Fetch the homepage |
| 2 firmographics | HQ, founded, headcount range, funding, leadership | About, careers, and press pages; public press releases; harness web search |
| 3 product | What they sell, who to, pricing model, tech signals (docs, SDKs, integrations, status page) | Fetch pricing, docs, and integrations pages |
| 4 GitHub | Public org, notable repos, stars, recent activity | `gh api orgs/<org>`, `gh api orgs/<org>/repos?sort=pushed` |
| 5 signals | Recent funding, hiring by function, launches, partnerships in the last 6 months, each with a link and date | Harness web search with the company name and each signal type |
| 6 fit | How well they match the audience in the product context, with a short reason | `system/store context <product>`; score 1 to 5 against the audience definition |

## Output

```json
{
  "meta": {
    "input": "...",
    "kind": "person | company",
    "steps_run": ["validate", "surface", "github", "web", "confirm"],
    "match_status": "verified | probable | unverified_candidates",
    "errors": [],
    "generated_at": "YYYY-MM-DDTHH:MM:SSZ"
  },
  "profile": {
    "<field>": { "value": "...", "confidence": 0.85, "sources": ["https://..."], "conflict": null }
  },
  "candidates": []
}
```

- Every field has `value`, `confidence` (0 to 1), `sources` (URLs), and `conflict` (null, or the competing value when sources disagree).
- After the JSON, say in one line which steps ran, which failed, and what a connected enrichment tool would add.
- Do not invent fields the sources did not return.

## Notes

- This skill produces the profile only. Turning it into a brief, a CRM row, or outreach is a separate step, and outreach is always a draft the person sends.
- The original version of this skill used paid enrichment scripts; GTM OS uses web tools instead (see `skills/THIRD-PARTY.md`).
