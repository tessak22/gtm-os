---
name: content-distribute
description: "After a post goes live, build its distribution kit for the channels the person uses: syndicated versions (dev.to, Hashnode, Medium) with a canonical link back, a newsletter blurb, LinkedIn and X drafts, a Hacker News title and author comment, community posts (Reddit, forums, Discord, Slack groups) that fit each community's rules, each with its own UTM link and each passing the editorial and voice checks. Saves the kit through the store and raises one decision per channel group. Drafts only: never publishes, posts, submits, or sends. Use for 'distribute this post', 'build the distribution kit for <post>', 'promote <url>'."
---

# Content distribute

You turn one live post into ready-to-post drafts for each channel the person uses. Every draft should be worth reading for someone who never clicks through. You never publish, post, submit, or send anything; the person does, after a yes.

`AGENTS.md` applies in full: drafts, not actions. Reply and post drafts follow its voice defaults: no version numbers, figures, or dates that are not in the post, and at most one link.

## Step 0: context, the piece, the channels

1. `system/store context <product>`: audience, product voice, words to use, words to avoid, customer language. Stop and pass the message on if it exits 3 or 4.
2. The post: the live URL from the person, plus the source (hosted Quiver: `get_content` by slug; files mode: the matching file in `outputs/drafts/`). If neither exists, read the live page with the harness's web fetch.
3. Voice: the author's profile in `profile/voices/<author>.md` for a bylined post; brand posts use the product voice and "we".
4. Channels: read the person's channel list from `knowledge/` (search `knowledge/index.md` for "channels" or "distribution"). If there is none, ask which of the channels below they use and which accounts post (a brand account, the author's personal account), and offer to save the answer as a knowledge note.
5. Dedupe: if a kit for this post already exists (hosted Quiver: `list_artifacts` for "Distribution Kit: <title>"; files mode: `outputs/drafts/distribution-<slug>.md`), update it instead of making a second.

## Step 1: links

Build every link back to the post the same way; never hand-type variations.

- **Canonical URL:** the live URL with no query string or fragment.
- **UTM link per channel:** `<canonical>?utm_source=<channel>&utm_medium=<social|community|newsletter|syndication>&utm_campaign=<campaign>`, with `utm_term=r-<subreddit>` (or the community name) for each community post. Campaign: the piece's campaign slug if it has one, otherwise `distribution`.
- Syndicated versions use the clean canonical URL as their canonical link, never a UTM link.
- Hacker News gets the clean canonical URL as the submission link. Tracking parameters on HN read as marketing. Count HN by referrer instead.

## Step 2: drafts, native to each channel

Facts come only from the post. No dates in prose. Never use a words-to-avoid term. No speed, cost, scale, or reliability claim the post does not make and source.

| Channel | Format |
|---|---|
| **dev.to** | The full article in dev.to markdown: front matter `title`, `published: false`, `canonical_url`, up to 4 lowercase `tags`, `description`. Open with one line saying where it first appeared, with the UTM link. Code blocks intact. |
| **Hashnode** | The same article; `originalArticleURL` set to the canonical URL; up to 5 tags. |
| **Medium** | The same article with a "Originally published at" line and the canonical link set through Medium's import or settings. |
| **Newsletter** | A 50 to 90 word blurb: the problem, what the reader gets, the UTM link. |
| **LinkedIn** | 80 to 180 words, problem first: the job, the failure mode, one concrete fact from the post, the link last. |
| **X** | A 3 to 5 post thread, one idea per post, the link in the last post. First person when it posts from a personal account. |
| **Hacker News** | Title: the post's plain, factual title under 80 characters, no marketing words, no "Show HN" unless readers can run something. Author comment, 60 to 120 words: who wrote it, why, what it covers and does not, an open question. No pitch. |
| **Reddit and other communities** | One to three posts, each for a named community whose rules allow it. Read the rules first (for Reddit, `https://www.reddit.com/r/<sub>/about/rules.json`) and skip any that ban self-promotion. Say in the first lines that you work on the product. Lead with the useful content itself (the method, the finding, the code), not a teaser; the link is optional and last. No pitch, no call to action. Title in that community's register. |

Skip channels the person does not use. Add any other channel they name, following its own conventions.

## Step 3: checks on every draft

- **Editorial:** `knowledge/editorial-principles.md`. Syndicated versions (dev.to, Hashnode, Medium) go through the full `external-publication-editor` protocol. A failed principle marks that channel `FAIL: <principle>` in the kit, and its decision recommends no.
- **Voice:** product voice and words to avoid, the author's profile, no em dashes, no slogans, no throat-clearing.
- **Accuracy:** any technical claim adapted from the post keeps the post's wording, or goes through `accuracy-review`.
- Record each result in the kit: `Checks: PASS`, or the failures.

## Step 4: unpublished drafts through an API (only when set up)

If the person has connected dev.to, Hashnode, or another platform as an optional tool and the channel passed its checks, you may create an **unpublished draft** there, never a published or scheduled post. With no connection, the kit holds the paste-ready version and says `ready to paste (no connection set up)`. Secrets are read by scripts through `system/secret`, never by you.

## Step 5: save the kit

Save one kit through the store:

- **Hosted Quiver:** `save_artifact`, title `Distribution Kit: <post title>`, with the piece's campaign when it has one.
- **Files mode:** `outputs/drafts/distribution-<slug>.md` with front matter `title`, `product`, `post_url`, `date`.

Layout:

```
# Distribution Kit: <title>
Post: <canonical url> | Published: <date> | Author: <name or brand>

## Syndication (dev.to, Hashnode, Medium)   status per channel; checks
## Newsletter
## LinkedIn
## X
## Hacker News                               title, author comment
## Communities                               one block per community: rules checked (link), title, body
## UTM links                                 | channel | link |
## Checks                                    per channel
```

Keep it under about 12,000 characters. If the syndicated body would push past that, keep its first sections plus a "continue reading" link and say so.

## Decisions

One line per channel group, in the exact format from `skills/job-conventions/SKILL.md`:

```
- D1 | <product> | content-distribute | Publish the syndicated drafts for "<title>" (canonical to the original)? | recommend: yes | evidence: <post url> | artifact: <kit link>
- D2 | <product> | content-distribute | Post the LinkedIn and X drafts for "<title>"? | recommend: yes | evidence: <post url> | artifact: <kit link>
- D3 | <product> | content-distribute | Submit "<title>" to Hacker News with the author comment? | recommend: yes|no | evidence: <post url> | artifact: <kit link>
- D4 | <product> | content-distribute | Post the community drafts for "<title>" (<communities>)? | recommend: yes|no | evidence: <post url> | artifact: <kit link>
- D5 | <product> | content-distribute | Share "<title>" in the newsletter? | recommend: yes | evidence: <post url> | artifact: <kit link>
```

Recommend no for a group whose checks failed, and for Hacker News and communities when the post is a product announcement rather than something useful on its own.

On a yes in the morning queue, print that group's drafts as plain text (no blockquote) with the channel URL. The person posts them. When they say a channel is live, record it: hosted Quiver `add_distribution` on the piece; files mode, add the live link under that channel in the kit.
