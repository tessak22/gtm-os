# change-pipeline

For people who own docs or launch messaging. Each morning it looks at what merged and what was released in your product repos, sorts user-facing changes from internal ones, and drafts the docs update, the changelog entry, and a short brief on who to tell. You review the drafts and ship them; the job never opens a pull request, pushes, or merges.

- **Schedule:** `daily 09:15`. Off by default; add `change-pipeline` to `ENABLED_JOBS` in `os.conf`.
- **Run by hand:** `system/run-job change-pipeline [product]`.
- **Needs:** `gh auth login` with read access to the repos, and the repos listed in `os.conf`:

```
PRODUCT_REPOS="acme/api acme/acme-node acme/acme-cli"
# one list per product, when you have more than one:
PRODUCT_REPOS_acme_cloud="acme/cloud"
```

  Without `PRODUCT_REPOS` it prints one line and does nothing. `journey-audit` reads the same list to re-walk setup stages after a release.
- **Reads:** merged pull requests and releases from the last 7 days that it has not handled yet, through `gh` (read only).
- **Writes:** one report through the store.
- **Silent:** a day with no user-facing change prints one line and saves nothing.

## Sample decision

```
- D1 | my-product | change-pipeline | Add a task to update the docs for "Add retry_after to rate limit errors" using the draft in this report? | recommend: yes | evidence: https://github.com/acme/api/pull/412 | artifact: outputs/reports/2026/12/change-pipeline-my-product-2026-12-01.md
```

On a yes, `/morning` adds the task and prints the draft for you to paste into your docs.
