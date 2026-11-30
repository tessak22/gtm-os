# Searches

Step 2 of community-signals: the exact queries per source.

## What to take from the sources section

- search keywords and need phrases in the audience's own words
- subreddits
- dev.to tags
- GitHub repos or orgs the audience uses
- product names to watch for

## Queries

- **HN Algolia** `system/fetch "https://hn.algolia.com/api/v1/search_by_date?query=<q>&tags=(story,comment)&numericFilters=created_at_i><window start>&hitsPerPage=20"`: product name queries plus up to 6 audience queries.
- **GitHub** (`gh search issues`, `gh search repos`, read only): the product name; audience need terms in up to 3 public repos the audience uses, created in the window; 2 or 3 repo queries pushed in the last 7 days. Drop bots.
- **dev.to** `system/fetch "https://dev.to/api/articles?tag=<t>&per_page=10&state=fresh"`: up to 5 audience tags.
- **Reddit** `system/fetch "https://www.reddit.com/r/<sub>/new.json?limit=25"`: up to 6 audience subreddits. On an error (system/fetch exits 1) or HTML, note it in Coverage and move on.
- **Web search** for one or two audience need phrases when the public JSON sources return little.
- Optional connectors, only when their tools are in this session:
  - **MentionDrop** (read only): `list_keywords` to pick the product's keywords, then `get_digest`, `get_recent_mentions(limit=50)`, `get_pain_signals`. Never create, update, mark, or generate.
  - **Product Hunt** (read only): `search_products` for up to 4 audience need phrases and the product name; `get_launch_context` or `list_comments` on relevant launches to read threads where the audience asks about the problem the product solves. Never call any launch, submit, update, ad, or feedback tool.

List every query, tag, repo, and subreddit in Coverage. A list or "awesome" repo is a gap only if the product is verifiably absent from its README.
