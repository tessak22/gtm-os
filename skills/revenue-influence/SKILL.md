---
name: revenue-influence
description: "Revenue influence for one product, on demand: link developer journey stages and DevRel touchpoints (docs, content, events, community replies, shipped feedback) to pipeline and revenue, using only connected CRM and analytics data. Measures coverage first, shows first-touch, last-touch, and any-touch views separately, and states every result as association, never cause. Missing data is 'unavailable', never zero. weekly-report and leadership-report use the same method for their revenue influence section. Use for 'revenue influence', 'what pipeline did DevRel touch', 'does our content lead to deals', 'which journey stage do buyers come through'."
---

# Revenue influence

Revenue influence answers one question with numbers from the person's own systems: which opportunities and revenue had a developer journey or DevRel touchpoint before they were created. It never claims that a touchpoint caused a deal.

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one).
- `period`: a month or quarter (default: the last full quarter).
- Connected tools: a CRM (opportunities, accounts, contacts) and analytics (page views, milestone events). Both are read only.

## Steps

0. **Context:** `system/store context <product>`. Stop and pass the message on if it exits 3 or 4.
1. **Tools.** Name the CRM and analytics tools connected in this session. No CRM: stop and say "Revenue influence: unavailable (no CRM connected)", with the connect steps in `docs/connectors.md`.
2. **Coverage.** Measure it before any total, with [method.md](method.md).
3. **Touchpoints.** Map journey milestones and DevRel touchpoints to contacts and accounts.
4. **Views.** First touch, last touch, any touch, each on its own; then by journey stage.
5. **Save.** Through the store: files mode `system/store save-report <product> revenue-influence <file>`; Quiver `save_artifact` titled `Revenue Influence <period>`.

## Rules, and why

1. **Read only.** Never create, update, merge, or tag a CRM record or an analytics setting. Why: this skill reports; changing the CRM changes what sales sees.
2. **Coverage comes first, and decides what may be shown.** Under the threshold in [method.md](method.md), show coverage and matched counts only, no totals. Why: totals from a small matched share look like the whole business.
3. **Missing is "unavailable", never zero.** Name the source that failed. Why: a zero reads as "DevRel touched nothing", which the data cannot say.
4. **Association, not cause.** Write "had a touchpoint before creation", never "drove", "generated", or "sourced". Why: a deal touched by a docs page may have closed anyway.
5. **Keep the three views apart and never add across them.** One opportunity appears under every touchpoint it had. Why: summed views count the same deal several times.
6. **No contact names, emails, or handles in the output.** Accounts are named only when the person's CRM already treats them as public customers; otherwise "a mid-market account" and the record link. Why: reports travel.
7. **Every number has a source, a period, and its matched count.** Why: leadership repeats these numbers; each must trace back.
8. **No benchmarks or industry ratios from outside sources.** Why: other companies' ratios are not this product's numbers.
9. **Decisions use the exact format from `skills/job-conventions/SKILL.md`.** At most one: a task to fix the biggest coverage gap (for example contacts missing a source). Why: better coverage helps every later report.

## Which note to open for which task

| Task | Open |
|---|---|
| Coverage threshold, matching, touchpoints, the views, and the report layout | [method.md](method.md) |
