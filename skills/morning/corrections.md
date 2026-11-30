# Corrections become tests

When the person says no to a decision and gives a reason ("skip 3, that event is a vendor pitch"), or corrects a draft ("never open with a question", "that fact is wrong"), offer once, in one line, to save it as a regression case: "Save this as a test for <job> so it does not come back?" Do not offer again for the same item, and do nothing without a yes.

On a yes:

1. Write `jobs/<job>/evals/case-<next number>.md` in the same format as the job's other cases: a `# <job> eval case <n>: <short description>` heading, the run facts, the context sections the run used, and the inputs that produced the item (taken from the item's report and its evidence page). Keep public URLs. Replace people's names, emails, and handles with placeholders such as "a forum user", and use `example.com` for any address.
2. Add the expectation to `jobs/<job>/evals/expected.md`: a comment line `# case-<n>: <the person's reason, in their words>`, then `case-<n>: <pairs>`, listing the decisions the run should have raised (for a no with a reason, the run's other decisions without that item; `none` if nothing should have been raised). For a draft correction, also propose a `Never:` line for `jobs/<job>/expectations.md` when the correction is a phrase the checks can catch; that line is a separate change and goes through the gate.
3. Run `system/review --paths jobs/<job>/evals` and fix any finding. Then run `system/eval <job>` once and tell the person whether the job already handles the case. The approved case is kept even when it fails today: it is the test. When it fails, offer to fix the job (a change that goes through the gate, so the fix must make the case pass), or to add a task to fix it.
