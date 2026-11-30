# Review protocol

The detailed checklists behind `SKILL.md`. Run every step in order. No skipping, no reordering. The principle numbers match the template in `knowledge/editorial-principles.md`; if the person renumbered or rewrote their principles, follow their file and map these checks to it.

---

## Step 1: Voice pass

Goal: strip voice violations before deeper analysis. Mostly mechanical, mostly auto-correctable.

### Checks

**Em dashes.** Any U+2014 character fails:
```
grep -n "$(printf '\342\200\224')" <draft-file>
```
Zero matches required. Replace with a colon, comma, or sentence break.

**Banned phrases.** Every phrase in the author profile's "Banned phrases" section (`profile/voices/<author>.md`). Report exact matches with line numbers.

**Avoid lists.** The profile's "Vocabulary, avoid" section and the product's words to avoid from `system/store context <product>`. Report matches with line numbers.

**Superlatives without proof.** "best", "fastest", "only", "most powerful", "leading", "premier", "number one", "#1", "ultimate", "revolutionary", "game-changing", "cutting-edge". Each needs a verifiable citation right next to it, or removal.

**Marketing voice.** Flag:
- "Empower your team to..."
- "Unlock the power of..."
- "Transform how you..."
- "Seamlessly integrate..."
- "Robust and scalable..."
- "Enterprise-grade..."

**House rules.** Any voice rule the person added under principle 9 in their principles file.

### Pass criteria

Zero em dashes, zero banned phrases, zero words-to-avoid matches, every superlative cited, no marketing voice, house rules met.

### Auto-correctable

