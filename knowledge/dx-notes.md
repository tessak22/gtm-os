---
source: the team, while using the product
date: 2026-11-29
trust: verified
review_by: 2027-05-29
---

# DX notes

Product friction the team hits while using its own product on real work. The `dogfooding` skill adds a section for each problem. `feedback-loop` captures open sections as feedback records (counted as the team's voice, never as outside developers), and `journey-audit` re-walks the stages they name.

One section per problem, added at the bottom of this file, in this format (the full rules are in `skills/dogfooding/log-format.md`):

```
## YYYY-MM-DD: <where it happened and what went wrong, under 80 characters>
- Stage: <Discovery | First Impression | Onboarding Setup | First Value | Adoption | Expansion | Advocacy>
- Type: <bug | docs | dx | feature>
- Severity: <blocks | slows | annoys>
- Doing: <the real task, in one line>
- What happened: <the exact command or action, and the exact output or screen text, redacted>
- Expected: <what should have happened>
- Workaround: <what was done instead, or none>
- Insider knowledge: <yes, when the fix needed something a new developer would not know, or no>
- Environment: <product, SDK, or CLI version, and OS>
- Status: open
```
