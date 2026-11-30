# Route and close

Part of the `feedback-loop` job.

## The routing test

Offer a record for filing when its type routes (see capture.md) and one of these holds: it is a bug or docs item; two or more distinct voices share its theme; its severity is `blocks`. Offer one decision per theme, using the oldest unoffered record on it, and list the other voices in the draft. Then set every record on that theme to `status: offered` (files: edit the front matter; Quiver: `product_note`).

A theme that already has a routed record is not offered again: add the new voices to the report's Route section as "joins <work URL>".

## The issue draft (in the report)

```
### Draft issue: <title, the problem in plain words>
Where: <tracker: the person's issue tracker from the context or sources, else "your issue tracker">
Type: <bug|docs|dx|feature>
Body:
<the problem in two or three sentences>
Who hit it: <count> developer(s): <short descriptions, no names>
Severity: <blocks|slows|annoys>. Workaround: <or none>
Sources: <public issue URLs only; private sources say "a customer call" or "an email">
```

Never put a meeting link, inbox path, or private URL in the body; the body may end up public.

## After the person files it

The morning queue asks the person for the issue link and records it: `status: routed`, `work: <url>`. The job never sets `routed` itself.

## Close: checking shipped work

- GitHub work: the facts list each routed record as `shipped`, `open`, `not-shipped`, or `unknown`.
- Other trackers: with a connector in the facts, read the item's status (done or completed is shipped; canceled is not-shipped). Without one, leave it and say so under Coverage.
- `not-shipped`: change nothing; list it under Close as "closed, not shipped".
- `shipped`: set `status: shipped` and `shipped: <date>` on every record of that theme (Quiver: `product_note` becomes `feedback; status: shipped; work: <link>; theme: <slug>; shipped: <date>`), then draft one reply per public source and one follow-up note for private sources.

## The reply draft

For a public issue: two or three sentences that read like a person typing in that thread. Thank them for raising it, say what changed in plain words (from the work item's title and any release notes, never beyond what shipped), and at most one link (the release note or docs page). No version or issue numbers, figures, or dates. Never name the reporter.

For a private source: the same content as a short note the person can send, with "Hi," and no name.
