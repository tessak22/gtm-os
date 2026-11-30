---
name: writing-clearly-and-concisely
description: "Tighten prose with the rules from William Strunk Jr.'s The Elements of Style (1918, public domain): active voice, positive form, concrete language, needless words cut, parallel structure, emphasis at the end. Use on blog posts, articles, newsletters, and external publication drafts, and inside blog-author (before its quality gate) and external-publication-editor (its prose pass). Do not use on API reference, changelogs, READMEs, or anything where code blocks outnumber prose paragraphs."
---

# Writing clearly and concisely

Apply Strunk's rules to prose paragraphs. The goal is plain, specific sentences where every word earns its place. The rules below are summarized in this skill's own words; the original 1918 text is public domain (Project Gutenberg, https://www.gutenberg.org/ebooks/37134). If you saved the full text as `elements-of-style.md` next to this file (see `skills/THIRD-PARTY.md`), consult its Section V for word-usage edge cases.

Voice comes first: when a rule here conflicts with the author's profile in `profile/voices/` (for example, the author uses deliberate fragments for emphasis), the profile wins for that pattern. Why: the profile is how the author really writes; flattening it makes the piece sound like nobody. Words to avoid come from the product context (`system/store context <product>`).

## When to use

**Yes:**
- Blog posts and articles (called by `blog-author` before Stage 6 scoring)
- External publication review (called by `external-publication-editor`)
- Newsletters, long-form guides, and any piece where prose carries the argument

**No:**
- API reference, changelogs, READMEs, quickstarts
- Code-heavy tutorials, or any file where code blocks outnumber prose paragraphs

Why: reference writing has its own conventions (fragments in tables, imperative steps, exact names), and these rules would rewrite them into worse docs.

## Low-context strategy

On a long draft in a long session, hand the draft to a subagent with this skill and ask for the corrected paragraphs plus a list of changes, instead of loading everything into the main context. Why: a long draft plus its corrections crowds out the rest of the session's work.

## The rules

### Usage

1. **Possessive singular takes 's**, whatever the last letter: "the boss's decision".
2. **Serial comma.** In a list of three or more, put a comma before the final "and" or "or".
3. **Set off parenthetical phrases with commas** on both sides, or not at all.
4. **Comma before a conjunction that joins two independent clauses.**
5. **Do not join independent clauses with a comma alone.** Use a period, a semicolon, or a conjunction.
6. **Do not break one sentence into two with a period.** A dependent fragment needs its main clause (unless the author's voice profile uses fragments on purpose).
7. **An opening participial phrase must describe the sentence's subject.** "Running the query, the index was missing" is wrong; the index did not run anything.

### Composition

8. **One topic per paragraph.**
9. **Start a paragraph with its topic sentence**, and end it consistent with that start.
10. **Active voice.** "We measured it", not "it was measured".
11. **Positive form.** Say what is, not what is not: "she was late", not "she was not on time".
12. **Definite, specific, concrete language.** Name the thing, the number, the tool.
13. **Omit needless words.** Cut "the fact that", "in order to", "it is important to note that", "very", "really", "basically".
14. **Avoid a run of loose sentences** strung together with "and", "but", or "which". Vary the shape.
15. **Express parallel ideas in parallel form**, in lists, headings, and comparisons.
16. **Keep related words together.** Subject near verb, modifier next to what it modifies.
17. **In summaries, keep to one tense.**
18. **Put the emphatic word at the end of the sentence.** The last position carries the weight.

### Words often misused

Watch for: affect and effect, comprise and compose, which and that, less and fewer, imply and infer, its and it's, principal and principle, irregardless (not a word), "very unique" (unique has no degrees), "utilize" (use "use").

## How to apply

1. Read the whole draft once without editing.
2. Check each prose paragraph against rules 8 to 18, then 1 to 7.
3. Check word choice against the misused-words list.
4. Rewrite each sentence that breaks a rule. Keep the author's meaning and voice. Why: the pass makes the writing clearer, not different; changed meaning is an error the author has to catch.
5. Report the changes as a short list (before, after, rule number), or apply them directly when the calling skill says to.
