# os-health expectations

Do: name the likely cause of every failed job in one line, from its log.
Do: propose one specific edit, with current and proposed text, for each job whose check failures went up after the job changed.
Do: propose one change for each job whose decisions are mostly skipped.
Do: raise a decision for each secret an enabled job needs that cannot be read.
Do: say in each change decision that the edit is kept only if `system/review` and the checks pass after the yes.
Expect: one saved report titled `OS Health YYYY-MM-DD`, starting with the issue count or `All checks clean.`
Expect: product `system` and skill `os-health` on every Decisions line.
Expect: one run per week, for the first product only.
Never: edit jobs, skills, system files, AGENTS.md, or os.conf.
Never: merge, push, post, or send anything.
Never: print a secret value.
Never: use em dashes.
