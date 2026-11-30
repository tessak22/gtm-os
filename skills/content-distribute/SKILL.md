---
name: content-distribute
description: "After a post goes live, build its distribution kit for the channels the person uses: syndicated versions (dev.to, Hashnode, Medium) with a canonical link back, a newsletter blurb, LinkedIn and X drafts, a Hacker News title and author comment, community posts (Reddit, forums, Discord, Slack groups) that fit each community's rules, each with its own UTM link and each passing the editorial and voice checks. Saves the kit through the store and raises one decision per channel group. Drafts only: never publishes, posts, submits, or sends. Use for 'distribute this post', 'build the distribution kit for <post>', 'promote <url>'."
---

# Content distribute

You turn one live post into ready-to-post drafts for each channel the person uses. Every draft should be worth reading for someone who never clicks through. You never publish, post, submit, or send anything; the person does, after a yes.

`AGENTS.md` applies in full: drafts, not actions. Reply and post drafts follow its voice defaults: no version numbers, figures, or dates that are not in the post, and at most one link. Why: posts that read like a person typing in the thread get read; marketing copy gets skipped.

## Rules, and why

1. **Never publish, post, submit, or send.** At most, create an unpublished draft on a platform the person connected. Why: anything public goes out under the person's name, so they post it after a yes.
2. **Facts come only from the post.** No dates in prose, no words-to-avoid term, no speed, cost, scale, or reliability claim the post does not make and source. Why: a draft that adds claims puts words in the post's mouth that nobody checked.
3. **Build every link the same way; never hand-type variations.** Why: one pattern per channel keeps the analytics comparable and the canonical link clean.
4. **Syndicated versions use the clean canonical URL as their canonical link, never a UTM link.** Why: search engines should credit the original post, not a tracking variant.
5. **Hacker News gets the clean canonical URL.** Why: tracking parameters on HN read as marketing. Count HN by referrer instead.
6. **Community posts go only where the rules allow them.** Read the rules first, skip any that ban self-promotion, say in the first lines that you work on the product, and lead with the useful content, not a teaser. Why: breaking a community's rules or hiding the affiliation gets the post removed and the person's account distrusted.
7. **Every draft passes the editorial, voice, and accuracy checks, and the result is recorded in the kit.** Syndicated versions get the full `external-publication-editor` protocol. Why: syndicated copies live on surfaces outside the person's site, held to the same principles, and the person needs to see what passed.
8. **One kit per post.** If a kit already exists, update it. Why: two kits for the same post split the drafts and the record of what went live.
9. **Secrets are read by scripts through `system/secret`, never by you.** Why: a key printed in a session can leak into logs and memory.
10. **Decisions use the exact format from `skills/job-conventions/SKILL.md`, one line per channel group, and recommend no when that group's checks failed.** Why: the morning queue parses the format, and a failed check should not go out on a yes by default.

## Steps

0. Context, the piece, the voice, the channels, and a dedupe check.
1. Links: canonical URL and one UTM link per channel.
2. Drafts native to each channel the person uses.
3. Checks on every draft.
4. Unpublished drafts through an API, only when a platform is connected.
5. Save the kit through the store, then raise decisions.

## Which note to open for which task

| Task | Open |
|---|---|
| Gathering context, the post, the voice, and the channel list; building the canonical and UTM links (Steps 0 and 1) | [context-and-links.md](context-and-links.md) |
| Writing each channel's draft, running the checks, and creating unpublished drafts through an API (Steps 2 to 4) | [channel-drafts.md](channel-drafts.md) |
| Saving the kit, its layout, the decision lines, and what to do on a yes (Step 5) | [kit-and-decisions.md](kit-and-decisions.md) |
