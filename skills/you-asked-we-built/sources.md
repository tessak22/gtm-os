# Sources and matching

Part of the `you-asked-we-built` skill.

## Shipped feedback

- **Files mode:** `jobs/feedback-loop/ledger.sh list outputs/feedback/<product>` prints one line per record: status, type, theme, date, work, public, file, title. Keep records with status `shipped` or `closed` whose front matter `shipped:` date falls in the period. Group them by theme; the theme's voices are its records.
- **Quiver mode:** `list_research_entries`, titles starting `Feedback:`, whose `product_note` reads `status: shipped` or `status: closed` with a work link and a `shipped: <date>` in the period. Group by the `theme:` slug.
- Leave out `praise` and `idea` records, and closed records whose work did not ship.

## User-facing changes

- `change-pipeline` reports dated in the period (files mode: `system/store prior-report <product> change-pipeline` and the files beside it in `outputs/reports/`; Quiver: `list_artifacts`, titles starting `Change Pipeline`). Each user-facing group has a GTM brief and a changelog draft.
- Public release notes or a changelog page from the sources in the context, for the link.

## Matching

A shipped theme matches a change when the theme's work link (the issue or pull request) is the change's link, or the change's pull request closes that issue. When unsure, leave the pair out and list it under "Not matched" in your reply to the person, not in the post.

Each matched pair needs one public link the reader can open: the release note, the changelog entry, or the docs page. No public link: leave it out of the post.
