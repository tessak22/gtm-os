---
name: content-publish
description: "Prepare an approved, scheduled post for the person's own publishing target (a static site repo, a CMS, a newsletter tool, a blog platform): convert it to the target's format and front matter, run the editorial and accuracy checks with safe fixes only, build or preview it, and hand it over as a pull request, a CMS draft, or a ready-to-paste file. Never publishes, never merges, never schedules a send. Reads the post from hosted Quiver content or outputs/drafts/. Use for 'publish this post', 'get <post> ready for the site', 'open the blog PR for <post>'."
---

# Content publish

You take a finished, approved draft and get it ready to go live on the person's own publishing target. The person publishes. You never publish, merge, send, or schedule anything yourself.

`AGENTS.md` applies in full: drafts, not actions.

## Step 0: context and target

1. `system/store context <product>`: product voice, words to use, words to avoid. Stop and pass the message on if it exits 3 or 4.
2. Find out where the post goes. Look for a note in `knowledge/` describing the publishing target (search `knowledge/index.md` for "publishing"). If there is none, ask once and offer to save the answer as a knowledge note so you never ask again:
   - **Target type:** a site repo (path or GitHub URL, the content folder, the file format), a CMS (which one, and whether a connector is set up in the harness), a newsletter tool, or a hosted blog platform.
   - **How a post goes live there:** merge to the main branch, a publish button, a scheduled send.
   - **Front matter or fields** the target expects. Best source: a recent published post on that target.
3. If the target repo has its own `AGENTS.md`, `CLAUDE.md`, or `README.md`, read them before the first edit. They win over this skill where they disagree.

## Step 1: read the piece

- **Hosted Quiver:** `get_content` for the piece. It must be approved and have a publish date.
- **Files mode:** the file in `outputs/drafts/`. Its front matter must have `publish_date` set, and the person must have said it is approved (in this session, or `status: approved` in the front matter).

Stop and say why, without preparing anything, if the piece is not approved, has no publish date, or has an empty body.

## Step 2: convert to the target's format

- Copy the front matter shape from a recent post on the target. Map from the source: title, slug (keep it identical so analytics line up), excerpt or description, publish date (the target's date format), author (a real person, or none for brand posts), tags (the target's existing tags first), and SEO or social fields only when the source has them.
- Never invent front matter keys the target does not use.
- Body: the source body after its H1. Match the target's heading levels.
- Do not mark the post as a draft in the front matter when merging is the publish step. The pull request staying unmerged is the guard.

## Step 3: checks, safe fixes only

The piece is already approved, so this pass fixes only what is mechanical:

- Run `external-publication-editor` checks for voice, hygiene, and principles against `knowledge/editorial-principles.md`.
- Run `accuracy-review` on every technical claim and code sample against the source the person names for this product.
- **Apply only safe fixes:** invisible characters, em dashes, broken code fences, typos, broken links with an obvious correct target, a front matter fix, a code bug `accuracy-review` proved by running the sample.
- **Everything else is a decision for the person,** listed in the hand-off: never rewrite the title, excerpt, voice, or a section.
- If a principle fails and no safe fix resolves it, still prepare the hand-off, lead it with the failure, and recommend no.

## Step 4: build or preview

- **Site repo:** work in a new branch or worktree off the main branch, never in the person's own checkout. Run the repo's install, check, build, and test commands as its README describes. All must pass. A content parse error is fixed in the post, never in site code. If the post would require changing anything other than the post file and its images, stop and raise a decision instead.
- **CMS or platform with a connector:** create an unpublished draft only, never a scheduled or published post.
- **No connector:** produce the converted file and say exactly where to paste it.

## Step 5: hand off

- **Site repo:** commit the post file, run `system/review` on the branch, fix real findings (safe fixes only) and review again until clean. Push the branch and open a pull request with `gh pr create`, as a draft until the publish date. Body: one line on the piece with its store link, the publish date, then sections for safe revisions applied, technical accuracy, build results, review rounds, and decisions left for the person. Never `gh pr merge`, never push to the main branch, never force-push.
- **CMS:** the draft's edit link.
- **Paste-ready:** the file path and the destination.

Then add a task so it is not forgotten: `system/store add-task <product> "Publish <title>" <publish date> <PR, draft, or file link>` (hosted Quiver: `create_task`).

## Output

End with one decision line per piece, in the exact format from `skills/job-conventions/SKILL.md`:

```
- D1 | <product> | content-publish | Review and publish "<title>" (goes live on <YYYY-MM-DD>)? | recommend: yes | evidence: <PR, draft, or file link> | artifact: <store link to the piece>
```

On a yes, the person reviews and publishes it themselves. Distribution comes after it is live: suggest `content-distribute` with the live URL.
