---
name: readme-writer
description: "Write, improve, or audit a README or quickstart for the cold-start developer: understand it in five seconds, install in ten, first working call in two minutes, clear next steps. Use when asked to write a README for a package, repo, SDK, CLI, or example project, to improve an existing README, or to audit one for completeness or time to value."
---

# README writer

READMEs and quickstarts built for the developer who has never seen the project. Read the product context with `system/store context <product>` for what the product is, who it is for, and the voice. Follow `tech-writing` for structure and the code example checklist, and run `accuracy-review` on the finished README against the repo it describes. Why: a README is often the first code a developer runs; if it fails, they leave.

## The core metric: time to first working call

A README succeeds when a developer gets from zero to a working call without leaving the page. Measure every section against that. Why: every jump to another page is a place the reader can give up.

Order:
1. What it is (5 seconds to understand)
2. Install (10 seconds)
3. Working example (2 minutes to copy, configure, run)
4. Everything else

## Template

```markdown
# package-name

<One line: what it is and who it is for. No marketing copy.>

## Requirements

<Runtime and version, accounts or keys needed. Before install, never after (see "The buried prerequisite" below).>

## Install

npm install package-name

## Quick start

<The shortest complete, runnable example of the main use case:
import, auth, the call, and handling the response. Show the output.>

## What you can do

<Only if there are several major features: a short list with links.>

## Authentication

<One paragraph: where to get a key, how to pass it.>

## Examples

<Two or three focused examples for common cases the quick start does not cover.>

## Errors

<The most common errors and what they mean.>

## Docs

- <Full reference>
- <Product docs home>
- <Where to report an issue>
```

## Audit checklist

- [ ] Is the one-line description accurate and free of jargon?
- [ ] Are requirements stated before install?
- [ ] Is install a single command?
- [ ] Does the quick start run with no changes beyond adding a key?
- [ ] Does the quick start show what comes back?
- [ ] Is auth explained, not just "set your API key"?
- [ ] Are the most common use cases covered?
- [ ] Are there links to deeper docs?
- [ ] Is anything on the first screen better placed lower?
- [ ] Does any section assume knowledge not yet introduced?

## Common failures

**The wall of features.** Lists everything before showing anything. Fix: quick start first, features second.

**The incomplete example.** Shows the call but not the import, or the result but not the call. Fix: every example stands alone.

**The missing output.** The example runs but the README never shows what comes back. Fix: add a comment with the response shape.

**The undefined variable.** `apiKey` appears with no word on where it comes from. Fix: show the environment variable setup or link to auth.

**The buried prerequisite.** "Requires Node.js 20+" at the bottom, after the reader already failed to install. Fix: requirements at the top.
