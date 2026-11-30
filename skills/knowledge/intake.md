# Intake: filing new items

## Raw input arrives

Save it as-is to `knowledge/inbox/<date>-<short-slug>.md` (or a Quiver research entry when Quiver is on), with one line on top saying where it came from. Don't summarize or file it yet; the weekly check proposes where it goes, and the person approves.

When the person asks to file it right away, do the steps below in the same session.

## Filing an item

1. Pull out the durable facts: claims that will still matter in a month. Drop opinions, chatter, and anything the product context already says.
2. For each fact, pick its home with [map.md](map.md).
3. For a new note, run:

   ```
   system/kb new <topic-slug> --about "<what it is about, in asker's words>" --source "<link, meeting, or role>" --trust <verified|reported|guess>
   ```

   Then write the facts under the heading. Keep exact values (numbers, names, dates) in the note, each with its source.
4. For an existing note, add the fact, update `date`, and raise `trust` only when the new source is stronger.
5. Delete the inbox file (or mark the Quiver research entry reviewed).
6. Run `system/kb check` and fix anything it reports.

## Writing the index line

The line names the topic the way a person would ask about it, not the answer.

- Good: "the agency's quote and timeline for the docs redesign"
- Bad: "Docs redesign: $18k, 6 weeks, starts March 3" (exact values go stale, and the person asks "what did the agency say about the docs?")
- Include the other words people use for the same thing: "pricing (plans, tiers, what it costs)".

## Trust levels

- `verified`: checked against the primary source (the page, the contract, the data).
- `reported`: someone credible said it; not checked.
- `guess`: an inference. Say what it is based on in the note.

Default `review_by` is 180 days. Use 30 to 90 for anything about pricing, competitors, or people's roles.
