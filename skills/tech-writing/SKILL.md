---
name: tech-writing
description: "Core technical writing framework: developer-first ordering, structures for API reference, tutorials, READMEs, and changelogs, a code example checklist, terminology consistency, and common fixes. Use when writing or improving any technical content (docs, tutorials, API reference, READMEs, changelogs), when asked how to structure technical content, or when reviewing a code example for quality. Use before or alongside readme-writer and changelog."
---

# Technical writing

The core principles and patterns for technical content. Before writing, read the product context with `system/store context <product>` for what the product is, who it is for, the voice, and the words to use and avoid. For claims about how the product behaves, check them with `accuracy-review` against the source the person names. Why: a well-written doc that is wrong costs the reader more than a rough one that is right.

## The developer-first principle

The reader wants to get something done. Get them there as fast as possible without skipping what they need.

**The order that works:**
1. What this does (one sentence)
2. Show the code
3. Explain the code
4. Options, edge cases, errors

**Not:**
1. Background and motivation
2. Architecture overview
3. Eventually, some code

For every section, ask: does this have to come before the working example? If not, put it after. Why: most readers stop reading once they have working code, so anything before it is a cost every reader pays.

## Content type structures

### API reference page
```
# <Endpoint or method name>
<One sentence: what it does and when to use it.>

## Request
<Method, URL or signature, parameters table>

## Example
<Complete runnable example>

## Response
<Response shape with realistic values>

## Errors
<Error codes relevant to this endpoint>
```

### Tutorial
```
# <Goal-oriented title: what the reader will accomplish>
<What you'll build, prerequisites, estimated time>

## Step 1: <verb phrase>
<Minimal explanation, then the code>

## Step 2: ...

## What you built
<One-paragraph recap and a link to the next logical step>
```

### README or quickstart
```
<One-line description>

## Install
<One command>

## Quick start
<Shortest complete working example>

## What's next
<Links to deeper docs>
```

### Changelog entry
```
## <version>, <YYYY-MM-DD>

### Breaking changes
<If any, lead with these>

### New
### Fixed
### Deprecated
<What is going away and what to use instead>
```

See `readme-writer` and `changelog` for the full versions.

## Code example checklist

- [ ] All imports present and correct
- [ ] Authentication shown, or clearly noted as assumed
- [ ] No undefined variables
- [ ] The example actually runs; it is not pseudocode
- [ ] Language tag on the code block
- [ ] Typed languages use real types, not `any`
- [ ] Error handling present if the example is longer than three lines
- [ ] Comments explain why, not what
- [ ] Placeholders explained (where to find the API key)
- [ ] Output or response shown, even as a comment with the shape

## Terminology consistency

Pick one term per concept and use it everywhere. Why: a developer reads a new word as a new thing, and goes looking for the difference. Your words to use and words to avoid come from the product context. Keep a short table of your own in the product profile (`profile/<product>/voice.md`) or in Quiver's vocabulary fields, in this shape:

| Use | Not |
|---|---|
| endpoint | route, path, API (when you mean one endpoint) |
| API key | token, credential (in user-facing docs) |
| developer | user (when addressing a technical audience) |

## Common fixes

**Weak opening, lead with the outcome**
- Before: "Our export endpoint allows you to export data from your workspace."
- After: "Export any workspace to CSV in one call."

**Feature description, lead with the reader's outcome**
- Before: "The search API performs full-text search across multiple indexes."
- After: "Search every index at once and get one ranked list back, no merging on your side."

**Passive to active**
- Before: "The response is returned as a JSON object."
- After: "Returns a JSON object."

**Future to present**
- Before: "This will return an array of results."
- After: "Returns an array of results."
