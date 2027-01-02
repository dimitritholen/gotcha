# gotcha

**Stop teaching your coding agent the same lesson twice.**

Gotcha is a skill for Claude Code, Codex and Pi that records hard-won fixes and your conventions, then reads them back when a task needs them. Not another growing wall of instructions: just the knowledge relevant to the work at hand.

Your notes are plain Markdown in your own Git repo: reviewable, portable across agents, and syncable across machines. The template starts empty and learns from your work.

https://github.com/user-attachments/assets/36791c7b-de8c-4e11-ab87-550262511b2d

[Install](#install) · [Use](#use)

## Why

A workaround you found yesterday should not cost another debugging session tomorrow. But putting every lesson in `CLAUDE.md` makes every task carry instructions it does not need.

Anthropic's [context engineering guidance](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) recommends lightweight instructions, non-obvious gotchas, and loading details only when needed. Gotcha applies that approach:

- **Remember the exceptions, not the manual.** Short entries capture the symptom, cause, fix and where it was verified. No copies of general documentation.
- **Load by domain.** The skill description advertises the topics; the agent reads the relevant file when a task touches one.
- **Keep shared lessons with the code.** Project-specific gotchas go into the project's own skill; personal and cross-project lessons go into your private copy.

**Why not just auto-memory?** Claude's auto-memory is useful, and Anthropic recommends it. Gotcha is a deliberate alternative for notes you want to review in Git, sync yourself, and use across Claude Code, Codex and Pi. It is an independent project, not an Anthropic product.

## Example

An entry in `css.md`:

```markdown
## `max-width: 100%` does nothing in a grid that only sets `place-items: center`
- Symptom: a dialog with `width: 1000px; max-width: 100%` inside a centred grid runs off the right edge of a smaller window.
- Cause: the grid has an implicit `auto` column, which grows to the item's 1000 px; 100% is then 1000 px too.
- Fix: `grid-template-columns: minmax(0, 1fr)` on the grid.
- Source: Edge 159, 1000 px without and 900 px with the fix in a 900 px grid, 2026-12-24.
```

The table in `SKILL.md` points to it, and the skill's `description` only names the domain (`CSS`).

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/how-it-works-dark.svg">
  <img alt="Flow: a new task checks the always-loaded skill description; if it touches a listed domain the agent reads that domain file, then works. On a pitfall or stated convention it checks whether it only concerns this project: if so it adds it to the project skill, otherwise to the global skill, which other machines get with git pull." src="docs/how-it-works-light.svg">
</picture>

| What | Where |
|---|---|
| Global gotchas | your copy of this repo: `SKILL.md` (the list of domains) and one `<domain>.md` per domain, linked as the `gotchas` skill |
| Project gotchas | `<project>/.claude/skills/project-gotchas/<domain>.md`, committed on the task branch, so they arrive with the PR |
| Rules and project template | `core/` in your copy; the only part, with the installers, that an update replaces |

Global gotchas are about your machine, accounts and tools, or libraries and services you use across projects. Project gotchas are pitfalls of that codebase, its build, deploy and test data. Each entry is short: symptom, cause, fix, and where it was verified. Entries that turn out wrong, get fixed upstream, or stop being needed are deleted.

## Install

You need Git and at least one of Claude Code, Codex or Pi already installed.

**1. Make your own copy.** Click [**Use this template**](https://github.com/new?template_name=gotcha&template_owner=dimitritholen) on GitHub, name the new repo `gotcha`, and choose **Private**. Gotchas can describe your machines, accounts and projects; do not store passwords or tokens, even in a private repo. (A fork of a public repo is always public, so don't fork.) Replace `<you>` with your GitHub username and clone your copy:

```sh
git clone https://github.com/<you>/gotcha.git ~/gotchas
```

Only one machine and no need to sync? Clone this repo directly instead: `git clone https://github.com/dimitritholen/gotcha.git ~/gotchas`. Your gotchas then stay local.

**2. Run the installer** from your copy.

Linux, macOS, WSL and Git Bash:

```sh
~/gotchas/install.sh           # claude, codex and pi
~/gotchas/install.sh claude    # or a subset
```

Windows PowerShell (5.1 or 7, no admin rights needed):

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\gotchas\install.ps1"
```

**3. Start a new agent session.**

The installer is safe to rerun; do so if you move your copy. It:

- links your copy as `~/.agents/skills/gotchas` (read by Codex and Pi) and, for Claude, `~/.claude/skills/gotchas`, so the gotchas the agent adds land in your copy (symlinks, or junctions on Windows);
- adds or refreshes a short `<!-- gotchas:start -->` … `<!-- gotchas:end -->` block in `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.pi/agent/AGENTS.md` that tells the agent to check the gotchas before working with a tool or library, and to record new pitfalls.

If those files are generated (e.g. by chezmoi), put the same block in their source with exactly the installer's text, or the next apply removes it.

**More machines:** clone your copy and run the installer on each. The skill instructs the agent to pull before editing global gotchas, then commit and push afterward, so Git must have working credentials for your private repo. These notes are pushed automatically; keep secrets out.

**Coming from the version that used `~/.gotchas`:** copy your `SKILL.md` and domain files from there into your copy, without `core`, then run the installer.

## Use

- **Day to day:** just work. The agent reads a domain file when the task calls for it, and adds a gotcha, telling you where, when it hits one.
- **Add one yourself:** say "add a gotcha: …" or state a convention ("from now on, …").
- **Project gotchas:** the first one in a project creates `.claude/skills/project-gotchas/` from `core/project-skill.md`. It is committed on the task branch as its own commit, so you review it in the PR; teammates using Claude Code get it with the code, without installing anything.
- **Update:** get the latest rules and installers in your copy; your gotchas are not touched:
  ```sh
  cd ~/gotchas
  git fetch https://github.com/dimitritholen/gotcha.git main
  git checkout FETCH_HEAD -- core install.sh install.ps1
  git commit -m "Update gotcha"
  ```
  Then rerun the installer, which refreshes the block in your agents' instruction files. If the `description` in your `SKILL.md` is over 1000 characters, shorten it to domain names.
- **Prune:** now and then, read a domain file and delete what is stale or obvious. `/doctor` in Claude Code helps size skills.

Project gotchas load by themselves only in Claude Code, which reads a project's `.claude/skills/`. Codex and Pi read `.agents/skills/` instead; the global skill tells them to read the project's table, and if the project has an `AGENTS.md`, the agent adds a line there that points to it when it next records a project gotcha, so teammates without Gotcha get the knowledge too.

## References

The ideas behind Gotcha, from Anthropic:

- [The new rules of context engineering for Claude 5 generation models](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) — Thariq Shihipar on keeping instructions lightweight, focusing on gotchas, and using auto-memory. Gotcha follows the context advice, but chooses Git-backed skills for portability.
- [Lessons from building Claude Code: How we use skills](https://claude.dev/blog/lessons-from-building-claude-code-how-we-use-skills/) — practical guidance on gotchas and splitting skills into files loaded on demand.
- [Effective context engineering for AI agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) — why context is a limited resource and why agents should retrieve information when they need it.

## License

MIT
