# gotcha

A skill that lets Claude Code (and Codex and Pi) remember the pitfalls it hits and the conventions you state, and read them back only when a task needs them. It starts empty, and your gotchas stay out of this repo, so you can update the tool with `git pull`.

## Why

[The new rules of context engineering for Claude 5 generation models](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) (Thariq Shihipar, July 2026) argues that newer models get overconstrained by long system prompts, CLAUDE.md files and skills. Its advice, which this repo follows:

- **Spend context on gotchas, not the obvious.** "Avoid stating 'the obvious' things Claude should know by looking at your file system or your repo." Each entry here is something that cost real time and that the model would not get right unaided.
- **Load the right context at the right time.** Rather than "a central repository for every known practice", use "a tree of files that can be loaded at the right time". Only the skill's description is always loaded; a domain file is read when a task touches that domain.
- **Skills are lightweight guides.** They hold knowledge "particular to you, your team, or product", and long ones are split into many files.
- **Codebase gotchas live in the codebase.** A pitfall that would catch anyone working in a repo belongs in that repo. So there are two levels: a global skill for what is personal (your machine, accounts and tools) or spans projects, and a `project-gotchas` skill inside each project, committed with its code so the whole team's agents get it.
- **Not auto-memory, on purpose.** The article moves notes into Claude's auto-memory. Gotchas are plain files instead, so they can live in git, sync across machines, be reviewed, and work in Codex and Pi too.

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/how-it-works-dark.svg">
  <img alt="Flow: a new task checks the always-loaded skill description; if it touches a listed domain the agent reads that domain file, then works. On a pitfall or stated convention it checks whether it only concerns this project: if so it adds it to the project skill, otherwise to the global skill, which other machines get with git pull." src="docs/how-it-works-light.svg">
</picture>

Three places, each with one owner:

| What | Where | Owner |
|---|---|---|
| The tool: rules, templates, installer | this repo, cloned anywhere (e.g. `~/.local/share/gotcha`) | this repo; update with `git pull` |
| Your global gotchas | `~/.gotchas/` (`SKILL.md` + `<domain>.md`), linked as the `gotchas` skill; `core/` inside it links back to the tool | you; optionally its own private git repo, to sync machines |
| Project gotchas | `<project>/.claude/skills/project-gotchas/<domain>.md` | the project; committed on the task branch, so they arrive with the PR |

Global gotchas are about your machine, accounts and tools, or libraries and services you use across projects. Project gotchas are pitfalls of that codebase, its build, deploy and test data. Each entry is short: symptom, cause, fix, and where it was verified. Entries that turn out wrong, get fixed upstream, or stop being needed are deleted.

## Install

```sh
git clone https://github.com/dimitritholen/gotcha.git ~/.local/share/gotcha
~/.local/share/gotcha/install.sh                  # claude, codex and pi, gotchas in ~/.gotchas
~/.local/share/gotcha/install.sh claude           # or a subset
~/.local/share/gotcha/install.sh -d ~/my-gotchas  # or another gotchas directory
```

On Windows (PowerShell 5.1 or 7, no admin rights needed):

```powershell
git clone https://github.com/dimitritholen/gotcha.git $HOME\.local\share\gotcha
powershell -ExecutionPolicy Bypass -File $HOME\.local\share\gotcha\install.ps1            # gotchas in ~\.gotchas
powershell -ExecutionPolicy Bypass -File $HOME\.local\share\gotcha\install.ps1 -Dir D:\my-gotchas claude
```

Then start a new agent session.

`install.sh` (Linux, macOS, WSL) and `install.ps1` (Windows, with junctions) do the same and are safe to rerun:

- creates the gotchas directory with a starter `SKILL.md` if it has none, links `core/` in it to this repo's `core/`, and adds `core` to its `.gitignore`;
- links the gotchas directory as `~/.agents/skills/gotchas` (read by Codex and Pi) and, for Claude, `~/.claude/skills/gotchas`;
- adds or refreshes a one-line `<!-- gotchas:start -->` … `<!-- gotchas:end -->` block in `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.pi/agent/AGENTS.md` that tells the agent to record pitfalls.

If those files are generated (e.g. by chezmoi), put the same block in their source with exactly the installer's text, or the next apply removes it.

**Sync across machines (optional):** make the gotchas directory a git repo with a private remote (`git -C ~/.gotchas init`, add a remote, push). The agent then pulls before and pushes after each change. On another machine, clone that repo and pass it with `-d`.

## Use

- **Day to day:** just work. The agent reads a domain file when the task calls for it, and adds a gotcha, telling you where, when it hits one.
- **Add one yourself:** say "add a gotcha: …" or state a convention ("from now on, …").
- **Project gotchas:** the first one in a project creates `.claude/skills/project-gotchas/` from `core/project-skill.md`. It is committed on the task branch as its own commit, so you review it in the PR; teammates using Claude Code get it with the code, without installing anything.
- **Update the tool:** `git -C ~/.local/share/gotcha pull`. The rules change at once through the `core/` link; your gotchas are untouched.
- **Prune:** now and then, read a domain file and delete what is stale or obvious. `/doctor` in Claude Code helps size skills.

Project gotchas load by themselves only in Claude Code, which reads a project's `.claude/skills/`. Codex and Pi read `.agents/skills/` instead; the global skill tells them to read the project's table, so the knowledge still reaches them once the global skill is loaded.

## License

MIT
