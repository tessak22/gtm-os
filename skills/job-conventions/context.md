# Step 0: context (always first)

1. Run `system/store context <product>`. Its output is the only source for positioning, category, audience, voice, words to use, words to avoid, and competitors. Never take these from memory, a skill, or an older report.
2. If it exits 3 (`Quiver unreachable: ...`): stop all work that depends on positioning (qualifying, scoring, drafting). Output only this, as one decision:
   `- D1 | <product> | <job> | Quiver could not be reached (<reason from the store>); reconnect it with system/doctor, then rerun this job? | recommend: yes | evidence: none | artifact: none`
   Do not save anything to local files as a fallback.
3. If it exits 4 (`missing: profile/<p>/<file>.md` lines): the profile is not filled in yet. Output only one decision naming every missing file:
   `- D1 | <product> | <job> | Fill in profile/<p>/<file>.md, then rerun? | recommend: yes | evidence: none | artifact: none`
   No report, no other output.
4. Then gather the other inputs the job names (prior report, tasks, calendar, competitor changes).

## Products and routing

`os.conf` lists the products in `PRODUCTS`. Every job takes a `product` input: one product name, or `all`. The runner (`system/run-job <job> [product|all]`) runs the job once per product and sets `GTM_PRODUCT` and `GTM_STORE_MODE` (`files` or `quiver`). One report per product. Never mix products in one report unless the job skill says so.
