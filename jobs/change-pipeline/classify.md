# Classify and group

Part of the `change-pipeline` job.

## User-facing or internal

**User-facing:** a developer or user could notice it. A new or changed endpoint, parameter, response field, event, error, default, or limit; an SDK method or type; a CLI command or flag; a UI change; a deprecation or removal; a published release of an SDK, CLI, or app.

**Internal:** tests, CI, build, dependency bumps with no behavior change, refactors, internal tooling, and repo housekeeping (contributing guides, agent instruction files).

Unsure: read the pull request body and its file list. Still unsure: call it user-facing and say in the draft what is unclear.

A prerelease is user-facing only for developers who opt in: say so in the brief.

## Grouping

Changes that are one feature become one group, handled once: an API pull request, the SDK pull requests that expose it, and the release that ships them. The group's key is its first change; list every change URL in it.

## The log

Every change gets one line in the report's Log, user-facing or not:

```
- internal | <repo>#<number> | <title> | <url>
- user-facing | <repo>@<tag> | <title> | <url> | stage: <journey stage> | drafted: docs, changelog, brief
```
