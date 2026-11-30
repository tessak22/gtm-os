# Target and piece

Steps 0 and 1 of `content-publish`: learn the publishing target and read the piece.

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
