# prospect-scan

A weekly list of 5 to 10 teams that fit your audience, each with a cited signal (a job post, a GitHub repo, a Show HN, a post about the problem) and a plain first outreach line. You do the outreach.

- **Schedule:** `weekly 2 09:40` (Tuesdays)
- **Run by hand:** `system/run-job prospect-scan [product]`
- **Reads:** product context from the store; recent community-signals reports; `outputs/prospects.md`; the last four Prospecting reports.
- **Searches:** built-in web search and fetch (max 12 confirming fetches), `gh search` (read only), HN Algolia Show HN.
- **Writes:** new rows in `outputs/prospects.md` (the prospect list, in every store mode), one report through the store, and CRM records when a CRM is connected.
- **Never silent:** a week with no qualified prospects still saves a report with its Coverage.
- **Decisions:** one per prospect with a dated reason to reach out this week, plus gaps in the prospect list or CRM structure.

## Optional connectors

- **CRM:** any CRM with an MCP server. Configure the server in your harness, then list the tool names the job may use in `os.conf`, for example `CRM_TOOLS="mcp__mycrm__search-records mcp__mycrm__upsert-record"`. The job searches before it creates and never updates, merges, or deletes. See docs/connectors.md.
- **MentionDrop:** `CONNECTORS="mentiondrop"` adds pain signals as a candidate source.
