# gotcha

A skill that lets Claude Code (and Codex and Pi) remember the pitfalls it hits and the conventions you state, and read them back only when a task needs them. It starts empty: you make your own copy of this repo, and your gotchas are stored in it.

## Why

[The new rules of context engineering for Claude 5 generation models](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) (Thariq Shihipar, July 2026) argues that newer models get overconstrained by long system prompts, CLAUDE.md files and skills. Its advice, which this repo follows:

- **Spend context on gotchas, not the obvious.** "Avoid stating 'the obvious' things Claude should know by looking at your file system or your repo." Each entry here is something that cost real time and that the model would not get right unaided.
- **Load the right context at the right time.** Rather than "a central repository for every known practice", use "a tree of files that can be loaded at the right time". Only the skill's description is always loaded; a domain file is read when a task touches that domain.
- **Skills are lightweight guides.** They hold knowledge "particular to you, your team, or product", and long ones are split into many files.
- **Codebase gotchas live in the codebase.** A pitfall that would catch anyone working in a repo belongs in that repo. So there are two levels: a global skill for what is personal (your machine, accounts and tools) or spans projects, and a `project-gotchas` skill inside each project, committed with its code so the whole team's agents get it.
- **Not auto-memory, on purpose.** The article moves notes into Claude's auto-memory. Gotchas are plain files in your own git repo instead, so they sync across machines, can be reviewed, and work in Codex and Pi too.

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

**1. Make your own copy.** Click **Use this template** on GitHub and make it private, because gotchas describe your machines, accounts and projects. (A fork of a public repo is always public, so don't fork.) Then clone it wherever you want to keep it:

```sh
git clone https://github.com/<you>/gotchas.git ~/gotchas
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
powershell -ExecutionPolicy Bypass -File $HOME\gotchas\install.ps1
```

**3. Start a new agent session.**

The installer is safe to rerun; do so if you move your copy. It:

- links your copy as `~/.agents/skills/gotchas` (read by Codex and Pi) and, for Claude, `~/.claude/skills/gotchas`, so the gotchas the agent adds land in your copy (symlinks, or junctions on Windows);
- adds or refreshes a short `<!-- gotchas:start -->` … `<!-- gotchas:end -->` block in `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.pi/agent/AGENTS.md` that tells the agent to record pitfalls.

If those files are generated (e.g. by chezmoi), put the same block in their source with exactly the installer's text, or the next apply removes it.

**More machines:** clone your copy and run the installer on each. The agent pulls before and pushes after each global gotcha it adds.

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
- **Prune:** now and then, read a domain file and delete what is stale or obvious. `/doctor` in Claude Code helps size skills.

Project gotchas load by themselves only in Claude Code, which reads a project's `.claude/skills/`. Codex and Pi read `.agents/skills/` instead; the global skill tells them to read the project's table, so the knowledge still reaches them once the global skill is loaded.

## License

MIT
