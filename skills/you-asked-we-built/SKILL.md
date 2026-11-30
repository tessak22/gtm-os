---
name: you-asked-we-built
description: "A periodic 'you asked, we built' update post draft for one product: gathers the feedback themes the feedback loop marked shipped or closed in the period and the user-facing changes from change-pipeline reports, matches each shipped change to what developers asked for, and drafts one roundup post (what people asked, what changed, where to read more) plus a short social version. feedback-loop already drafts the single reply to each person; this is the roundup. Drafts only, never published. Use for 'you asked, we built', 'monthly feedback roundup', 'what did we ship from feedback', 'draft the shipped-from-feedback post'."
---

# You asked, we built

A roundup post shows developers that feedback leads somewhere: what they asked for, what changed, and where to read more. It is built only from records the feedback loop marked shipped and from changes the change pipeline saw merge.

## Inputs

- `product`: one of the products in `os.conf` (ask if there is more than one).
- `period`: default the last full calendar month; the person can name another.

## Steps

0. **Context:** `system/store context <product>`: voice, words to avoid, audience. Stop and pass the message on if it exits 3 or 4.
1. **Gather** shipped feedback themes and user-facing changes in the period, per [sources.md](sources.md).
2. **Match** each shipped theme to its change and keep only pairs with a public link.
3. **Draft** the post and the social version in the layout of [post-format.md](post-format.md).
4. **Save** as a draft: files mode `outputs/drafts/<YYYY-MM-DD>-you-asked-we-built.md` with `published: false`; Quiver `save_content` as a draft. Then one decision.

## Rules, and why

1. **Only what shipped.** An item is in the post when its feedback records are `shipped` or `closed` with shipped work, and the change is user-facing in a change-pipeline report or a public release note. Why: announcing something that did not ship breaks the trust the post is meant to build.
2. **Never beyond what shipped.** Describe the change from its title, release note, or docs; never promise what comes next. Why: the reader will try it the same day.
3. **No names, emails, or handles of the people who asked.** Say "several developers asked" or "a developer building <kind of thing> asked". Why: they did not agree to be named in a post.
4. **The ask in the developer's words, the change in plain words, then one link.** Why: readers scan for their own problem, then want proof.
5. **Count voices honestly.** "Three developers asked" only when three records share the theme; otherwise "a developer asked". Why: inflated counts are easy to check and hard to take back.
6. **Leave out internal changes, praise, and ideas that were not built.** Why: the post is about feedback that turned into product.
7. **Fewer than two items: no post.** Say so and suggest the single feedback-loop replies instead. Why: a roundup with one item reads as filler.
8. **Voice from Step 0. No em dashes, no hype, no slogans, no figures the sources do not state.** Why: the post goes out under the person's name.
9. **Never publish, schedule, or post.** One decision, in the exact format from `skills/job-conventions/SKILL.md`: "Publish the <Month YYYY> you asked, we built post (draft in <path>)?". On a yes, ask the person for a publish date, then set `publish_date` and `status: approved` in the draft's front matter before handing it to `content-publish`, which needs both. Why: drafts, not actions.

## Which note to open for which task

| Task | Open |
|---|---|
| Where shipped feedback and user-facing changes live, and how to match them | [sources.md](sources.md) |
| The post layout, the social version, and the draft front matter | [post-format.md](post-format.md) |
