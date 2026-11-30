# Finding what changed

Part of the `changelog` skill. Open when collecting the changes for an entry, from git or from what the person hands over.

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
