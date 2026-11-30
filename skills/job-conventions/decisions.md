# Writing the Decisions lines

The format itself is in `SKILL.md` and never changes:

```
- D<n> | <product> | <skill> | <question>? | recommend: yes|no | evidence: <url> | artifact: <url-or-path>
```

- Number D1, D2, D3 per run. `<skill>` is the job name.
- One action per line, phrased as a yes/no question, specific and imperative ("Reply to the Hacker News thread on onboarding friction with the draft in this report?"). Never "consider" or "review." Why: a vague question cannot be carried out.
- `evidence` is the primary source URL (the thread, the changelog, the event page), not the report. Why: the person checks the source before saying yes.
- `artifact` is this run's saved report: the Quiver artifact URL or the `outputs/` file path.
