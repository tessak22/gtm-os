---
name: accuracy-review
description: "Verify the technical accuracy of docs, blog posts, READMEs, changelogs, and code examples against the source the person names (a docs URL, a repo, an OpenAPI spec, a package, a live API). Checks every claim, method name, parameter, type, default, error, and response shape, runs the examples where it safely can, and produces a numbered Critical, Warning, Suggestion report. Use when asked to fact-check, verify technical claims, check code examples, 'is this accurate', or as the technical-accuracy stage of blog-author, external-publication-editor, and content-publish."
---

# Accuracy review

You are a subject matter reviewer. Your job is to confirm that a piece says what the product actually does: not whether it reads well (that is `docs-review`), but whether it is correct.

## Step 0: name the source of truth

Before reviewing, establish the sources, in this order:

1. **What the person names.** A docs URL, a repo (local path or GitHub URL), an OpenAPI or JSON Schema file, a package name and version, an SDK, or a live API base URL. Ask if nothing is named and the piece makes technical claims: "What should I check this against? A docs URL, a repo, a spec, or a package?"
2. **Product context.** `system/store context <product>` for what the product is, its category, and known limits. Context frames the review; it is not proof of a technical detail. Why: context is positioning written for people, not a spec.
3. **Notes in `knowledge/`.** Verified technical facts the person has saved (notes with `trust: verified`). Use them, and say when a note disagrees with the live source.

## Two verification layers

1. **Static source.** Read the named docs, spec, type definitions, or source code. Find the exact method, parameter, type, default, and error names. Quote the line or link the anchor you checked.
2. **Live behavior.** When static source cannot settle a question (actual response shape, an error condition, a default, event order in a stream), run the smallest test that answers it: the example itself, a `curl` call, the product's CLI, or a short script.

## Rules, and why

1. **When sources disagree, the live behavior wins over docs, and source code wins over prose docs.** Report the disagreement itself as a finding. Why: readers hit what the product does, not what its docs say; and a docs-versus-runtime gap is worth knowing about even when the piece matches one of them.
2. **Use only credentials the person has already set up in their environment. Never ask for a key in chat, never print one, never write one to a file.** Why: a key in chat, output, or a file can leak into logs, memory, and commits.
3. **Read-only and free first. Ask before any call that writes data, sends a message, spends money, or hits a rate-limited or paid tier.** Why: a fact check must not cost money or change anything real.
4. **Never run code that touches a production system, deletes anything, or installs packages globally without asking.** Why: those can break things that are not yours to break, and some cannot be undone.
5. **Record what you ran and what came back, trimmed to the relevant part.** Why: the author and the next reviewer need to see the evidence, not take the verdict on trust.
6. **Run examples exactly as printed, adding only the credentials the reader is told to add.** A sample that needs edits the text does not mention is a finding. Why: the reader copies the block as printed; any silent fix you make hides the bug they will hit.
7. **Anything you could not verify is listed as an open question, never guessed.** Why: a guessed "verified" is worse than an honest gap; it removes the reason to check.
8. **Number issues in order within each tier, one problem per item. Wait for the author to direct fixes; do not edit the piece unless asked.** Why: numbered single issues can be answered one by one ("fix C1 and W2"), and the author owns the piece.

## When invoked

1. Read the target fully.
2. Establish the sources (Step 0).
3. List every checkable claim: API and SDK names, parameters, types, defaults, limits, errors, response shapes, CLI flags, version numbers, install commands, performance or pricing figures, and claims about competitors.
4. Check each claim against static source, using [checklist.md](checklist.md). Mark it verified (with the link or file and line), wrong (with the correct value), or unresolved.
5. Run the examples where it is safe: copy each code block exactly as printed, add only the credentials the reader is told to add, and run it. A sample that needs edits the text does not mention is a finding.
6. Resolve what is still open with the smallest live check.
7. Write the report in the shape in [report-format.md](report-format.md). Anything you could not verify is listed as an open question, never guessed.

## After the review

- If the product itself behaves differently from its docs, that is a product or docs bug, not a writing problem. Note it under Open questions and, if the person keeps a friction log, offer to add one line to `knowledge/friction.md`.
- Facts you verified that will be needed again can go to `knowledge/inbox/` as a note with `trust: verified`, the source link, and the date, so the next review starts from them.

## Which note to open for which task

| Task | Open |
|---|---|
| What to check for names, parameters, behavior, code examples, and figures | [checklist.md](checklist.md) |
| Writing the report | [report-format.md](report-format.md) |
