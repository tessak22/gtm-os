---
name: changelog
description: "Write or update changelog entries and release notes for developer audiences. Use when asked to write a changelog, draft release notes, document a breaking change, announce a new endpoint, method, or flag, or format a deprecation notice. Discovers changes from git history or writes from information provided, matches the repo's existing changelog format, credits outside reporters and contributors, and always shows entries before writing them."
---

# Changelog writer

Developer-focused release notes and changelog entries. Discover what changed from git history, or write from what the person provides. Read the product context with `system/store context <product>` for voice and words to avoid. Release notes are drafts: this skill writes to the changelog file in a working tree and never tags, publishes, or pushes a release.

## Mode 1: discover from git

### Step 1: find the last release

```bash
git describe --tags --abbrev=0
```

No tags: use the first commit. Note the tag.

### Step 2: list commits since then

```bash
git log <last-tag>..HEAD --oneline
```

Also read merged pull request titles and bodies when the repo is on GitHub (`gh pr list --state merged --search "merged:>=<tag date>"`); they usually describe the change better than commit messages.

### Step 3: read the existing changelog

- No changelog file: create `CHANGELOG.md` in the format below.
- If one exists, read the `[Unreleased]` section and the newest released entry.
- Add only what is missing. Skip changes already documented.
- Skip internal changes with no user impact (CI, formatting, refactors with no behavior change).

### Step 4: show before writing

Show each proposed entry and its category (Breaking, New, Changed, Fixed, Deprecated, Security). Write to the file only after the person confirms.

## Mode 2: write from provided information

When there is no git context, or the person hands over the changes, write from that. Same confirmation step.

## Match the repo's format first

If the repo already has a changelog (a `CHANGELOG.md`, a docs-site changelog folder with one file per release, or GitHub release notes), match the newest entry exactly: file naming, front matter keys, quoting, heading style, badges. Use the generic format below only when there is nothing to match.

## Generic format

Follows [Keep a Changelog](https://keepachangelog.com) conventions.

```markdown
## [Unreleased]

### Breaking changes
<Lead with these. Say exactly what breaks and what to do instead.>

### New
- New endpoint, parameter, method, or flag: what it does in one line

### Changed
- Behavior changes that are not breaking but developers should know about

### Fixed
- What was wrong, what is right now

### Deprecated
- What is going away, when, and what to use instead

### Security
- Security fixes, if any
```

Include only categories that have entries. No empty `### Fixed`.

## Contributor credit

When a change traces back to a public issue someone reported, or a pull request from outside the team, thank them by public GitHub handle.

- Who: the author of a public issue the change resolves gets `reporting`. The author of a merged pull request from outside the team (GitHub `author_association` not `OWNER`, `MEMBER`, or `COLLABORATOR`) gets `contributing`. Public repos only. Never a handle from a private repo, a meeting transcript, or email. Never a bot.
- Line: run `skills/changelog/scripts/credit-line.sh <reporting|contributing> <handle> <issue-or-pr-url>`. It prints the exact line, which renders as "Thanks to @handle for reporting (#12).", or exits 1 for a bot (skip that credit).
- Where: on its own line right after the change's entry, one line per person and issue.
- Handles go only in the public changelog. Internal notes and reports say "credited the reporter" with the issue link.

## Writing rules

- **Be explicit about breaking changes.** Do not soften. Write "This is a breaking change." verbatim.
- **Show migration paths.** Every deprecation or breaking change gets a before and after:
  ```
  Before: client.export({ format: 'csv' })
  After:  client.exports.create({ format: 'csv' })
  ```
- **Link to docs.** Every entry that changes what developers do links to the doc page.
- **Write for developers updating their code.** What changed and how to adapt, not why the decision was made.
- **User-facing descriptions, not commit messages.** "Fixed schema validation on nested objects", not "fix: schema val bug #1234".
- **Group related commits.** Three commits that build one feature are one entry.
- **Link issues and pull requests** where relevant: "Fixed timeout on large exports (#123)".
- **Semantic versioning.** Breaking is major, new features are minor, fixes are patch.

## Entry checklist

- [ ] Breaking changes in their own section, listed first
- [ ] Each breaking change has a migration example
- [ ] New features link to the doc page that explains them
- [ ] Deprecations state the removal timeline
- [ ] No marketing language ("exciting", "powerful", "seamless") and nothing from the words-to-avoid list
- [ ] Dates in ISO format (YYYY-MM-DD)
- [ ] Version follows semver
- [ ] Only categories with entries
- [ ] Descriptions are user-facing
- [ ] Changes from a public issue or an outside pull request carry the credit line
- [ ] New API surface claims checked with `accuracy-review` against the release itself
