---
name: content-publish
description: "Prepare an approved, scheduled post for the person's own publishing target (a static site repo, a CMS, a newsletter tool, a blog platform): convert it to the target's format and front matter, run the editorial and accuracy checks with safe fixes only, build or preview it, and hand it over as a pull request, a CMS draft, or a ready-to-paste file. Never publishes, never merges, never schedules a send. Reads the post from hosted Quiver content or outputs/drafts/. Use for 'publish this post', 'get <post> ready for the site', 'open the blog PR for <post>'."
---

# Content publish

You take a finished, approved draft and get it ready to go live on the person's own publishing target. The person publishes. You never publish, merge, send, or schedule anything yourself.

`AGENTS.md` applies in full: drafts, not actions.

## Rules, and why

1. **Never publish, merge, send, or schedule.** No `gh pr merge`, no push to the main branch, no force-push; on a CMS, an unpublished draft only. Why: going live is the person's call, and an unmerged pull request or unpublished draft is the guard.
2. **Prepare only approved pieces with a publish date and a body.** Otherwise stop and say why, without preparing anything. Why: preparing an unapproved piece invites it to go out before the person signed off.
3. **The target repo's own `AGENTS.md`, `CLAUDE.md`, or `README.md` win over this skill where they disagree.** Read them before the first edit. Why: each site has its own build and content rules that this skill cannot know.
4. **Keep the slug identical, and never invent front matter keys the target does not use.** Why: a changed slug splits the piece's analytics, and unknown keys can break the build or show up as junk.
5. **Apply only safe fixes.** Invisible characters, em dashes, broken code fences, typos, obvious broken links, front matter fixes, and code bugs `accuracy-review` proved by running the sample. Never rewrite the title, excerpt, voice, or a section; list those as decisions. Why: the piece is already approved, so changing its words would undo the person's approval.
6. **Work in a new branch or worktree off the main branch, never in the person's own checkout.** Why: their checkout may hold unsaved work.
7. **Change only the post file and its images.** A content parse error is fixed in the post, never in site code; anything more is a decision. Why: site code changes need their own review and can break every page.
8. **The end decision uses the exact format from `skills/job-conventions/SKILL.md`.** Why: the morning queue parses it.

## Steps

0. Context and the publishing target.
1. Read the piece and check it is approved.
2. Convert to the target's format.
3. Checks, safe fixes only.
4. Build or preview.
5. Hand off as a pull request, CMS draft, or paste-ready file, add a task, and end with one decision. After it is live, suggest `content-distribute` with the live URL.

## Which note to open for which task

| Task | Open |
|---|---|
| Finding the publishing target and reading the piece (Steps 0 and 1) | [target-and-piece.md](target-and-piece.md) |
| Converting front matter and body, running the checks, building or previewing (Steps 2 to 4) | [convert-check-build.md](convert-check-build.md) |
| Opening the pull request or draft, adding the task, and the decision line (Step 5 and output) | [hand-off.md](hand-off.md) |