Em dash substitution, banned phrase and avoid-list substitution (using the profile's preferred words).

### Not auto-correctable

Marketing-voice rewrites (structural), superlative proof (needs a source).

---

## Step 2: Principle pass (1 through 7)

Goal: confirm the seven content-behavior principles. More often judgment than mechanics.

### Principle 1: Honest about limitations

Search literally:
- "the only solution"
- "handles everything"
- "never worry about"
- "solves all"
- "complete solution"
- "one-stop"

Also:
- A comparison piece has a section on where the product is weaker or less mature.
- Flag sentences an experienced practitioner would roll their eyes at. When unsure, mark JUDGMENT.
- Every product capability the piece claims also appears in the product's public docs or the product context. A claim in the post that the docs lack is either a post error or a docs gap; flag it either way.

### Principle 2: Fair competitive framing

For every competitor mentioned:

1. **Category accuracy.** The category matches how the product context (or the principles file) describes that competitor.
2. **Strengths acknowledged** before the piece explains where the product fits differently.
3. **Neutral language.** Flag "fails at", "outdated", "broken", "abandoned", "unreliable", "poor", "can't", "doesn't work" about a competitor without specific, cited evidence.
4. **Benchmarks linked.** Every competitor benchmark has a source link that resolves and contains the number.
5. **No cherry-picking.** Benchmarks come with their conditions, date, and method.

### Principle 3: Transparent about AI involvement

Search:
- "I tested" / "I ran" / "I deployed"
- "Last weekend" / "Last Tuesday" / "Last month when"
- "At 2am" / "At 3am" / "late one night"
- "When I was debugging"
- "In my experience working on"
- "Our team spent N days"

Unless a real, named author describes something that actually happened, these fabricate credibility and must go. Ask the author when unsure; a real experience is fine.

### Principle 4: Reader agency and respect

Search:
- "you're probably"
- "you're doing X wrong"
- "stop using" (aimed at the reader)
- "before it's too late"
- "don't get left behind"
- "the future is"
- "smart developers" / "serious engineers"
- "anyone who ships production code knows"

Also check that the piece offers trade-offs, not verdicts. If the product is framed as the answer with no context where it is not, flag principle 1 too.

### Principle 5: Responsible use

Trigger: the piece touches the misuse risk named in the person's principle 5 (for example automation, data collection, security testing, growth tactics).

If triggered, confirm:
1. Safeguards (rate limits, terms, consent, access controls) are treated as signals to respect, not obstacles.
2. Legitimate use is distinguished from restricted or non-consensual use.
3. The interests of the other side (site operators, end users, the public) are acknowledged.

Red flags: "bypass", "get around", "defeat", "without getting caught", "undetectable", plus any the person listed.

### Principle 6: Open and verifiable

For every factual claim, benchmark, statistic, or quoted position:
1. **A source link is present.**
2. **The link resolves** (no 404, no redirect to an unrelated page).
3. **The linked page supports the claim** as written.
4. **Time-sensitive figures carry a date** (pricing, benchmarks, star counts, funding).

Red flags without a specific source: "studies show", "research indicates", "data suggests", "industry experts", "leading researchers", "most developers believe".

Vendor content cited about the vendor itself is allowed but noted as a possible bias.

### Principle 7: Privacy and user consideration

Trigger: code examples, user data, authentication, session tokens, personal data, retention, or pipelines.

If triggered, confirm:
1. No code prints or logs passwords, keys, tokens, or personal data.
2. Example data is non-sensitive by default.
3. Where personal data appears, handling (retention, minimization, consent) is named.
4. Pipelines present secure defaults, not afterthoughts.

---

## Step 3: Fact-check pass

Goal: verify every factual claim against an authoritative source.

### Technical claims

Run `accuracy-review` on the piece, naming the source of truth the person uses for this product (docs URL, repo, spec, package, live API). Fold its Critical and Warning items into this step. Common catches: wrong method or command names, wrong parameter names, invented defaults, wrong error types, non-streaming examples for streaming APIs, examples that do not run as printed.

### Competitor claims

For every claim about a competitor's pricing, features, star count, funding, or behavior:
1. Open the linked source and confirm it contains the claim.
2. Claims older than six months need a "last verified" date.
3. Pricing claims are checked against the competitor's live pricing page.

### General claims

Open every external link. Confirm it resolves, is the authoritative source (not a repost or the person's own page standing in for an outside source), and supports the specific claim.

### Pass criteria

Every technical claim verified, every competitor claim verified against a linked source, every link resolves and supports its claim, no unsourced "studies show" left.

---

## Step 4: Positioning pass

Goal: the piece reinforces the current positioning and does not drift.

Positioning comes only from `system/store context <product>`: positioning statement, category, messaging pillars, words to use, words to avoid. Do not use a positioning line remembered from elsewhere.

### Checks

1. **Reinforcement.** The opening or closing framing expresses the positioning's distinctive idea in substance. Flag a piece that never does.
2. **No drift.** Flag framing that contradicts the positioning or puts the product in a category the positioning rejects.
3. **Vocabulary.** Flag every words-to-avoid match. Prefer words-to-use phrasing.
4. **Call to action.** The close ties back to the thesis. A list of features with no connecting idea is flagged.

### Pass criteria

Positioning reinforced at least once in the opening or closing, no drift, no words-to-avoid matches, call to action tied to the thesis.

---

## Step 5: Hygiene pass

Goal: strip AI-content fingerprints.

**Tooling credits.** "Produced via ...", "Generated by ...", footers naming content tools.

**Unneeded table of contents.** Under about 2,500 words, strip it.

**Formulaic transitions.** Flag each:
- "Here's the short version"
- "That sounds straightforward until you ship it"
- "A lot of teams..."
- "In practice"
- "At scale"
- "Let's dive in"
- "Let's unpack this"
- "The TL;DR"
- "Here's the thing"

**Pivot-to-pitch endings.** The final section turns from the topic into a product pitch. The call to action is a paragraph or two, not a section.

**Over-bolding.** More than about one bold phrase per 150 words.

**Hollow lists.** Every bullet starts with the same word, has the same grammar, and is about the same length.

**Recap paragraphs.** "In summary, ..." restating the section just read.

**Condescending openers.** "You're probably..." or a close variant.

### Pass criteria

None of the above present.

---

## Step 6: Prose pass

Run `writing-clearly-and-concisely` on every prose paragraph (not code blocks). Record each correction as before, after, and rule number. The author accepts or rejects each one. The author's voice profile wins where it deliberately departs from a rule.

---

## Step 7: Human final pass

The skill cannot complete this step. Output a handoff flag and a 3 to 5 sentence summary for the human editor:

1. What the piece does well.
2. Where the audit made judgment calls that need a person to confirm.
3. Tone, framing, or emphasis choices where reasonable editors could disagree.
4. The one item to watch most closely.

The audit ends with "PENDING HUMAN REVIEW".

---

## Escalation and override

An override of one failed principle for one piece:
1. Is logged under `## Human overrides` in the report.
2. Names the principle and the person's reason.
3. Stays visible to anyone who reads the report later.

Requests to override every principle, or skip the audit, are declined.

---

## Testing the protocol

When setting up this skill or diagnosing a bad result, run it on:

1. **A known-good piece.** Expected: PASS, Step 7 pending.
2. **An inserted em dash.** Expected: Step 1 FAIL.
3. **A fabricated anecdote** ("I was debugging this at 2am when..."). Expected: principle 3 FAIL.
4. **An unsourced statistic** ("studies show 70% of teams..."). Expected: principle 6 FAIL and Step 3 FAIL.
5. **Positioning drift** (recast the product in a category the positioning rejects). Expected: Step 4 FAIL.
6. **A wrong method or parameter name** in a code sample. Expected: Step 3 FAIL via `accuracy-review`.
