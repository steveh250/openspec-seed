# openspec-seed

A standalone, reusable seed that installs [OpenSpec](https://github.com/Fission-AI/OpenSpec)
spec-driven development (SDD) into a fresh repository as **project-local** Claude Code
skills. It works in **Claude Code on the web (cloud sessions)** and in **local Claude Code
on Windows** (and macOS/Linux). Start every OpenSpec project from this seed to get the same
setup each time.

It is the OpenSpec sibling of [spec-kit-seed](https://github.com/steveh250/spec-kit-seed).
Both keep their SDD kit inside the project, so **one Claude Code install can run spec-kit in
one project and OpenSpec in another** without either leaking into the other.

## What you get

- **13 OpenSpec skills** in `.claude/skills/openspec*/`: the `openspec` router plus all 12
  workflows (explore, propose, new, continue, ff, update, apply, verify, sync, archive,
  bulk-archive, onboard). They are OpenSpec 2.2.0's own skills, unmodified, stored as plain
  files (no symlinks, so Windows checkouts work).
- **`ensure-cli.mjs`**, which makes sure the pinned `openspec` CLI is on PATH. The skills
  drive that CLI, so they can't work without it. `CLAUDE.md` tells Claude to run it before
  OpenSpec work in a session. In the cloud it installs the CLI in each new container (about
  3 seconds); locally it installs it once, only if you have none.
- **No Claude Code settings.** The seed ships no `.claude/settings.json` and never edits
  yours (project or user): no hooks, env or permissions, so your own hooks stay as they are
  and nothing OpenSpec-related reaches your spec-kit projects.
- **`openspec/`**: an empty OpenSpec project (`config.yaml` with `skillsScope: project`,
  `specs/`, `changes/archive/`).
- **`.openspec-seed/`**: the pin (`seed.json`), `ensure-cli.mjs`, a `doctor.mjs` health check, a
  `refresh-skills.mjs` upgrade script, `config-sample.yaml` (your house principles in
  OpenSpec's terms), the usage guide and the provenance notes.
- **`CLAUDE.snippet.md`**: the SDD routing section to merge into a project's `CLAUDE.md`.
- **`INSTALL.md`**: full install, Windows-local install, existing-project and upgrade steps.

## Initialise a new project from this seed

**One time, turn this into a template repo:** in this repo's **Settings**, tick **Template
repository**.

**Each new project:**

1. Click **Use this template → Create a new repository** on this repo's GitHub page, and name
   your new project.
2. Open it in Claude Code: a web session on the new repo, **or** clone it on Windows and run
   Claude Code in that folder (see [`INSTALL.md`](INSTALL.md#local-claude-code-on-windows)
   for the one-time Windows prerequisites).
3. **Paste this one prompt** to Claude:

   > This repo was created from the openspec-seed template. Finalize the install: merge the
   > two sections of `CLAUDE.snippet.md` into `CLAUDE.md` (create `CLAUDE.md` if absent) and
   > fill every `<FILL IN>` placeholder: build/test/lint/run commands from this repo's real
   > tooling, the branch model from its existing branches (say so if there are no feature
   > branches), and the *Shared artifacts* table from the documents in this repo that more
   > than one change will touch (propose a rule for each and ask me). Then set up
   > `openspec/config.yaml`'s project context: ask me whether to adopt the house principles
   > in `.openspec-seed/config-sample.yaml` (and fill its `[ALL_CAPS]` tokens with me) or to
   > write a short context from this repo instead; keep `skillsScope: project`. Replace
   > `README.md` with a short README for this project if it is still the seed's README. Then
   > delete `INSTALL.md` and `CLAUDE.snippet.md` (seed tooling, not project files). Don't
   > create or edit any `settings.json`. Run `node .openspec-seed/scripts/ensure-cli.mjs`,
   > then `node .openspec-seed/scripts/doctor.mjs` to verify, then commit and push to the
   > current branch.

## Then: run the OpenSpec workflow

Ask for a skill by name (or just `/openspec` and describe what you want):

`/openspec-explore` (optional) → `/openspec-propose` → *review* → `/openspec-apply-change` →
`/openspec-verify-change` → `/openspec-archive-change`

Step-by-step walkthrough with example prompts: [`.openspec-seed/USAGE.md`](.openspec-seed/USAGE.md).

## One Claude Code, several SDD kits

| | spec-kit project | OpenSpec project |
|---|---|---|
| Seed | `spec-kit-seed` | `openspec-seed` |
| Skills (in the repo) | `.claude/skills/speckit-*` | `.claude/skills/openspec*` |
| Kit files | `.specify/`, `specs/features/` | `openspec/`, `.openspec-seed/` |
| Routing | project `CLAUDE.md` | project `CLAUDE.md` |
| Needs a CLI | no (bash scripts) | yes (`openspec`, installed by `ensure-cli.mjs`) |
| Claude Code settings | none | none |

Claude Code loads skills from `~/.claude/skills/` in **every** project, and from
`<project>/.claude/skills/` only in that project. Keep SDD kits out of the first. The
seed does its part: skills live in the repo, `skillsScope: project` in
`openspec/config.yaml` stops OpenSpec from moving them machine-wide, nothing goes in any
`settings.json`, and `doctor.mjs` warns if OpenSpec or spec-kit skills are installed for
the whole machine or OpenSpec shows up in any Claude Code settings file.
Details: ["One Claude Code, several SDD kits"](.openspec-seed/USAGE.md#one-claude-code-several-sdd-kits).

## More detail

- **Day-to-day workflow:** [`.openspec-seed/USAGE.md`](.openspec-seed/USAGE.md)
- **Install, Windows, existing projects, upgrades:** [`INSTALL.md`](INSTALL.md)
- **Provenance, pin and how the seed differs from a plain `openspec init`:** [`.openspec-seed/README.md`](.openspec-seed/README.md)

## License & credits

Licensed under the [MIT License](LICENSE). Built on
[Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec) (MIT, © FISSION AI INC),
pinned to release **2.2.0**. The OpenSpec skills are included unmodified; the upstream
copyright is preserved in [`LICENSE`](LICENSE).
