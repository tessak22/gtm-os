# Revenue influence method

Part of the `revenue-influence` skill, also used by the revenue influence sections of `weekly-report` and `leadership-report`.

## 1. Coverage

From the CRM, for opportunities created in the period:

- Total opportunities created.
- With a recorded source (lead source, UTM, or first channel field).
- Matched to analytics: at least one contact, the account domain, or a user ID joins to the analytics data.

Coverage = matched / total, shown as "<matched> of <total> opportunities (<percent>)". Under 50%, or fewer than 10 opportunities created: report coverage and the matched counts only, and say "too thin for totals". Why: below that, one or two deals swing every share.

## 2. Touchpoints

A touchpoint is something a contact at the account did before the opportunity's creation date.

| Touchpoint | Where it comes from |
|---|---|
| Journey stage reached | The milestone events in the tracking plan (`skills/tracking-plan`), one per stage: Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, Advocacy |
| Docs or quickstart viewed | Analytics page views under the docs paths |
| Content viewed | Page views matched to published content (files mode `outputs/drafts/` with `published: true`; Quiver `list_content`) |
| Event attended or talk seen | CRM campaign or event membership, when the CRM records it |
| Community thread answered | Threads from `community-signals` reports the person replied to, matched by account only when the CRM links them |
| Feedback shipped | Feedback records with status `shipped`, or `closed` with shipped work (a `shipped:` date and a work link), whose company matches the account (`outputs/feedback/<product>/`, or Quiver `Feedback:` entries). Leave out closed records whose work did not ship |

Pages with no content record are grouped by path section (docs, pricing, blog) and labeled "no content record".

## 3. Views

For each touchpoint type, on its own rows:

- **First touch:** opportunities whose earliest touchpoint was this one.
- **Last touch:** opportunities whose last touchpoint before creation was this one.
- **Any touch:** opportunities with this touchpoint at any time before creation.

Show count of opportunities, pipeline amount, and won amount per row. Never total a column across touchpoints.

**By journey stage:** for matched opportunities, the furthest journey stage any contact at the account reached before creation, one row per stage in journey order, with counts and amounts. Why: it shows how far developers got before sales engaged.

**Feedback to revenue:** for each shipped feedback theme, the accounts that raised it, their opportunities open on the ship date, and what became of them (won, lost, still open), stated as association with the ship date.

## 4. Limits to state

Unmatched opportunities (count), opportunities still open, groups under 5 opportunities ("too few to compare"), and any source that failed. Each is a number or a named source.

## 5. Report layout (on-demand)

```
# Revenue Influence <period> (<product>)

Coverage: <matched> of <total> opportunities (<percent>), <n> with a recorded source
## By journey stage
## First touch | ## Last touch | ## Any touch      (one table each)
## Feedback to revenue
## Limits
## Decisions
```

In `weekly-report` and `leadership-report`, the section is the coverage line, the by-stage table, and the top three any-touch rows, or one "unavailable" line with the reason.
