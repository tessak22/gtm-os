---
name: event-brief
description: "Weekly rolling events calendar for one product: events up to 12 months out (EVENT_HORIZON_MONTHS), every open or announced CFP, and the planning deadlines in between, scored for attend, speak, or sponsor. Carries the calendar forward each week, saves an Event Brief report through the store, ends with a Decisions block. Use for 'event brief', 'events calendar', 'upcoming events', 'CFPs', 'event planning'."
---

# Event brief (weekly rolling calendar)

Load `job-conventions` first and run its Step 0 (`system/store context <product>`). The brief is a planning calendar, not a list of what is next week. Why: speaking, sponsoring, and travel are decided months ahead; a CFP found two weeks before it closes is usually too late.

Silent threshold: no new events, no changed dates or deadlines, and no planning deadline inside 30 days versus the prior brief.

## Constraints

- Max 10 web search and fetch calls in total. Why: the far window rotates, so each week needs only a few searches to keep the whole year current.
- Report under 12,000 characters. Why: the calendar carries a year of events; past that it stops being read.
- Sizes, prices, dates, and deadlines are published numbers only, each with its source link; otherwise "not published". Why: the person plans travel and spend on these numbers.

## Step 1: Inputs

- The audience, company size, and needs in the store context. Events, conferences, or regions the context names are always in scope. Why: the person named them on purpose.
- Open tasks through the store (`system/store tasks <product>`; quiver mode also `get_this_week` and `list_campaigns`). The person's event calls there (attending, speaking, sponsoring, declined, travel limits, budget) are fixed. Why: they are decisions already made.
- The prior brief (`system/store prior-report <product> event-brief`, or `list_artifacts` and `get_artifact`). Its calendar is the starting point. Why: the calendar builds up week over week instead of starting empty.
- The windows and full-sweep flag from the run facts.

## Step 2: Find

1. Near window, every week: search `<event types where the audience gathers> <months in the near window>`.
2. Far window: search `<conference types the audience attends> <months in the far window> dates`. On a full sweep, search the whole horizon instead (`<conference types> <this year> <next year>`), up to 3 searches.
3. CFPs: search `<conference types> call for papers open` and fetch `https://www.papercall.io/events`. List every open or announced CFP that fits, whatever its close date.
4. One event listing that fits the field (a foundation or community events page the context names, or `https://events.linuxfoundation.org/` for infrastructure audiences).
5. Spend what is left confirming dates, deadlines, or prices for calendar entries that are still "expected" or whose deadline is inside 60 days.

`lu.ma` pages are JS-heavy and ignore date params; rely on search results for those. Why: a fetch returns little and spends a call.

## Step 3: Score and date

- **Audience** (`primary`, `partial`, `none`), **Size** (attendee teams match the audience's company size), **Topic** (the agenda covers the need in the context). Drop `none`.
- **Date status**: `confirmed` (the event's own page), `expected` (last year's dates, no announcement yet; say which year), `listed` (an aggregator only). Why: the person can plan around expected dates but should not book on them.
- **Planning deadlines** per event, each with a link or "not published": CFP opens, CFP closes, early-bird ends, sponsor prospectus or booth deadline, and "book travel by" (6 weeks before the event, marked as a rule of thumb).

**P1** = a planning deadline within 14 days, or a primary-audience event within 30 days with no call recorded. **P2** = a deadline within 60 days, or a primary-audience event 1 to 6 months out. **P3** = everything else in the horizon (watch list).

## Step 4: Report

Open [calendar.md](calendar.md) for the report layout and how entries carry forward.

Save through the store per `job-conventions` (title `Event Brief YYYY-MM-DD`). Silent: no report, no Decisions block, only `event-brief <product>: nothing new (threshold 1).`

## Decisions

One line per P1 call ("Submit a CFP to <event> by <date>?", "Ask for the <event> sponsor prospectus before <date>?", "Plan to attend <event> (<month>)?"), plus at most 2 P2 calls for primary-audience events 3 to 9 months out that have no call yet, one per event (its earliest open deadline). Evidence = the event or CFP page. Why: decisions months ahead are what make speaking and sponsoring possible; more than a few a week stops being read.

The job never registers, submits, buys, or contacts anyone. Why: drafts, not actions; registering and buying spend the person's money and time.

## Which note to open for which task

| Task | Open |
|---|---|
| Writing the report and carrying the calendar forward | [calendar.md](calendar.md) |
| Checking your report before you finish | [expectations.md](expectations.md) |
