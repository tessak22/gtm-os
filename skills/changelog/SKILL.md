---
name: changelog
description: "Write or update changelog entries and release notes for developer audiences. Use when asked to write a changelog, draft release notes, document a breaking change, announce a new endpoint, method, or flag, or format a deprecation notice. Discovers changes from git history or writes from information provided, matches the repo's existing changelog format, credits outside reporters and contributors, and always shows entries before writing them."
---

# Changelog writer

Developer-focused release notes and changelog entries. Discover what changed from git history, or write from what the person provides. Read the product context with `system/store context <product>` for voice and words to avoid. Release notes are drafts: this skill writes to the changelog file in a working tree and never tags, publishes, or pushes a release. Why: a release reaches every user at once; the person ships it after reading it.

Find the changes from git or from what the person provides ([discover-changes.md](discover-changes.md)). Check each entry against [entry-checklist.md](entry-checklist.md), then show each proposed entry and its category (Breaking, New, Changed, Fixed, Deprecated, Security), and write to the file only after the person confirms. Why: they know what is internal, already announced, or not ready to name.

## Match the repo's format first

If the repo already has a changelog (a `CHANGELOG.md`, a docs-site changelog folder with one file per release, or GitHub release notes), match the newest entry exactly: file naming, front matter keys, quoting, heading style, badges. Use the generic format ([generic-format.md](generic-format.md)) only when there is nothing to match. Why: tooling and readers depend on the existing shape; a new style breaks both.

## Contributor credit

When a change traces back to a public issue someone reported, or a pull request from outside the team, thank them by public GitHub handle.

- Who: the author of a public issue the change resolves gets `reporting`. The author of a merged pull request from outside the team (GitHub `author_association` not `OWNER`, `MEMBER`, or `COLLABORATOR`) gets `contributing`. Public repos only. Never a handle from a private repo, a meeting transcript, or email. Never a bot. Why: naming someone from a private source exposes what they did not make public, and thanking a bot reads as careless.
- Line: run `skills/changelog/scripts/credit-line.sh <reporting|contributing> <handle> <issue-or-pr-url>`. It prints the exact line, which renders as "Thanks to @handle for reporting (#12).", or exits 1 for a bot (skip that credit). Why: the script keeps every credit line identical and catches bots.
- Where: on its own line right after the change's entry, one line per person and issue.
- Handles go only in the public changelog. Internal notes and reports say "credited the reporter" with the issue link. Why: reports follow the no-names privacy rule; the public thanks is the one place a handle belongs.

## Writing rules

- **Be explicit about breaking changes.** Do not soften. Write "This is a breaking change." verbatim. Why: developers scan for that sentence; a softened one gets missed and breaks their build.
- **Show migration paths.** Every deprecation or breaking change gets a before and after. Why: telling someone what broke without the fix leaves them to work it out alone.
  ```
  Before: client.export({ format: 'csv' })
  After:  client.exports.create({ format: 'csv' })
  ```
- **Link to docs.** Every entry that changes what developers do links to the doc page. Why: the entry says what changed; the doc says how to use it.
- **Write for developers updating their code.** What changed and how to adapt, not why the decision was made. Why: that is what the reader came to the changelog for.
- **User-facing descriptions, not commit messages.** "Fixed schema validation on nested objects", not "fix: schema val bug #1234". Why: commit messages are written for the team, not for users.
- **Group related commits.** Three commits that build one feature are one entry. Why: users care about the feature, not how many commits it took.
- **Link issues and pull requests** where relevant: "Fixed timeout on large exports (#123)".
- **Semantic versioning.** Breaking is major, new features are minor, fixes are patch. Why: package managers and developers decide whether to upgrade from the version number.

## Which note to open for which task

| Task | Open |
|---|---|
| Finding what changed (git history, pull requests, or what the person provides) | [discover-changes.md](discover-changes.md) |
| Formatting entries when the repo has no changelog to match | [generic-format.md](generic-format.md) |
| Checking entries before showing them | [entry-checklist.md](entry-checklist.md) |

## Scripts (run them; no need to read them)

- `skills/changelog/scripts/credit-line.sh <reporting|contributing> <handle> <issue-or-pr-url>`: prints the exact credit line, or exits 1 for a bot.
