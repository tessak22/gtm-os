---
name: social-pipeline
description: "Weekly social drafts per product from this week's content: LinkedIn and X adaptations of last week's and this week's pieces (from the Quiver content calendar or outputs/drafts/ front matter publish_date), plus forum answer drafts for real community questions those pieces answer. Drafts only, never posts. Saves a Social Drafts report through the store and ends with a Decisions block. Use for 'social drafts', 'social pipeline', 'promote this week's content'."
---

# Social pipeline (weekly, drafts only)

Load `job-conventions` first and run its Step 0 for the product. Silent threshold: no published or scheduled content in the window and no qualifying community questions. Then print only `social-pipeline <product>: nothing new (threshold 1).`

Never call any tool that posts, publishes, schedules, or sends (social posting tools, publish or schedule tools, email). The person posts. Why: a post goes out publicly under the person's or brand's name, so it waits for their yes.

## Inputs

- `product`: from the job facts.
- Window: last week's Monday to this week's Sunday, from the job facts.

## Step 1: Gather

- **Pieces in the window.**
  - Files mode: the list in the job facts, from `outputs/drafts/*.md` front matter (`title`, `publish_date`, `published`, and optional `url`, `slug`, `campaign`, `lane`). Read each file for its body.
  - Quiver mode: `get_content_calendar(from, to)` for the window, `get_this_week`, `get_content` per piece (title, slug, excerpt, URL, status), `list_campaigns`.
- **Community questions.** The newest two `community-signals` reports for the product (through the store's prior-report path): open questions from the last 7 days that a piece answers.
- **Prior drafts.** The newest `social-pipeline` report: don't redraft a piece unless it changed. Why: repeat drafts waste the person's review time.
- **Last week's numbers (optional).** Only through the social analytics connectors listed in the job facts. Why: those are the read-only tools the job is allowed to call.

The plan is the calendar (or the drafts folder). If it is empty, go silent; never invent a plan. Why: the calendar is the person's plan; drafts for pieces that do not exist would promote nothing.

## Step 2: Draft (max 3 pieces)

Why at most 3: that is what the person can review and post in a week.


- **LinkedIn (brand voice):** one post per piece, 80 to 180 words. Lead with the job the reader is doing and the failure mode, one concrete fact from the piece, link only when the piece holds the detail.
- **X (first person, the person's own account):** one post or a 2 to 4 post thread. Plain and specific.
- **Lane fit**, when the piece has a lane: Understand (a definition), Build (input and output), Prove (a measured result with its denominator and limits).
- **UTM on every link:** `utm_source=linkedin|x`, `utm_medium=social`, `utm_campaign=<campaign slug, or the piece slug>`, `utm_content=<piece slug>`. Why: the clicks from each channel and piece can be counted later.
- **Forum answers (max 3):** for a question from the last 7 days that a piece answers. Help first, the answer in the reply itself, affiliation disclosed, reply-draft rules from `job-conventions` (no version or issue numbers, figures, or dates; at most one link).

Facts come only from the piece. Voice and words to avoid come from the store. No dates in post prose. Why: drafts that add claims go out unchecked, and dates make a post read stale.

## Step 3: Report

```
# Social drafts: YYYY-MM-DD (<product>)

Window: <dates> | Pieces: <titles, status, dates>

## <Piece title> (<lane>, <date>, <URL or file>)
### LinkedIn
### X

## Forum answers
<thread URL> then the draft.

## Last week's results      (only when a connector returned real numbers)
| Post | Channel | Impressions | Engagements | Clicks |

## Coverage                 (sources read, sources missing)
```

Draft text is plain text, never inside a blockquote, so the person can copy it. Save through the store per `job-conventions` (job `social-pipeline`). With Quiver, then one `log_performance` for the prior 7 days if a connector returned real numbers (never estimates, because the log feeds later decisions; totals actually returned, one factual sentence each for what worked and what didn't). Never `save_content`. Why: social drafts are part of the report, not new pieces on the content calendar.

## Decisions

One line per draft ready to post this week (evidence: the piece URL, or its file path in files mode), and one per forum answer worth posting (evidence: the thread URL):

```
- D1 | <product> | social-pipeline | Post the LinkedIn draft for "<piece title>" this week? | recommend: yes | evidence: <piece url or file> | artifact: <saved report path or URL>
- D2 | <product> | social-pipeline | Reply to the forum thread on <topic> with the draft in this report? | recommend: yes | evidence: <thread url> | artifact: <saved report path or URL>
```

On a yes, the morning skill prints the draft as plain text with its channel or thread URL. The job and the morning skill never post.

## Which note to open for which task

| Task | Open |
|---|---|
| Checking the drafts and the report before you finish | [expectations.md](expectations.md) |
