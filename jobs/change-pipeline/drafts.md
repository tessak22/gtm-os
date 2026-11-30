# Drafts and the report

Part of the `change-pipeline` job. Title: `Change Pipeline YYYY-MM-DD`. Save through the store per `job-conventions` (job `change-pipeline`; Quiver tags `gtm-job`, `change-pipeline`, the product). Under about 12,000 characters.

## Per user-facing group

**Docs draft.** Which docs pages likely need a change (name them from the docs URL in the context's sources when you can; otherwise describe the page), and the new or changed text: show the call or command first, then explain it. Code uses the real names from the pull request. Mark anything you could not confirm as `TODO: confirm <what>`.

**Changelog draft.** One entry in the categories from the `changelog` skill (Breaking, New, Changed, Fixed, Deprecated, Security), written for developers, with the pull request or release link. Credit an outside contributor the way that skill says.

**GTM brief.** Three to six lines: what shipped in plain words, who in the audience it matters to and why (from the context), the journey stage it changes, and one to three ideas for telling people (a post, a docs callout, a reply to a thread that asked for it). No claims beyond the change.

## Report layout

```
# Change Pipeline: <product>, YYYY-MM-DD

## Log
One line per change (classify.md).

## <Group title>          (one section per user-facing group)
### Docs draft
### Changelog draft
### GTM brief

## Coverage
Repos read, any repo gh could not read, changes left for tomorrow and why.
```

## Decisions

One or two per user-facing group, most important first:

```
- D1 | <product> | change-pipeline | Add a task to update the docs for "<change>" using the draft in this report? | recommend: yes | evidence: <pull request or release url> | artifact: <saved report path or URL>
- D2 | <product> | change-pipeline | Publish the drafted changelog entry for "<change>"? | recommend: yes | evidence: <pull request or release url> | artifact: <saved report path or URL>
```

Plus one for each repo with an `error` line in the facts, with the repo page as evidence:

```
- D3 | <product> | change-pipeline | Check that gh can read <repo> (run gh auth status), then rerun change-pipeline? | recommend: yes | evidence: https://github.com/<repo> | artifact: <saved report path or URL>
```
