---
name: sponsorships
description: "Weekly creator and newsletter sponsorship prospects for one product: creators and newsletters whose audience matches the audience in the product context, published numbers only. Dedupes against prior reports, saves a Sponsorship Prospects report through the store, ends with a Decisions block. Research only; never contacts anyone. Use for 'sponsorship prospects', 'creator prospecting', 'newsletter sponsors'."
---

# Creator and newsletter sponsorships (weekly)

Load `job-conventions` first and run its Step 0 (`system/store context <product>`). Silent threshold: fewer than 3 new prospects after dedupe.

Never email or DM anyone. Never call a paid or metered discovery tool. Never spend. Why: outreach and spend are the person's decisions; this job only researches.

## Inputs

- `product`: one product from `os.conf` (the runner passes it as `GTM_PRODUCT`).

## Step 1: Context and dedupe

- The audience, the topics it follows, and the messaging in the store context.
- Open tasks through the store (`system/store tasks <product>`; quiver mode also `list_campaigns` for sponsorship campaigns and budget notes). Sponsorships already in progress there are not new.
- Last four Sponsorship Prospects reports through the store (`system/store prior-report <product> sponsorships`, or `list_artifacts` and `get_artifact`). Never repeat a creator unless their rate, audience, or availability changed. Why: a repeat with nothing new wastes a row the person reads.
- Skip anyone the person has asked to exclude (a note in `memory/` or an exclude list in the context). Why: the person already said no.
- Known to the person: mark `yes` when the context, a `memory/` note, or a `knowledge/` note shows an existing relationship; otherwise leave the column blank.

## Step 2: Find (max 6 web search and fetch calls)

Why the cap: a weekly list needs a few confirmed prospects, not a crawl.

1. Web search: `YouTube creators covering <topics the audience follows> audience size sponsorship`.
2. Web search: `<newsletter topics the audience reads> newsletters accepting sponsors subscriber count`.
3. Up to 4 web fetches of sponsor or media-kit pages to confirm audience, rates, and the sponsor URL.

## Step 3: Score

Fit 1 to 5 = how directly the creator's audience matches the audience in the context and its need. Published audience numbers and rates only; otherwise "not published." A range is labeled "estimate" with its basis. Why: the person budgets on these numbers, so a guess presented as fact can cost money.

## Step 4: Report

```
# Sponsorship prospects: YYYY-MM-DD (<product>)

## Creators
| Name | Channel | Audience (source) | Topic fit | Fit 1-5 | Rate | Sponsor URL | Known |

## Newsletters
| Name | Subscribers (source) | Audience | Fit 1-5 | Rate | Sponsor URL | Known |

## Notes
One factual line per 4 to 5 fit prospect: the recent piece that shows fit (URL) and an angle that follows the context's messaging.

## Coverage
```

Fewer than 3 new prospects: no report, no Decisions block, only the silent line (`sponsorships <product>: nothing new (threshold 3).`).

Save through the store per `job-conventions` (title `Sponsorship Prospects YYYY-MM-DD`). No other writes. Why: prospects stay a report until the person decides to act.

## Decisions

One line per 5-fit prospect worth a sponsorship inquiry (evidence: the sponsor or media-kit page). The person sends any inquiry; the job never does. Why: drafts, not actions.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking your report before you finish | [expectations.md](expectations.md) |
