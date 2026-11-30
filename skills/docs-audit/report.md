# Docs audit report

Part of the `docs-audit` skill.

## Ranking gaps

Group findings that share a cause. Rank by status (missing, then broken as read, then partial, then stale), then by stage order, then by how many pages it touches. Keep the top five as fixes. Each fix says what to write or change, on which page (or where the new page goes), and which stage it unblocks.

## Report (under about 12,000 characters)

Save through the store: files mode `system/store save-report <product> docs-audit <file>`; Quiver `save_artifact` titled `Docs Audit YYYY-MM-DD`, tagged `docs-audit` and the product.

```
# Docs Audit: <product>, YYYY-MM-DD

| Stage | Pages | Needs present | Partial | Missing |
Seven rows, Discovery to Advocacy.

## <Stage>          (one section per stage, in order)
- One line per need: present, partial, or missing, with the URL

## Quickstarts (read, not run)
One block per quickstart: each check pass or "broken as read" with the line quoted.

## Freshness
Stale pages, broken links, version mismatches, each with the URL.

## Top fixes
Numbered, ranked as above.

## Coverage
Pages read, pages skipped and why, tools that failed.

## Decisions
```

## Decision wording

```
- D1 | <product> | docs-audit | Add a task to <the fix, imperative> (<stage>, <missing|broken as read|partial|stale>)? | recommend: yes | evidence: <page url> | artifact: <saved report path or URL>
```

Recommend yes for every missing need in the first four stages and every broken quickstart.
