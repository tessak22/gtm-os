# early-adopters

Keeps an eye on your early adopter program and your Technical Advisory Board (TAB) each week. You keep a simple roster on your computer; the job tells you who went quiet, who looks ready for a case study or the TAB, and when the next quarterly TAB meeting needs an agenda. It drafts the check-in, the ask, the invite, and the agenda. You send them.

- **Schedule:** `weekly 3 09:45` (Wednesdays). Off by default; add `early-adopters` to `ENABLED_JOBS` in `os.conf`.
- **Run by hand:** `system/run-job early-adopters [product]`.
- **Reads:** your roster, `outputs/early-adopters/<product>/roster.md`, and the newest `feedback-loop` report for TAB agenda topics. Optional read-only connectors (CRM, meeting notes) can show a more recent touch.
- **Writes:** drafts in `outputs/early-adopters/<product>/drafts-<date>.md` (local), and one report through the store that names people only by ID, tier, and company.
- **Silent:** a week with nothing to raise prints one line and saves nothing.

## The roster

The first run creates `outputs/early-adopters/<product>/roster.md` from a template and asks you to fill it in. One row per person: ID, name, company, tier (alpha, beta, advocate, or tab-only), joined date, last touch, feedback count, sessions joined, case study status, and TAB status. The `outputs/` folder is gitignored, so names never reach git, and the job never copies the Name or Notes columns into a report. When you say yes to a decision, `/morning` updates the roster for you.

## What it flags

- **Quiet:** 21 or more days since your last touch. Raised once per quiet spell, with a drafted check-in.
- **Case study ready:** two or more pieces of feedback, two or more sessions, and a touch in the last 14 days.
- **TAB ready:** three or more pieces of feedback, or two plus two sessions.
- **TAB prep:** the next quarter starts within 21 days and the board has members: a drafted agenda from your feedback themes.

## Settings (optional, in os.conf)

```
TOOLS_early_adopters="mcp__your-crm__search-records mcp__granola__search_meetings"   # read-only tools
```

## Sample decision

```
- D1 | my-product | early-adopters | Send the check-in in outputs/early-adopters/my-product/drafts-2026-12-09.md to the beta member ea-03 at Example Co (quiet 24 days)? | recommend: yes | evidence: outputs/early-adopters/my-product/roster.md | artifact: outputs/reports/2026/12/early-adopters-my-product-2026-12-09.md
```
