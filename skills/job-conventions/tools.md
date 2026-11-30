# Tools a job may use

- Web: the harness's built-in web search and web fetch. Public JSON with `system/fetch "<url>"` (Hacker News Algolia, Reddit JSON, dev.to): GET only, http(s) only, cleaned text on stdout, a warning on stderr when the page holds instruction-shaped text. Never raw `curl`. No tokens in commands.
- GitHub: `gh` read-only (`gh search issues`, `gh search repos`), where the job allows it. Never write to a repo.
- Optional connectors (social listening, analytics, CRM, meeting notes, issue trackers) only where the job skill names them, and only read-only unless the job says otherwise. See `docs/connectors.md`.
- If a tool is missing or errors, skip it, note it under Coverage in the report, and continue. Retry a failing call at most twice. No subagents for job steps.
- Never read secrets. Steps that need a key run in the job's `PRE` script, not in the session.
