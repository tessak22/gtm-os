# Convert, check, and build

Steps 2 to 4 of `content-publish`: convert to the target's format, apply safe fixes only, and build or preview.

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
