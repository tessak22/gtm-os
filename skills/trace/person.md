# Person: the sequence

Part of the `trace` skill. Open when tracing a person from an email, a name and company, or a GitHub handle.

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
