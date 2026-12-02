# openspec-seed

A standalone, reusable seed that installs [OpenSpec](https://github.com/Fission-AI/OpenSpec)
spec-driven development (SDD) into a fresh repository as **project-local Claude Code
skills, with no OpenSpec CLI**. It works the same in **Claude Code on the web (cloud
sessions)** and in **local Claude Code on Windows** (and macOS/Linux). Start every OpenSpec
project from this seed to get the same setup each time.

**New here? Read [`HOWTO.md`](HOWTO.md)**: install it into a project, then explore →
propose → apply → verify → archive, step by step.

It is the OpenSpec sibling of [spec-kit-seed](https://github.com/steveh250/spec-kit-seed)
and follows the same approach: the methodology is adapted into skills, routed from the
project's `CLAUDE.md`, and nothing is installed outside the project. **One Claude Code
install can run spec-kit in one project and OpenSpec in another** without either leaking
into the other.

## What you get

- **13 skills** in `.claude/skills/openspec*/`: the `openspec` router plus explore,
  propose, new-change, continue-change, ff-change, update-change, apply-change,
  verify-change, sync-specs, archive-change, bulk-archive-change and onboard. Same names
  and behaviour as OpenSpec 2.2.0's skills, rewritten so they never call the CLI.
- **OpenSpec operations in `CLAUDE.md`** (from `CLAUDE.snippet.md`): LIST, STATUS, NEW,
  INSTRUCTIONS, VALIDATE, MERGE and ARCHIVE, the jobs the CLI used to do, written out
  as steps Claude follows. The skills call them by name.
- **`.openspec-seed/artifacts/`**: how to write each artifact (proposal, delta specs,
  design, tasks, apply) with its template, adapted from OpenSpec's `spec-driven` schema.
- **`.openspec-seed/scripts/preflight.sh`**: a read-only bash check, like spec-kit-seed's:
  where every change stands, the structural part of VALIDATE, and cross-project
  separation checks. Runs in Git Bash on Windows; no Node needed.
- **`openspec/`**: an empty OpenSpec project in OpenSpec's own file format, so the real
  CLI could still read it if you ever want it.
- **`.openspec-seed/config-sample.yaml`**: your house principles as OpenSpec project
  context and rules.
- **`.openspec-seed/upstream/2.2.0/`**: the pristine upstream schema, templates and skills
  this was adapted from, for diffing when OpenSpec moves on.
- **No Claude Code settings.** No `settings.json`, hooks, env or permissions, project or
  user. Your own hooks stay as they are.

## Initialise a new project from this seed

**One time, turn this into a template repo:** in this repo's **Settings**, tick **Template
repository**.

**Each new project:**

1. Click **Use this template → Create a new repository** on this repo's GitHub page, and name
   your new project.
2. Open it in Claude Code: a web session on the new repo, **or** clone it on Windows and run
   Claude Code in that folder.
3. **Paste this one prompt** to Claude:

   > This repo was created from the openspec-seed template. Finalize the install: merge the
   > two sections of `CLAUDE.snippet.md` into `CLAUDE.md` (create `CLAUDE.md` if absent),
   > keeping its *OpenSpec operations* subsection whole, and fill every `<FILL IN>`
   > placeholder: build/test/lint/run commands from this repo's real tooling, the branch
   > model from its existing branches (say so if there are no feature branches), and the
   > *Shared artifacts* table from the documents in this repo that more than one change will
   > touch (propose a rule for each and ask me). Then set up `openspec/config.yaml`'s project
   > context: ask me whether to adopt the house principles in
   > `.openspec-seed/config-sample.yaml` (and fill its `[ALL_CAPS]` tokens with me) or to
   > write a short context from this repo instead. Replace `README.md` with a short README
   > for this project if it is still the seed's README, linking to `HOWTO.md` (keep that
   > file) for the OpenSpec workflow. Then delete `INSTALL.md` and
   > `CLAUDE.snippet.md` (seed tooling, not project files). Don't create or edit any
   > `settings.json`, and don't install the `openspec` CLI. Run
   > `bash .openspec-seed/scripts/preflight.sh` to verify, then commit and push to the
   > current branch.

## Then: run the OpenSpec workflow

Ask for a skill by name (or just `/openspec` and describe what you want):

`/openspec-explore` (optional) → `/openspec-propose` → *review* → `/openspec-apply-change` →
`/openspec-verify-change` → `/openspec-archive-change`

Step-by-step walkthrough with example prompts: [`HOWTO.md`](HOWTO.md). Fuller reference
(parallel work, branch models, troubleshooting): [`.openspec-seed/USAGE.md`](.openspec-seed/USAGE.md).

## One Claude Code, several SDD kits

| | spec-kit project | OpenSpec project |
|---|---|---|
| Seed | `spec-kit-seed` | `openspec-seed` |
| Skills (in the repo) | `.claude/skills/speckit-*` | `.claude/skills/openspec*` |
| Kit files | `.specify/`, `specs/features/` | `openspec/`, `.openspec-seed/` |
| Routing and rules | project `CLAUDE.md` | project `CLAUDE.md` |
| Helper script | `.specify/scripts/bash/preflight.sh` | `.openspec-seed/scripts/preflight.sh` |
| CLI needed | no | no |
| Claude Code settings | none | none |

Claude Code loads skills from `~/.claude/skills/` in **every** project, and from
`<project>/.claude/skills/` only in that project. Both seeds keep their kit in the second.
`preflight.sh` warns if OpenSpec or spec-kit skills are installed machine-wide, or if
OpenSpec shows up in a Claude Code settings file. Details:
["One Claude Code, several SDD kits"](.openspec-seed/USAGE.md#one-claude-code-several-sdd-kits).

## More detail

- **How to install and use it, step by step:** [`HOWTO.md`](HOWTO.md)
- **Full workflow reference:** [`.openspec-seed/USAGE.md`](.openspec-seed/USAGE.md)
- **Install, Windows, existing projects, upgrades:** [`INSTALL.md`](INSTALL.md)
- **Provenance, and how the seed differs from upstream OpenSpec:** [`.openspec-seed/README.md`](.openspec-seed/README.md)

## License & credits

Licensed under the [MIT License](LICENSE). Built on
[Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec) (MIT, © FISSION AI INC),
adapted from release **2.2.0**. The upstream copyright is preserved in [`LICENSE`](LICENSE);
what was adapted, and why, is documented in [`.openspec-seed/README.md`](.openspec-seed/README.md).
