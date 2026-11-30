# event-brief

A rolling events calendar for planning ahead: events up to 12 months out where your audience gathers, every open or announced CFP, and the deadlines in between (CFP close, early-bird, sponsor, when to book travel), scored for attend, speak, or sponsor. Each week builds on last week's calendar.

- **Schedule:** `weekly 1 09:40` (Mondays)
- **Run by hand:** `system/run-job event-brief [product]`
- **Reads:** product context and open tasks from the store; the prior brief.
- **Searches:** built-in web search and fetch, max 10 calls per run. The next 3 months are searched every week; further out, one 3-month slice per week in rotation, and the whole horizon on the first Monday of each month.
- **Writes:** one report through the store.
- **Silent:** one line and no report when nothing is new and no date or deadline moved, and no deadline is inside 30 days.
- **Decisions:** one per call due within 14 days ("Submit a CFP to X by date?", "Ask for the sponsor prospectus?"), plus up to 2 a week for strong-fit events 3 to 9 months out that have no plan yet.

- **Horizon:** `EVENT_HORIZON_MONTHS` in `os.conf` (default 12, up to 18).

## Needs

Your audience filled in (`profile/<product>/audience.md`, or your hosted Quiver context at QuiverGTM.dev). Name events you always care about in the context to keep them in scope. Record "attending", "speaking", "sponsoring", or "declined" as tasks so the brief treats them as settled.
