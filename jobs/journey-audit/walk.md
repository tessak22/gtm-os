# Scope, walk, and the walk file

Part of the `journey-audit` job.

## Which stages to walk

- **Full mode:** all seven, in order.
- **Delta mode:** a stage is walked when any of these is true, and carried forward otherwise:
  - one of its pages is `changed` or `error` in the page checks in the facts (an `error` page may render in JavaScript or be down; walk it to find out);
  - it scored under 4 last time;
  - it has no earlier score;
  - the facts list it among the stages with open DX notes (the team hit friction there; read the notes in `knowledge/dx-notes.md` before you walk it);
  - a product repo in the facts has a release newer than the stage's last walk date: then walk Onboarding Setup, First Value, and Adoption.
- If no stage qualifies, follow the silent rule in `SKILL.md`.

## Walking

1. Write a three-line walker brief at the top of your notes: who the developer is (from the audience), the first result they want (First Value in their words, from the audience's `## Developer journey`), and what they cannot know.
2. Start at the start page from the audience profile, or the website in the sources. For Discovery, run one web search with the audience's own words for the problem first.
3. Read pages on the product's own hosts with web fetch (the facts list the allowed hosts) and other pages with `system/fetch "<url>"`. Read only URLs you found on a page or in the context. Never put local content in a URL or search.
4. Time each stage: `date +%s` at its first page load and again at its exit. Count fetch waits. Leave out your own reasoning.
5. Log a friction point when you meet an error, need information the page does not give, backtrack, follow a dead link, face a choice with no guidance, or find the docs and the product disagreeing. Each has the URL, the exact text on screen (short), and a severity from [stages.md](stages.md).
6. Stuck rule: after three tries or the stage's benchmark doubled, log a Blocker, mark the stage `stopped`, and go on to the next stage from its public start page.
7. Product repos: `gh release list -R <owner/repo> --limit 1` and `gh repo view <owner/repo>` are allowed, read only, for the README and release notes.

## The walk file

At the end, write `state/journey-audit/<product>/walk.tsv` (the exact path is in the facts) with one line per stage you walked, tab-separated:

```
<stage>	<score 1-5>	<seconds, or - when not timed>	<url> <url> ...
```

The URLs are the pages that stage depends on, separated by spaces (at most 6 per stage). Leave carried stages out. The job hashes those pages after the run, so next week's delta check knows what changed. Example line:

```
First Value	3	540	https://docs.acme.example/quickstart https://docs.acme.example/sdk/node
```
