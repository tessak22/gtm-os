# Saving the teardown and raising decisions

Step 4 of a teardown.

## Save

Save through the store:

- **Hosted Quiver:** `save_artifact`, title `Competitor Teardown: <Competitor> YYYY-MM-DD`, left in draft.
- **Files mode:** `system/store save-report <product> competitor-teardown <file>`.

Keep it under about 12,000 characters. Reference screenshots by what they show; do not embed them.

```
# Competitor Teardown: <Competitor> (<product>), YYYY-MM-DD

Overall: <sum>/45 | Hands-on: <what was used, where sign-up stopped it> | Time to first value: <n> s or "blocked at <step>"

| Journey stage | Time | Where it stopped or what helped |
Seven rows, Discovery to Advocacy, with "not walked" where public pages end.

| # | Category | Score | Key facts |

## 1. Company profile
... through ...
## 9. Recent updates
## Where they are ahead
## Where we are ahead
## Coverage
<What could not be checked, and why.>
```

## Decisions

In the exact format from `skills/job-conventions/SKILL.md`: always one to review the teardown (recommend yes, evidence the competitor's pricing or docs URL). At most one follow-up when the facts support it: start watching this competitor (files mode, a proposed edit to `profile/<product>/competitors.md`; hosted Quiver, the person adds it, since this skill never calls `add_competitor`), or a positioning update if the competitive landscape in the context is out of date (files mode, a proposed profile edit; hosted Quiver, `propose_context_update`, never apply).

```
- D1 | <product> | competitor-teardown | Review the <Competitor> teardown? | recommend: yes | evidence: <pricing or docs url> | artifact: <saved location>
```
