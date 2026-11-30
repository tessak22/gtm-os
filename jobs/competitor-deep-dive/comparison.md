# Stage-by-stage comparison and decisions

Part of the `competitor-deep-dive` job. Add this section to the teardown report, right after the teardown's own journey stage table.

## The comparison

```
## Stage by stage: <Competitor> and <product>

| Stage | Their time | Your time (journey audit <date>) | Where the gap comes from |
Seven rows, Discovery to Advocacy, in order.
```

- Their time: from this teardown's walk, or "not walked: <where it stopped>".
- Your time: the walked time for that stage in your newest journey-audit report, or the default benchmark labeled "benchmark".
- Where the gap comes from: one sourced fact per row when either side is more than twice the other ("their quickstart needs no key: <url>"). Otherwise leave it empty.
- Under the table, one line each: the stage with the largest gap in their favor and the one in yours.

## Decisions

In the exact format from `skills/job-conventions/SKILL.md`. Always one:

```
- D1 | <product> | competitor-deep-dive | Add a task to review the <Competitor> teardown and its stage-by-stage gaps? | recommend: yes | evidence: <their pricing or docs url> | artifact: <saved report path or URL>
```

At most one more, when a stage before or at First Value is more than twice as fast on their side and the teardown names the reason:

```
- D2 | <product> | competitor-deep-dive | Add a task to look at <the reason, for example "a no-key quickstart"> for our <stage> (theirs <time>, ours <time>)? | recommend: yes | evidence: <their page url> | artifact: <saved report path or URL>
```

A positioning or watch-list change follows the teardown's report note (a proposed profile edit in files mode, `propose_context_update` in Quiver mode), and replaces D2 when both apply.
