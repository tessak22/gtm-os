# Capture: sources, records, types, matching

Part of the `feedback-loop` job.

## Sources

| Source | How | Seen key |
|---|---|---|
| Knowledge inbox | The facts list inbox files not yet captured. Read each; most are not feedback (skip those, still mark them seen) | the file path |
| DX notes (the team's own use) | The facts list open sections of `knowledge/dx-notes.md` not yet captured. Read the section; it already holds the stage, type, severity, and exact output. `public: no`; Who is "the team (dogfooding)" | the key in the facts (`knowledge/dx-notes.md#<date>-<slug>`) |
| Feedback repos | The facts list new issues per repo. Read a body with `gh issue view <url> --json title,body,labels,createdAt` (never ask for the author or comments) | the issue URL |
| Meeting notes (optional connector) | Only the tools in the facts. Meetings in the capture window; read notes, and the transcript only when the notes lack the problem | the meeting ID |
| Quiver (Quiver mode) | `list_research_entries`: entries titled `Feedback:` are records; other entries with a product signal may hold feedback | the entry ID |

Check `system/memory seen feedback-loop <product> <key>` before reading a source the facts do not already filter. After a source's records are saved (or it held no feedback): `system/memory mark-seen feedback-loop <product> <key>`.

## What counts

Concrete feedback from a developer, prospect, partner, or teammate about the product. Skip internal planning, hiring, strategy, and personal content.

| Type | Use when | Routes |
|---|---|---|
| bug | The product does something wrong or not what its docs say | Yes |
| docs | The docs are missing, wrong, or unclear | Yes |
| dx | Friction using the API, SDK, or CLI that is not a bug | Yes, when two or more voices or it blocks someone |
| feature | A clear gap a user of the product as built would expect | Yes, when two or more voices |
| idea | An opinion on design or direction, a nice-to-have | No, kept for trends |
| praise | Something specific that worked well | No, kept for trends |

When unsure between feature and idea, pick idea.

## The record

Files mode: one file per voice and problem, `outputs/feedback/<product>/<YYYY-MM-DD>-<slug>.md` (the date the person said it):

```
---
title: "Feedback: <problem in under 80 characters>"
date: <YYYY-MM-DD>
type: <bug|docs|dx|feature|idea|praise>
theme: <kebab-case slug, three to six words naming the cause>
source: <issue URL, meeting link, or inbox file path>
public: <yes when the source is a public issue, else no>
status: <new, or kept for idea and praise>
work: none
shipped: none
---
Problem: <one to three sentences, paraphrased>
Ask: <what they asked for, paraphrased, or none>
Who: <a short description, never a name>
Severity: <blocks|slows|annoys>
Workaround: <what they do instead, or none>
```

Quiver mode: `save_research_entry` with the same title, `research_date`, `product_signal` true, `contact_company` when known (never a contact name), the body lines above plus `Source:` in `raw_notes`, and `product_note` exactly `feedback; status: new; work: none; theme: <slug>`. Later state changes update `product_note` only, never `raw_notes`, since an update replaces the notes.

DX notes are the team's voice. All of them together count as one voice in the routing test, never as outside developers; a bug or docs note still routes on its own. Why: two teammates hitting a problem is not two customers asking for it.

## Matching

Before you create a theme, compare the new problem with existing records by cause. If one matches, reuse its theme slug. If the same voice from the same source already has a record on that theme, skip it.
