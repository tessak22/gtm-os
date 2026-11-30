# Channel drafts and checks

Steps 2 to 4 of `content-distribute`: write each channel's draft, check it, and (only when set up) create unpublished drafts through an API.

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
