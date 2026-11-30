# Quality criteria

The nine criteria of the Stage 6 gate. Each gets a pass or fail, a score from 0 to 10, and specific feedback on a fail. A criterion passes only with a pass and a score of 7 or higher. All nine must pass before the draft is saved as publish-ready.

Score honestly. A 7 means a careful editor would let it through with no changes to that dimension. A 9 or 10 means it is a strength of the piece.

---

## 1. No AI red flags (`ai_red_flags`)

### Checks

The draft reads like a person wrote it, not a model.

### Phrase patterns to catch

1. Throat-clearing openers: "In today's world", "In the ever-evolving landscape of", "It's no secret that".
2. Signposting filler: "It's worth noting that", "It's important to remember", "Let's take a closer look".
3. Fancy verbs standing in for plain ones: "delve", "leverage" (as a verb), "utilize", "harness", "unlock".
4. Empty intensifiers: "truly", "incredibly", "game-changing", "revolutionary".
5. Hedged everything: "can potentially", "may help to", "arguably" stacked in one sentence.
6. Grand abstractions: "a testament to", "the power of", "a rich tapestry".
7. Rule-of-three reflex: every list exactly three items with matching rhythm.
8. "Not just X, but Y" and "It's not about X, it's about Y" constructions used more than once.
9. Question-then-answer reflex: "The result? Faster builds."
10. Recap closers: "In conclusion", "To sum up", "At the end of the day".
11. Fake balance: "Whether you're a beginner or an expert".
12. Over-promised journeys: "Let's dive in", "Buckle up", "Join me as we explore".
13. Emoji or exclamation points the voice profile does not use.

Also flag: paragraphs that all have the same length and shape, bullets that all start the same way, and any phrase on the voice profile's Banned phrases list or the product's words-to-avoid list.

### Pass (7 to 10)

At most one minor pattern, none of them in the headline or opening.

### Fail (0 to 6)

Two or more patterns, any banned phrase, or a pattern in the first three sentences.

---

## 2. Voice consistency (`voice_consistency`)

### Checks

The draft sounds like the author in `profile/voices/<slug>.md`, start to finish, inside the product voice.

### Evaluates

- Identity: the stance and relationship to the reader match the profile.
- Signature phrases: at least two appear, used the way the profile says, never forced.
- Sentence patterns: rhythm, length, and opening moves match.
- Vocabulary: reaches for the "use" list, never the "avoid" list.
- No drift in the middle sections, where voices most often flatten into generic prose.

### Pass (7 to 10)

Someone who knows the author would believe they wrote it.

### Fail (0 to 6)

Generic tone, a missing or forced signature, or vocabulary from the avoid list.

---

## 3. Structure integrity (`structure_integrity`)

### Checks

The post follows the Stage 3 blueprint and the chosen format.

### Evaluates

- Every blueprint section is present, in order, doing its stated job.
- Each section carries its argument step and story beat.
- Hand-offs between sections are explicit; no section could be moved without breaking the flow.
- Headings are parallel and scannable; one H1, no skipped levels.

### Pass (7 to 10)

A reader skimming only the headings gets the argument.

### Fail (0 to 6)

Missing or out-of-order sections, sections that repeat each other, or an argument that only works in a different order.

---

## 4. Hook effectiveness (`hook_effectiveness`)

### Checks

The headline and opening earn the next paragraph.

### Evaluates

- The headline follows its formula and makes a specific promise.
- The opening keeps that promise within three to five sentences.
- At least one open question pulls the reader forward.
- Each of the first three sentences earns the next.
- The opening speaks to the segment's struggling moment, not to everyone.

### Pass (7 to 10)

A member of the segment would keep reading.

### Fail (0 to 6)

A generic headline, an opening that starts with background, or a promise the opening does not keep.

---

## 5. Story integration (`story_integration`)

### Checks

The story shape drives the post instead of decorating it.

### Evaluates

- The chosen shape's beats are present and in the right places.
- Progression runs on consequence and complication ("so", "but"), not "and then".
- Every open question from the hook is answered.
- Triggers sit at their beats and read naturally.
- The ending connects back to the opening with something added.

### Pass (7 to 10)

The narrative and the argument move together.

### Fail (0 to 6)

The story is a frame bolted onto a list, loops stay open, or triggers feel manipulative.

---

## 6. Formatting rules (`formatting_rules`)

### Checks

House formatting.

### Evaluates

- Zero em dashes.
- Clean heading hierarchy.
- Every code block has a language tag and runs as printed.
- Short paragraphs (four sentences or fewer).
- Bold used for real emphasis only (about one per 150 words at most).
- Lists only where items are truly parallel.
- Links are descriptive, not "click here".
- Front matter complete and valid.

### Pass (7 to 10)

No em dashes and at most two minor issues.

### Fail (0 to 6)

Any em dash, a broken code block, or three or more issues.

---

## 7. Completeness (`completeness`)

### Checks

The post delivers everything it promises.

### Evaluates

- The headline's promise is fully kept.
- The core insight from Stage 1 is stated and supported.
- Every claim has its evidence next to it.
- The reader leaves with a concrete next step.
- No "we'll cover this in another post" for something the headline promised.
- Length fits the format: no padding, no gaps.

### Pass (7 to 10)

A reader in the segment could act on the post without searching elsewhere for the core idea.

### Fail (0 to 6)

A missing promised piece, unsupported claims, or no next step.

---

## 8. Authenticity (`authenticity`)

### Checks

Everything in the post is true and honestly framed.

### Evaluates

- No fabricated statistics, studies, quotes, customers, experts, or results.
- First-person experiences are the author's real ones (confirmed in Stage 5 or by the person).
- Limitations are acknowledged where the reader would want them, as `knowledge/editorial-principles.md` requires.
- Competitors are described fairly and with sources.
- The product's role is stated plainly, without overreach.

### Pass (7 to 10)

Nothing invented, and nothing an informed reader would call spin.

### Fail (0 to 6)

Any fabrication fails this criterion outright, regardless of score.

---

## 9. Technical accuracy (`technical_accuracy`)

### Checks

Every technical claim and code example is correct against the real source.

### How to run it

Run `skills/accuracy-review/SKILL.md` on the draft, with the source of truth the person named at the start (a docs URL, repo, spec, package, or live API). Run it last; it is the most expensive check.

### Evaluates

- Names of methods, commands, endpoints, flags, and parameters are exact.
- Types, defaults, limits, and error behavior match the source.
- Every code example runs as printed (or `accuracy-review` explains why it could not run it).
- Figures (performance, pricing, versions) have a dated source.

### Pass (7 to 10)

`accuracy-review` reports no Critical issues and no unresolved open questions.

### Fail (0 to 6)

Any Critical issue, or any claim that cannot be verified. Unresolvable claims go to the person as open questions; never guess to pass the gate.
