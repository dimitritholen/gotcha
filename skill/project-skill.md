---
name: project-gotchas
description: Known pitfalls and fixed conventions of this project, per domain. Domains - none yet. Read the matching domain file before working in that domain.
---

# Project gotchas

Pitfalls that catch anyone working in this project. Read only the file for the domain you are working in.

| Domain | File |
|---|---|

## Adding a gotcha

- Add one when a pitfall of this project was non-obvious or cost real time, or when someone states a fixed convention for it. Say what you added; leave the change for the user to commit.
- Format per entry:
  ```
  ## <short title>
  - Symptom: what goes wrong or what the user expects
  - Cause: why
  - Fix: what to do instead
  - Source: where it was verified (version, date, file)
  ```
- New domain: create `<domain>.md`, add a row to the table, and add the domain to the `description`, which is what makes the skill load.
- No general knowledge; delete entries that are wrong or no longer needed.
