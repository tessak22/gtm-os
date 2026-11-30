---
name: prospect-scan
description: "Weekly prospecting for one product: find 5 to 10 teams that fit the audience in the product context, dedupe against outputs/prospects.md, prior reports, and an optional CRM, add qualified prospects, save a Prospecting report through the store, end with a Decisions block. Use for 'run prospecting', 'find prospects', 'weekly prospect scan'. Research only; never contacts anyone."
---

# Prospect scan (weekly)

Load `job-conventions` first and run its Step 0 (`system/store context <product>`). Never silent: with zero qualified prospects, the report is the Coverage section.

## Inputs

- `product`: one product from `os.conf` (the runner passes it as `GTM_PRODUCT`).
- Windows come from the run facts (Show HN start, GitHub pushed-since date).

## Target

The audience definition in the store context is the only source for role, company size, and need. Each prospect cites at least one signal with a URL: a first-party product, docs, or careers page; a job post showing the need; public GitHub work around the need; or a post by the team about it. When the context lists more than one product use or offering, fit order follows the context's order. Any limits the context states on what the product does (for example, a task type it does not support) rule a candidate out. Anyone the context lists as a supplier, partner, or never-a-fit is never a prospect.

## Step 1: Prior work

- `outputs/prospects.md`: every company already listed (any mode). Create it on first run with this header:

  ```
  # Prospects

  | Date found | Product | Company | Website | Size | Signal (URL) | Need | Fit | Contact | Public contact URL | Tier | Status |
  |---|---|---|---|---|---|---|---|---|---|---|---|
  ```

- Last four Prospecting reports through the store (`system/store prior-report <product> prospect-scan`, or `list_artifacts` and `get_artifact`).
- Quiver mode: `list_research_entries(stage="prospect", limit=50)`.

## Step 2: Find candidates (stop at 10 qualified)

1. The newest Community Signals reports for the product (problems with a company behind them) and, when the MentionDrop connector is in this session, `get_pain_signals`.
2. Web search: 3 to 5 queries in the audience's own terms.
3. `gh search repos` and `gh search issues` (read only): orgs, not individuals, showing the need, pushed since the date in the run facts.
4. HN Algolia `system/fetch "https://hn.algolia.com/api/v1/search_by_date?query=<q>&tags=show_hn&numericFilters=created_at_i><Show HN start>"`: Show HN posts that fit the audience in the last 14 days.

Confirm each candidate with one web fetch of its own site or the signal page. Max 12 fetches.

## Step 3: Dedupe and qualify

- In `outputs/prospects.md` or a prior report: skip.
- **CRM connector (optional).** Only when CRM tools are in this session (the run facts say so). Search by domain and company name, per candidate only, never a full read. A match that is already a customer, trial, or active deal: do not add; list it under "Already in CRM" by record URL and stage, never by person name. A match that is an existing prospect: skip.
- Keep only candidates with: a cited audience signal, the audience's need, the audience's company size, and a reachable person or public channel. Record the evidence tier (A or B first-party, C forum).
- Contact = name, title, and a public contact URL (profile or contact page). Never write an email address anywhere (the output checks reject them), and never guess one.

## Step 4: Add prospects

- Append one row per qualified prospect to `outputs/prospects.md` (every mode), `Status` = `new`, with the date found and the signal URL. Never edit or delete existing rows.
- CRM connector: create the company (match on domain) and person with existing fields only (never create fields), with a note `Added by prospect-scan YYYY-MM-DD`. Never update, merge, or delete existing records, and never change the CRM's data model. If the CRM errors, note it in Coverage and keep the report.

## Step 5: Report

```
# Prospecting: YYYY-MM-DD (<product>)

| Company | Size | Audience signal (URL) | Need | Fit | Contact | Tier |

## Notes per prospect
2 to 3 factual lines: what they build, the signal, the specific job the product does for them, a plain first outreach line (in the context's voice, none of its words to avoid).

## Already in CRM
Record URLs with stage.

## Coverage
Sources, fetch count, prospect list and CRM writes (added / skipped), failures.
```

Save through the store per `job-conventions` (title `Prospecting YYYY-MM-DD`). No research entries for prospects.

## Decisions

One line per prospect with a dated reason to reach out this week (an event, a launch, a public question), evidence = the signal URL. Plus CRM or prospect-list structure gaps (for example a missing field or list). Outreach itself is the person's; the job never contacts anyone.
