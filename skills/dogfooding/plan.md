# Planning a dogfooding week

Part of the `dogfooding` skill. Open when the person wants the team to use the product on purpose for a set period.

## The plan

1. **Real work.** Work the team must do anyway, done with the product: the launch post written with the product's own tool, a real bug debugged with its logs, a new hire onboarded through the public quickstart. If the person names a staged exercise, say it is a test and ask for real work.
2. **People and persona.** For each person: the work they will do and the audience persona they use the product as (from the audience in the context). Name what they know that the persona does not, so they can mark insider knowledge.
3. **Logging rules.** One DX note per problem, written at the moment, with this skill. No fixing during the log; a fix is a separate task.
4. **Period and owner.** A fixed number of working days, one owner who reads the log at the end, and the end date.

## The plan layout

```
# Dogfooding Plan <YYYY-MM-DD> (<product>)

## Real work         (one line per task, who does it)
## Personas          (person's role, persona, what they know that the persona does not)
## Rules             (log at the moment with the dogfooding skill; no fixing in the log)
## Period            (start, end, owner of the read-out)
```

Roles only, no names, when the plan is saved to Quiver or shared.

## At the end of the period

Read the open sections added during the period (`system/dx-notes open`) and write a short read-out through the store: problems by stage, by severity, and by how many people hit each, with insider-knowledge findings first. Raise at most three decisions, in the exact format from `skills/job-conventions/SKILL.md`, each a task to fix one problem, blocks first. The feedback loop drafts the issues on its next run.
