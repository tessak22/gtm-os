# feedback-loop

The product feedback loop in one daily job. It captures feedback, drafts the issue for anything worth filing, notices when the fix ships and drafts the "you asked, we built" reply, and on Mondays adds feedback trends. You file the issues and post the replies; the job only drafts.

- **Schedule:** `daily 09:20`. Off by default; add `feedback-loop` to `ENABLED_JOBS` in `os.conf`.
- **Run by hand:** `system/run-job feedback-loop [product]`.
- **Reads:** new files in `knowledge/inbox/` (paste feedback from emails, calls, or chats there), open sections of `knowledge/dx-notes.md` (friction your team logged with the `dogfooding` skill), new issues in the public feedback repos you list, and optional meeting-note connectors. With hosted Quiver, also your research entries.
- **Writes:** one feedback record per voice and problem (`outputs/feedback/<product>/`, or Quiver research entries titled `Feedback:`), and one report through the store.
- **Silent:** a day with nothing new, nothing to route, and nothing shipped prints one line and saves nothing.

## How a piece of feedback moves

1. **Captured:** saved as a record with a type (bug, docs, dx, feature, idea, praise) and a theme.
2. **Offered:** a bug, a docs gap, or a theme two developers share gets a drafted issue and a decision: "File the drafted bug issue ... in your tracker?"
3. **Routed:** on your yes, `/morning` prints the draft for you to file, then asks for the issue link and records it.
4. **Shipped:** when that issue closes as completed (or the pull request merges), the job drafts a reply for the person who raised it and asks: "Post the drafted reply on ...?" `/morning` prints it; you post it.
5. **Trends:** each Monday, themes by volume, which are rising, ideas kept, and open work.

Ideas and praise are kept for trends, never filed.

## Settings (optional, in os.conf)

```
FEEDBACK_REPOS="acme/feedback"                             # public repos whose new issues count as feedback
TOOLS_feedback_loop="mcp__granola__search_meetings mcp__granola__get_meetings mcp__linear__get_issue"
```

List only tools that read. See `docs/connectors.md` for meeting notes and issue trackers.
