---
source: GTM OS, agents and system/store
date: 2026-11-29
trust: verified
review_by: 2027-05-29
---

# Quiver feedback

Problems with hosted Quiver (QuiverGTM.dev) and things the person wishes it did. Each section becomes a GitHub issue on the public Quiver repo (`QUIVER_REPO` in `os.conf`, default `built-for-devs/quiver`), labeled `bug` or `enhancement`, plus the area label when one fits.

How sections get filed depends on `QUIVER_FEEDBACK` in `os.conf`:

- `ask` (default): the morning queue asks "File this Quiver issue: <title>?" for each new section. A yes files it with `system/quiver-feedback file --only "<title>"`.
- `auto`: saving this file files every new section right away.
- `off`: nothing is drafted or filed.

`system/store` adds a draft section by itself when Quiver returns an unexpected error (not an auth or network error). Edit a draft before it is filed if it needs more detail.

## Format

One section per problem, newest at the bottom:

```
## YYYY-MM-DD: <short title>
- Type: bug | feature
- Area: <one area label or none>
- What happened: <the exact tool call or action and the exact response or error, redacted>
- Expected: <what should have happened, or what the person wants>
- Impact: <what it blocked>
- Workaround: <what was tried>
```

- Area is one of: mcp, context, artifacts, campaigns, sessions, onboarding, performance, ui, dx, auth, infrastructure, or none.
- A field can run onto more lines; indent them two spaces.
- Leave out keys, tokens, emails, names, and your workspace URL. The filer strips what it can and blocks a section the leak scan still flags.
- Never write the `- Issue:` line. The filer adds it with the issue URL (or `blocked (<reason>)`, or `skipped (<date>)`), and its presence marks the section as done. To refile a blocked section, fix it and delete its Issue line.
- Report each problem once. If a section for it already exists, add detail to that section instead.

## Sections
