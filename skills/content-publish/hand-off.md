# Hand off

Step 5 of `content-publish` and the decision line that ends it.

## Step 5: hand off

- **Site repo:** commit the post file, run `system/review` on the branch, fix real findings (safe fixes only) and review again until clean. Push the branch and open a pull request with `gh pr create`, as a draft until the publish date. Body: one line on the piece with its store link, the publish date, then sections for safe revisions applied, technical accuracy, build results, review rounds, and decisions left for the person. Never `gh pr merge`, never push to the main branch, never force-push.
- **CMS:** the draft's edit link.
- **Paste-ready:** the file path and the destination.

Then add a task so it is not forgotten: `system/store add-task <product> "Publish <title>" <publish date> <PR, draft, or file link>` (hosted Quiver: `create_task`).

## Output

End with one decision line per piece, in the exact format from `skills/job-conventions/SKILL.md`:

```
- D1 | <product> | content-publish | Review and publish "<title>" (goes live on <YYYY-MM-DD>)? | recommend: yes | evidence: <PR, draft, or file link> | artifact: <store link to the piece>
```

On a yes, the person reviews and publishes it themselves. Distribution comes after it is live: suggest `content-distribute` with the live URL.
