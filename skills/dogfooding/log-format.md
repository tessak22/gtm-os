# DX note format

Part of the `dogfooding` skill. Each section goes at the bottom of `knowledge/dx-notes.md`.

```
## YYYY-MM-DD: <where it happened and what went wrong, under 80 characters>
- Stage: <Discovery | First Impression | Onboarding Setup | First Value | Adoption | Expansion | Advocacy>
- Type: <bug | docs | dx | feature>
- Severity: <blocks | slows | annoys>
- Doing: <the real task, in one line>
- What happened: <the exact command or action, and the exact output or screen text, redacted>
- Expected: <what should have happened>
- Workaround: <what was done instead, or none>
- Insider knowledge: <yes or no, with one line on what was needed>
- Environment: <product, SDK, or CLI version, and OS>
- Status: open
```

A field can run onto more lines; indent them two spaces. Put long output in an indented block under What happened, trimmed to the command and the lines around the failure.

## Title

Where, then what: "CLI login: hangs 90 seconds with no output when the key has a slash". Never "Confusing error".

## Stage

The journey stage the developer would be in when they hit it, with the names in `skills/job-conventions/journey.md`. A problem in the quickstart is First Value even when a teammate hit it on day 40.

## Type

- **bug:** the product does something wrong, or not what its docs say.
- **docs:** the docs are missing, wrong, or unclear.
- **dx:** friction in the API, SDK, or CLI that is not a bug (a confusing error, a slow step, an inconsistent name).
- **feature:** a gap a user of the product as built would expect filled.

## Severity

- **blocks:** the task cannot be finished without a workaround or help.
- **slows:** the task finishes, but costs minutes of searching, retrying, or guessing.
- **annoys:** a rough edge that costs little time.

## Redaction

Replace with `<REDACTED:type>` before writing: API keys and tokens, passwords, cookies and session IDs, email addresses, customer and user names, internal hostnames and IP addresses, private URLs. Note what was redacted by type, never by value.

## Status

`open` until the fix ships, then `fixed YYYY-MM-DD`, or `wontfix YYYY-MM-DD: <reason>`. Only `open` sections are read by `feedback-loop` and `journey-audit` (`system/dx-notes open`).
