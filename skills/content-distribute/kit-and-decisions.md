# Saving the kit and raising decisions

Step 5 of `content-distribute` and the decisions that follow it.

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
