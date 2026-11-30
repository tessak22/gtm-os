# Context, channels, and links

Steps 0 and 1 of `content-distribute`: gather the piece and the channels, then build every link.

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
