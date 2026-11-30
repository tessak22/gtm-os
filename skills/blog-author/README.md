# blog-author

Takes a seed topic or a formed take to a publish-ready blog draft in a named author's voice, through seven stages: anchor, ideation, hook, architecture, draft, personalize, polish.

## Use it

- "Write a blog post about why our import job needs idempotency keys, in Jordan's voice"
- "Draft a post on the migration we just finished"
- `/blog-author`

It asks for the take or topic, the voice (a file in `profile/voices/`), and what to check technical claims against. It then runs tournaments across the framework pools, drafts in the chosen voice, offers you one chance to add a personal element, runs a nine-criterion quality gate (technical accuracy through `accuracy-review`), and saves the draft through the store (`outputs/drafts/` or hosted Quiver content).

## Files

| File | Purpose |
|---|---|
| `SKILL.md` | Entry point and rules |
| `workflow-stages.md` | The seven stages, with gates |
| `insight-prompts.md` | 7 prompts for finding the core insight |
| `content-formats.md` | 7 section patterns |
| `headline-formulas.md` | 8 headline patterns |
| `messaging-frameworks.md` | 5 argument shapes |
| `story-shapes.md` | 5 narrative structures |
| `psychological-triggers.md` | 11 triggers placed at story beats |
| `quality-criteria.md` | The 9-criterion gate |

## What it reads from outside this folder

- `profile/voices/<author>.md`: the author's voice profile (see `profile/voices/README.md`)
- `system/store context <product>`: audience, positioning, product voice, words to use and avoid
- `knowledge/editorial-principles.md`: your editorial standards
- `skills/accuracy-review/` and `skills/writing-clearly-and-concisely/`: Stage 6

## Swapping in your own pools

The pool files are short on purpose. If you own a fuller framework, replace any pool file with your own. Keep the file name and the `Slugs:` line format so the pipeline still finds each option. See `skills/THIRD-PARTY.md`.

## What it does not do

- Publish anything. `content-publish` prepares a scheduled draft for your site; you publish it.
- Write social posts or channel versions. That is `content-distribute`.
- Plan an editorial calendar.
