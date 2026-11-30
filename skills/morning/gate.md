# Changes to jobs and skills

Every change this session makes to a job (`jobs/<job>/`) or a skill (`skills/<skill>/`) goes through the gate before it is kept. That includes auto-fixes of failed jobs, approved `kb-health` and `os-health` fixes, and anything the person asks for in passing.

1. Before the edit, run `git status --short -- <files>`. Copy any file that already has uncommitted changes to `state/gate/backup/` so an undo restores the person's own edits too.
2. Make the edit.
3. Run `system/gate <job-or-skill>` once for each job or skill folder you touched. It runs `system/review` and, when the job has `evals/`, `system/eval`, and prints one line.
4. Every gate passed: keep the change and quote the gate line in the item's result.
5. Any gate failed: undo the whole change. Restore each changed file (`git restore -- <file>` for a file that was clean before, the backup copy otherwise) and delete files you created. Then say so in one line with the gate line and its log path. Never keep a change that failed the gate, and never edit an eval case to make a gate pass.
