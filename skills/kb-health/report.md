# Report and Decisions

Save one report through the store (`job-conventions`, "Save a report"), title `Knowledge health check YYYY-MM-DD`. Body:

- **First line:** the number of proposed fixes and the most important one.
- **Numbered fix list:** one item per fix: the file, the exact current text, the proposed change, and the reason. For a Quiver context change, give the field and the exact proposed text.
- **Inbox:** each item and where it should go.
- **Friction:** entries added or updated in `knowledge/friction.md`.
- **Clean checks:** one line naming the checks that found nothing.

When nothing needs fixing, still save the report and say so in its first line. No Decisions block in that case.

### Decisions

End the report and the session output with a Decisions block in the `job-conventions` format, skill field `kb-health`, at most 5 lines, most important first. Batch similar fixes into one line ("File these 4 inbox items as listed in fixes 1 to 4?"). `evidence` is the note or file the fix is about when there is one, else the report; `artifact` is the report.

```
## Decisions
- D1 | <product> | kb-health | File these 4 inbox items as listed in fixes 1 to 4 of the report? | recommend: yes | evidence: <report> | artifact: <report>
- D2 | <product> | kb-health | Update the pricing note to match the profile, as in fix 5? | recommend: yes | evidence: <note path> | artifact: <report>
```

