# Search: finding things

Go down this list until you find it:

1. **The notes index.** Read the Notes section of `knowledge/index.md` (or `system/kb list`). Pick the lines that match the question by meaning, even when the words differ, and open those notes.
2. **The product context.** `system/store context <product>` for anything about the product, audience, voice, or competitors.
3. **Quiver**, when it is on: `list_research_entries`, `list_artifacts`, `get_competitive_intel`. Their titles and summaries act as Quiver's index.
4. **Memory of past work.** `system/memory search <words>` finds runs, reports, approvals, and edits from earlier sessions.
5. **Text search.** `grep -ril "<word>" knowledge/` as a last resort. Try two or three other words for the same thing, since a note may say "reaction to" where the question says "allergy".

## Rules

- Open the note before you answer from it. A matched line or index line is a pointer.
- Say where the answer came from (the note path or link) and its `trust` level. If the note's `review_by` date has passed, say so.
- If two sources disagree, give both and say which is newer and more trusted. Don't pick silently.
- If nothing turns up, say that plainly. Don't fill the gap from general knowledge as if it were a fact from the base.
- When a search fails but the fact exists under different words, fix the index line so the next search finds it.
