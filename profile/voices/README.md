# Voice profiles

A voice profile tells the writing skills how one author sounds. Each author gets one markdown file here, named by slug: `profile/voices/<author>.md` (lowercase, hyphens). `blog-author` lists every file in this folder (except this README) and asks which voice to write in. `external-publication-editor` and `content-distribute` read the same file when they check or adapt a bylined piece.

Your product voice (tone, words to use, words to avoid) lives in your product context, read with `system/store context <product>` (your profile files, or hosted Quiver from QuiverGTM.dev). Every author profile inherits those rules. A voice profile layers one person's identity on top.

For brand posts with no byline, create a profile for the brand itself (for example `profile/voices/<brand>.md`) written in the collective "we".

## The contract

Every profile has these six sections, in this order, with these exact headings. The seventh is optional and worth adding.

1. **Identity.** One or two paragraphs: tone, energy, and the author's relationship to the reader. Who is this person to the reader, and what is their stance?
2. **Signature phrases.** Five to eight recurring turns of phrase, each with a note on when to use it.
3. **Sentence patterns.** Preferred structures, rhythm, and opening moves. For example: "short declarative openers", "code before explanation", "question, then a one-line answer".
4. **Vocabulary, use.** Words and phrases this author reaches for.
5. **Vocabulary, avoid.** Words and phrases this author avoids.
6. **Banned phrases.** Phrases this author never uses. This is the anti-AI-slop list. Be aggressive: catch common model tells ("delve into", "it's worth noting", "in the ever-evolving landscape").
7. **Story domain** (optional). The examples, references, and scenes this author draws from, so drafts pick examples that sound like them.

`example-author.md` is a filled-in profile for a fictional author. Use it to see the shape.

## Adding a voice

1. Copy the example: `cp profile/voices/example-author.md profile/voices/<your-name>.md`
2. Replace every section with your own voice. The best source is your own writing: paste three or four posts you are proud of into a session and ask for a draft profile in this format, then edit it until it sounds like you.
3. Run `blog-author`, pick your voice, and read the draft out loud.
4. Fix the profile, not the draft, when something sounds off. The next draft gets better.

No skill changes are needed. The skills read this folder at run time.
