---
name: trace
description: "Research a person (from an email address, a name and company, or a GitHub handle) or a company (from a domain) into a structured public profile with a confidence score and a source for every field. Runs a fixed sequence of public checks with the harness's web search and fetch plus the GitHub CLI, so it works with no paid keys; optional enrichment tools are used only when the person has connected them. Public data only; below the confidence threshold it returns candidates instead of guessing. Use for 'trace <email>', 'who is <person>', 'research <company>', 'enrich this lead', or to feed a prospect or signup brief."
---

# trace

Based on [Dev Trace](https://github.com/built-for-devs/dev-trace-skill) (open source, MIT), which adds a fuller waterfall with optional paid layers. Turns an email, a name, a GitHub handle, or a domain into a structured public profile. Same steps every time, so results are comparable. Public data only. Every field carries its sources and a confidence; nothing is filled in from inference alone.

## Rules

- **Public sources only.** No logging in to anything, no scraping behind a sign-in, no people-search or data-broker sites, no guessing personal emails or phone numbers. Why: the profile has to be something the person could defend showing the subject; hidden or guessed data is not.
- **Professional facts only.** Role, company, public work, public talks and writing, public code. Never home address, family, health, politics, religion, or anything else personal, even if a page shows it. Why: the work is about business fit; personal details are invasive and add nothing to it.
- **Below the threshold, return candidates.** If two or more people match and nothing separates them, list the candidates with what distinguishes each, and stop. Why: a confident profile of the wrong person leads to outreach to the wrong person.
- **Where results go.** The profile is printed in the session. Saving it is a separate step the person asks for. Why: a profile of a real person should be kept only on purpose. In hosted Quiver mode, never write a private person's name, email, or handle into Quiver; use a short description ("the signup from a fintech startup") plus the record link in the person's CRM, if they keep one. Why: Quiver is shared and summarized; private people's details stay in the person's own CRM. In files mode, a saved profile goes to `knowledge/inbox/` with `trust: reported` and a `review_by` date. Why: profiles go stale as people change jobs; the date makes the check happen.

## Rules for the profile

- Every field carries its sources and a confidence; a step that fails is recorded and skipped, never fatal. Do not invent fields the sources did not return. Why: a field with no source cannot be checked, and one bad field makes the rest suspect.
- Optional enrichment only through a tool the person connected, and only after asking when it costs credits. Why: it spends their money.

## Notes

- This skill produces the profile only. Turning it into a brief, a CRM row, or outreach is a separate step, and outreach is always a draft the person sends. Why: contact with a real person is the person's call, never the agent's.
- The original version of this skill used paid enrichment scripts; GTM OS uses web tools instead (see `skills/THIRD-PARTY.md`).

## Which note to open for which task

| Task | Open |
|---|---|
| Tracing a person (the steps and match status) | [person.md](person.md) |
| Tracing a company | [company.md](company.md) |
| Printing the profile (JSON shape and the closing line) | [output-format.md](output-format.md) |
