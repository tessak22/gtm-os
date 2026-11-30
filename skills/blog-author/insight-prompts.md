# Insight prompts

Stage 1, first tournament. An insight prompt is a question you ask of the take to pull out the idea worth a whole post. Score each on goal fit, pain fit, stage fit, and insight strength (1 to 5 each, 20 possible). Apply the winner to write the core insight in 2 to 4 sentences.

Slugs: `most-get-wrong`, `postmortem`, `repeated-pattern`, `changed-my-mind`, `unspoken-cost`, `borrowed-idea`, `read-the-source`.

---

## What most people get wrong (`most-get-wrong`)

**Ask:** What does the segment widely believe about this topic that the evidence does not support?

**Use when:** the take pushes against a common default, and you can show why with something checkable (a measurement, a source file, a documented behavior).

**How:**
1. State the common belief in the segment's own words, fairly.
2. Show the evidence that breaks it.
3. Say what is true instead, and what the reader should do differently.

**Example:** "Most teams add a cache when a page is slow. In the three cases we profiled, the cache hid an N+1 query that kept growing."

**Pairs with:** `myth-buster` format, `contrarian-claim` headline, `paradox` framework.

---

## Postmortem (`postmortem`)

**Ask:** What broke, why did it break, and what did fixing it teach?

**Use when:** there is a real incident, failed launch, or bug with a clear cause. Never invent one.

**How:**
1. The symptom, as the reader would have seen it.
2. The investigation, including wrong turns.
3. The root cause, stated plainly.
4. The fix and the change in practice that keeps it from coming back.

**Example:** "Our signup emails went to spam for nine days. The cause was a DNS record we never knew a vendor had changed."

**Pairs with:** `mistakes-made` format, `chronological` or `in-medias-res` story, `behind-the-scenes` headline.

---

## The pattern across cases (`repeated-pattern`)

**Ask:** What keeps showing up across several different situations, and what does it mean?

**Use when:** you have seen the same thing in multiple codebases, customers, or launches, and can name it.

**How:**
1. Show two or three cases briefly.
2. Name the pattern they share.
3. Explain the mechanism behind it.
4. Give the reader a way to spot it in their own work.

**Example:** "Every slow onboarding flow we reviewed asked for a credit card before the first successful call."

**Pairs with:** `named-framework` format, `named-method` framework, `parallel` story.

---

## What changed my mind (`changed-my-mind`)

**Ask:** What did the author (or the team) used to believe, and what made them stop?

**Use when:** the author has a real before and after, and the reader is likely holding the "before" view now.

**How:**
1. The old belief and why it made sense at the time.
2. The moment or evidence that cracked it.
3. The new view and what it changed in practice.

**Example:** "I used to write docs after the code shipped. One support week changed that."

**Pairs with:** `contrast` story, `inversion` framework, `belief-reversal` trigger.

---

## The cost nobody counts (`unspoken-cost`)

**Ask:** What does the current way quietly cost that people in this segment rarely say out loud?

**Use when:** the segment has accepted a hidden tax (time, risk, money, morale) as normal.

**How:**
1. Describe the accepted practice without judgment.
2. Make the hidden cost concrete and, where you can, measured.
3. Show a way to reduce it.

**Example:** "The weekly dependency bump looks like ten minutes. Across a year it was our largest single source of broken builds."

**Pairs with:** `fix-walkthrough` format, `hidden-problem` and `cost-of-waiting` triggers.

---

## The idea borrowed from another field (`borrowed-idea`)

**Ask:** What does a different discipline already know that solves this segment's problem?

**Use when:** the take connects two areas the reader does not usually put together, and the connection holds up technically.

**How:**
1. The problem in the reader's field.
2. How another field handles the same shape of problem.
3. The translation, including where it does not fit.

**Example:** "Air traffic control solved alert fatigue decades ago. Your on-call rotation can use the same rule."

**Pairs with:** `outsider-guide` format, `unlikely-comparison` headline, `both-not-either` framework.

---

## I read the source (`read-the-source`)

**Ask:** What does the thing actually do, according to its code, spec, or raw output, compared with what its docs or reputation imply?

**Use when:** the author read the source of a library, protocol, or tool and found a difference that matters. Distinctive to technical writing.

**How:**
1. The common understanding, with a link to the docs that create it.
2. The code, spec, or output, linked to the exact lines.
3. The gap, and what it means for the reader's code.

**Example:** "The retry option says it backs off exponentially. Line 212 says it backs off exactly once."

**Pairs with:** `one-case-deep` format, `proof-first` headline, `concrete-specifics` trigger. Always run `accuracy-review` on the cited lines.
