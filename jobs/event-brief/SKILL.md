---
name: event-brief
description: "Weekly event brief for one product: events in the next 30 days and CFPs closing within 90 where the audience in the product context gathers, scored for attend, speak, or sponsor, with deadlines flagged. Saves an Event Brief report through the store, ends with a Decisions block. Use for 'event brief', 'upcoming events', 'CFPs closing'."
---

# Event brief (weekly)

Load `job-conventions` first and run its Step 0 (`system/store context <product>`). Silent threshold: no new events and no deadline changes versus the prior brief.

## Inputs

- `product`: one product from `os.conf` (the runner passes it as `GTM_PRODUCT`).
- Month names and window end dates come from the run facts.

## Constraints

- Max 6 web search and fetch calls in total. Why: a weekly brief needs a few good listings, not a crawl; the cap keeps the run short.
- Report under 8,000 characters. Why: the brief is read in a few minutes on a Monday; longer gets skimmed.

## Step 1: Inputs

- The audience, company size, and needs in the store context. Any events, conferences, or regions the context names are always in scope. Why: the person named them on purpose.
- Open tasks through the store (`system/store tasks <product>`; quiver mode also `get_this_week` and `list_campaigns` for event campaigns). Treat the person's event calls in them (attending, declined, travel limits) as fixed. Why: they are decisions already made; raising them again wastes the person's time.
- Prior brief through the store (`system/store prior-report <product> event-brief`, or `list_artifacts` and `get_artifact`). Carry forward only changed deadlines. Why: the brief should show what is new this week.

## Step 2: Find (events in the next 30 days; CFPs within 90)

1. Web search: `<event types where the audience gathers> <this month> and <next month>`.
2. Web search: `<conference types the audience attends> CFP closing <this month>`.
3. Web fetch `https://www.papercall.io/events` (open CFPs).
4. Web fetch one event listing that fits the audience's field (for example a foundation or community events page the context names, or `https://events.linuxfoundation.org/` for infrastructure audiences).
5. Up to 2 direct fetches to confirm date, location, price, or deadline.

`lu.ma` pages are JS-heavy and ignore date params; rely on search results for those. Why: a fetch of those pages returns little and spends one of the 6 calls.

## Step 3: Score

- **Audience**: attendees match the audience in the context (`primary`, `partial`, `none`)
- **Size**: attendee teams match the audience's company size
- **Topic**: the agenda covers the need described in the context

**P1** = primary audience within 14 days, or a deadline within 7 days. **P2** = good fit in 15 to 30 days, or a CFP closing within 30. **P3** = partial fit or a logistics barrier.

## Step 4: Report

```
# Events: YYYY-MM-DD (<product>)

| Date | Event | Location | Audience | Size | Topic | Type | Priority | Deadline |

## P1
3 to 5 lines each: date, place, size if published, cited fit, opportunity (attend/speak/sponsor/CFP), the dated action. Link.

## P2
One line each with link.

## CFPs closing in the next 90 days
| Event | Event date | CFP closes | Link |

## Coverage
```

Sizes, prices, and dates are published numbers only, each with its source link; otherwise "not published." Why: the person plans travel and spend on these numbers, so a guess can cost money.

Silent (nothing new and no changed deadline versus the prior brief): no report, no Decisions block, only the silent line (`event-brief <product>: nothing new (threshold 1).`).

Save through the store per `job-conventions` (title `Event Brief YYYY-MM-DD`).

## Decisions

One line per P1 event or CFP needing a call within 7 days ("Submit a CFP to <event> by <date>?", "Register for <event>?"), evidence = the event or CFP page. The job never registers, submits, or buys anything. Why: drafts, not actions; registering and buying spend the person's money and time.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking your report before you finish | [expectations.md](expectations.md) |
