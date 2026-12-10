---
name: gotchas
description: No domains yet - pitfalls and conventions per domain, from past sessions. Read the domain file before working in one.
---

# Gotchas

Read only the file for the domain you are working in. If the project has `.claude/skills/project-gotchas/SKILL.md`, read its table too; Claude Code loads it by itself as the `project-gotchas` skill, other agents do not.

| Domain | File |
|---|---|

## Adding a gotcha

- Add one when a pitfall was non-obvious or cost real time, or when the user states a fixed convention. Tell the user what you added and where.
- Where it goes:
  - True for anyone working in the current project (its code, build, deploy, test data): the project's `.claude/skills/project-gotchas/<domain>.md`. If that skill does not exist yet, copy `project-skill.md` from this directory to `.claude/skills/project-gotchas/SKILL.md` first. Commit it on the current task branch as its own commit, so it reaches the PR with the work; on the default branch, leave it uncommitted and tell the user.
  - Personal or cross-project (this machine, the user's accounts and tools, a library used in many repos): this skill.
- Format per entry:
  ```
  ## <short title>
  - Symptom: what goes wrong or what the user expects
  - Cause: why
  - Fix: what to do instead
  - Source: where it was verified (version, date, file)
  ```
- New domain: create `<domain>.md`, add a row to the table, and put the domain at the front of the `description`, which is what makes the skill load. Keep the description short; skill listings cut long ones off.
- No general knowledge and no copies of official docs; link to them instead.
- Delete an entry once it is wrong, fixed upstream, or something the model now gets right without it.
- If this directory is in a git repo you can push to (`git -C "$(readlink -f <this dir>)/.." remote -v`), pull before editing and commit and push after.
