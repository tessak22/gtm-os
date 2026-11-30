# Report format

The compliance report every audit produces. Fill in one entry per step; keep the section order.

```
# Editorial audit: <draft slug>

**Target surface:** <Medium | dev.to | Hashnode | other>
**Date:** <YYYY-MM-DD>
**Voice:** <profile/voices/ slug, or "product voice">
**Audience:** <segment from the product context>

## Summary

<PASS | FAIL | NEEDS HUMAN JUDGMENT>

<One paragraph on why. On FAIL, name the principles that failed.>

## Step-by-step results

### Step 1: Voice pass
- Status: PASS | FAIL
- Violations: <list with line references, or "none">
- Proposed fixes: <list, or "n/a">

### Step 2: Principle pass (1 to 7)
- Principle 1 (<name from the principles file>): PASS | FAIL | JUDGMENT
  - Violations: <list, or "none">
- <one entry per principle, 2 to 7>

### Step 3: Fact-check pass
- Status: PASS | FAIL
- Unverified claims: <quote, location, what was checked, what was found>
- Broken links: <list>
- Technical errors (from accuracy-review): <list with line references>

### Step 4: Positioning pass
- Status: PASS | FAIL | JUDGMENT
- Drift notes: <list, or "none">

### Step 5: Hygiene pass
- Status: PASS | FAIL
- Fingerprints found: <list>
- Proposed strips: <list>

### Step 6: Prose pass
- Status: PASS | FAIL
- Proposed edits: <before, after, rule>

### Step 7: Human final pass
- Status: PENDING HUMAN REVIEW
- For the human editor: <3 to 5 sentences on what to watch for>

## Action required

<PASS: "Ready for the human final pass.">
<FAIL: "Return to the author. Priority fixes:" then a numbered list.>
<NEEDS HUMAN JUDGMENT: "Decisions needed from a person:" then a numbered list.>

## Auto-correctable fixes

<Exact substitutions you can make if the person approves, or "None. Every remaining item needs editorial judgment.">

## Human overrides

<Any principle the person chose to override for this piece, with their reason. Omit when none.>
```
