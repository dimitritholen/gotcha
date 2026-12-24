# Adding a gotcha

The gotchas directory is the one that holds `SKILL.md` and `core/`: the user's own copy of the gotcha repo.

- Add one when a pitfall was non-obvious or cost real time, or when the user states a fixed convention. Tell the user what you added and where.
- Where it goes:
  - True for anyone working in the current project (its code, build, deploy, test data): the project's `.claude/skills/project-gotchas/<domain>.md`. If that skill does not exist yet, copy `core/project-skill.md` to `.claude/skills/project-gotchas/SKILL.md` first. Commit it on the current task branch as its own commit, so it reaches the PR with the work; on the default branch, leave it uncommitted and tell the user.
  - Personal or cross-project (this machine, the user's accounts and tools, a library used in many repos): `<domain>.md` in the gotchas directory.
- Format per entry:
  ```
  ## <short title>
  - Symptom: what goes wrong or what the user expects
  - Cause: why
  - Fix: what to do instead
  - Source: where it was verified (version, date, file)
  ```
- New domain: create `<domain>.md`, add a row to the table in `SKILL.md`, and put the domain at the front of its `description`, which is what makes the skill load. Keep the description short; skill listings cut long ones off.
- No general knowledge and no copies of official docs; link to them instead.
- Delete an entry once it is wrong, fixed upstream, or something the model now gets right without it.
- Never edit files under `core/`; they come from the gotcha repo and are replaced on update.
- Check `git -C <gotchas dir> remote get-url --push origin`. If it is the user's own repo, pull before editing, and commit and push after. If it is `dimitritholen/gotcha`, that is the public original: commit, but never push, and tell the user the gotcha is only on this machine.
