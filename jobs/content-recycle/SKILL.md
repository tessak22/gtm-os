---
name: content-recycle
description: "Weekly recycling calendar for published pieces: at +2 weeks, +6 weeks, and +3 months after a piece goes live, draft it again in a format it has not used yet (thread, community answer, docs snippet, short video script), best performers first, max 3 per run. Reads published content from Quiver or outputs/drafts/ with published: true. Saves one Recycle Drafts report through the store and raises one decision per piece. Runs from jobs/content-recycle/job.sh; also use for 'what should we recycle', 'recycle this post'."
---

# Content recycle

Load `job-conventions` first (Step 0, voice, Decisions format). Drafts, not actions: never post or publish. Why: posting is public and in the person's name, so they post after a yes. One piece, many formats, over weeks and months: each recycle is a new way in for a reader who missed the original, useful without a click.

## Input

- **Files mode:** the job facts list the due items in priority order (front matter `score` first, then the oldest piece), at most 3, one stage per piece: `score`, `publish_date`, `slug`, `stage` (`2w`, `6w`, `3m`), `format`, `title`, `file`. The job picked the first format the piece has not used, in the order thread, community answer, docs snippet, short video script. Use that format. Nothing else is due this week. Why: the job script already tracks which stages and formats were raised, so picking again here would repeat or skip pieces.
- **Quiver mode:** list published content (`list_content`, `get_content`, `get_content_metrics`). A stage is due at 14, 42, or 90 days after publishing; take the highest stage reached. Read prior `content-recycle` reports (prior-report path) for stages and formats already raised and skip those. Why: in Quiver mode no script tracks stages, so the prior reports are the only record. Pick at most 3 (why: three drafts is what the person can review and post in a week), best performance first (metrics trend), then the oldest. Choose the first unused format in the order above. With nothing due, print only `content-recycle <product>: nothing new (threshold 1).`

## Step 1: Read

- The store context (Step 0) for voice and words to avoid.
- The piece body: files mode, the file in the facts; Quiver, `get_content(slug)`; if missing, fetch the piece URL.
- Performance: front matter `score` (files) or `get_content_metrics(slug)` (Quiver), when it has data.
- For `community answer`: the newest two `community-signals` reports (prior-report path) for an open thread from the last 14 days the piece answers. No fitting thread: draft the answer for the most common question the piece answers and say `no live thread yet`.

## Step 2: Draft in the given format

Facts only from the piece. No dates in prose. Never the store's words to avoid, no unsupported claims. Why: a recycle is the same piece in a new shape; new claims would go out unchecked, and dates make it read stale. Links carry `utm_source=<channel>`, `utm_medium=social`, `utm_campaign=recycle-<stage>`, `utm_content=<slug>`. Why: the stage and slug in the link show which recycle brought the reader back.

| Format | Shape |
|---|---|
| `thread` | X thread for the person's account (3 to 6 posts, first person), or a LinkedIn carousel outline when the piece did best on LinkedIn. One idea per post, link in the last. Lead with a different angle than the original (the second-best section of the piece). |
| `community answer` | A reply draft for the thread (URL first): help first, the answer in the reply itself, affiliation disclosed, at most one link, reply-draft rules from `job-conventions`. |
| `docs snippet` | A short runnable example plus two sentences of context, shaped for a docs page or README section. Error handling when longer than 3 lines; real parameter names checked against the product's own docs or source (a snippet that does not run costs the reader more than no snippet). Name the docs page it fits. |
| `short video script` | 45 to 75 seconds: hook line, three beats with what is on screen, the closing line. Screen recordings of real use only. Why: a mocked demo shows something the product may not do. |

Check each draft against `expectations.md` and note the result.

## Step 3: Save

Save through the store per `job-conventions` (job `content-recycle`), title `Recycle Drafts YYYY-MM-DD`. A same-day rerun replaces it. Content, per piece: `## <title> (<stage>, <format>)`, the piece URL or file, why it ranks (score, or `no performance data yet`), the draft as plain text (never a blockquote, so the person can copy it), the check result.

## Decisions

One line per piece (max 3):

```
- D1 | <product> | content-recycle | Post the <format> recycle of "<title>" (<stage>)? | recommend: yes | evidence: <piece url, file, or thread url> | artifact: <saved report path or URL>
```

For a `docs snippet` the question is `Add a task to put the snippet from "<title>" on <docs page>?`. On a yes, the morning skill prints the draft as plain text with its channel or thread URL, or adds the task through the store. Nothing is posted and no pull request is opened by the job. Why: drafts, not actions; the person acts after a yes.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking each draft and the report before you finish | [expectations.md](expectations.md) |
