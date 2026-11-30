# journey-audit

Walks your product the way a brand-new developer would, through the seven stages of the developer journey: Discovery, First Impression, Onboarding Setup, First Value, Adoption, Expansion, and Advocacy. Each stage gets a score from 1 to 5 (35 is perfect), a time against its benchmark, and a pass or fail on each check, with links. The friction it finds becomes up to five fix decisions.

- **Schedule:** `weekly 2 09:05` (Tuesdays). Off by default; add `journey-audit` to `ENABLED_JOBS` in `os.conf`.
- **Run by hand:** `system/run-job journey-audit [product]`. Force a full walk: `JOURNEY_FULL=1 FORCE=1 system/run-job journey-audit`.
- **Full or changed pages only:** the first run, and the first run of each month, walk every stage. Other weeks re-check the pages it read last time and walk only stages with a changed page, a score under 4, a new release, or an open DX note from your team (`knowledge/dx-notes.md`, written with the `dogfooding` skill).
- **Reads:** your product context (audience, start page, what First Value means for your users), public pages, and public repos.
- **Writes:** one report through the store, plus its own page and score history in `state/journey-audit/<product>/`.
- **Silent:** a quiet week with nothing changed prints one line and saves nothing.

## What it never does

It never signs up, logs in, joins a waitlist, fills in a form, pays, runs code, or installs anything. Sign-up usually stops the walk inside Onboarding Setup. The report says where it stopped and what the form asked for, and in full runs one decision asks you to walk those stages yourself with a test account.

## Needs

- The `## Developer journey` section of `profile/<product>/audience.md` filled in (start page, First Value in your users' words, and any benchmarks you want instead of the defaults), or the same in your Quiver audience.
- Optional, in `os.conf`:

```
JOURNEY_DOMAINS="acme.example docs.acme.example"     # hosts web fetch may read; links in your own channels and audience are added
PRODUCT_REPOS="acme/acme-node acme/acme-cli"        # public repos whose releases trigger a re-walk
MAX_BUDGET_journey_audit="4.00"                       # a full walk reads many pages
```

## Sample decision

```
- D1 | my-product | journey-audit | Add a task to add the missing import line to the Node quickstart (First Value, Blocker)? | recommend: yes | evidence: https://docs.acme.example/quickstart | artifact: outputs/reports/2026/12/journey-audit-my-product-2026-12-01.md
```
