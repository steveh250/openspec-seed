# openspec-seed: install and upgrade

A standalone seed that installs the [OpenSpec](https://github.com/Fission-AI/OpenSpec)
methodology into a repository as project-local Claude Code skills, **without the OpenSpec
CLI**, for Claude Code cloud sessions and local Claude Code (Windows, macOS, Linux). The
seed is **self-contained**: nothing in it points back at this repo once copied.

## What's in the seed

```
README.md                      ← seed README (replaced by the project's own at finalize)
HOWTO.md                       ← install + workflow walkthrough (keep in each project)
INSTALL.md                     ← this file (seed tooling; delete from each seeded project)
CLAUDE.snippet.md              ← merge into the project's CLAUDE.md, then delete
LICENSE                        ← MIT (seed + OpenSpec copyright)
.gitattributes                 ← LF line endings (keeps preflight.sh working on Windows)
.claude/
└── skills/openspec*/          ← 13 CLI-free OpenSpec skills (no settings.json, ever)
openspec/
├── config.yaml                ← schema + project context/rules (to fill)
├── specs/                     ← main specs (empty)
└── changes/archive/           ← archived changes (empty)
.openspec-seed/
├── README.md                  ← provenance, deviations from upstream, upgrade guide (keep)
├── USAGE.md                   ← day-to-day guide (keep)
├── config-sample.yaml         ← house principles as OpenSpec context + rules
├── artifacts/*.md             ← how to write each artifact, with its template
├── scripts/preflight.sh       ← read-only status + structural checks (bash)
├── scripts/parse-spec.awk     ← spec parser used by preflight.sh
└── upstream/2.2.0/            ← pristine OpenSpec schema, templates and skills (for upgrades)
```

**Nothing to install.** No CLI, no Node, no hooks, no Claude Code settings: Claude Code and
git are enough. `preflight.sh` needs bash, awk, grep and sed, which Git for Windows
provides (Claude Code on Windows already requires it).

---

## Step 0 (once): make this repo a template

In this repo's **Settings**, tick **Template repository**. That's what makes "Use this
template" below work.

---

## Install into a new project (recommended: "Use this template")

1. On this repo's GitHub page, click **Use this template → Create a new repository**, and
   name your project. GitHub creates an independent copy (not a fork).
2. Open a Claude Code session on it: on the **web**, or **locally** (clone it, then run
   Claude Code in that folder).
3. Paste the finalize prompt from [`README.md`](README.md#initialise-a-new-project-from-this-seed).
4. Claude reports the preflight output and the commit it pushed. Expect `0 error(s)` and
   no warnings once the config context is filled.

### What Claude does during finalize, for reference

1. Merge `CLAUDE.snippet.md`'s two sections (`## Build, test & lint` and
   `## Spec-Driven Development (OpenSpec)`, including its *OpenSpec operations*) into
   `CLAUDE.md`: create or merge, don't duplicate an existing build/test section, fill every
   `<FILL IN>` from the repo's real commands, existing branches and shared documents (with
   a proposed rule each, for your approval), and drop the snippet's leading comment.
2. Fill `openspec/config.yaml`: either your house principles from
   `.openspec-seed/config-sample.yaml` with the `[ALL_CAPS]` tokens resolved, or a short
   context written from the repo. `schema: spec-driven` stays.
3. Replace the seed README with a project README that links to `HOWTO.md` (which stays);
   delete `INSTALL.md` and `CLAUDE.snippet.md`.
4. Run `bash .openspec-seed/scripts/preflight.sh`.
5. Commit and push to the current branch. Cloud sessions only push to the current branch
   and never create or switch branches. Locally, check out the branch you want the install
   on **before** starting the session (for a `development` / `hotfix` / `main` repo,
   normally `development`).

### Local Claude Code on Windows

Prerequisite: **Git for Windows** (Claude Code on Windows uses its Git Bash). Nothing else.

```bash
git clone https://github.com/<you>/<new-project>.git
```

Open Claude Code in that folder and paste the finalize prompt. The `.gitattributes` keeps
`preflight.sh` and the specs in LF line endings even with `core.autocrlf=true`, so bash
runs the script without `$'\r'` errors.

---

## Alternative: let Claude copy the seed in (no template repos, or an existing project)

Open a Claude Code session on the target repo and paste (substitute your seed repo):

> Install the OpenSpec seed into this repository. The seed is the GitHub repo
> **`<owner>/openspec-seed`**, files at the repo root. Add it to the session read-only and
> copy in `.claude/skills/openspec*/`, `.openspec-seed/` and `openspec/` verbatim, and merge
> its `.gitattributes` into this repo's. Do not create or edit any `settings.json`, and
> don't install the `openspec` CLI. If this repo already has an `openspec/` folder, keep
> its `config.yaml`, `specs/` and `changes/`. If it has OpenSpec skills or `/opsx` commands
> from an earlier CLI install (`.claude/skills/openspec*`, `.agents/skills/`,
> `.claude/commands/opsx/`), tell me before replacing them. If it has spec-kit
> (`.specify/`, `speckit-*` skills), stop and ask me: one SDD kit per project. Then merge the
> `CLAUDE.snippet.md` sections into `CLAUDE.md` and fill the placeholders as in the seed's
> finalize prompt, copy `HOWTO.md` in and link it from this repo's README, run
> `bash .openspec-seed/scripts/preflight.sh`, and commit and push to the current branch.
> Do not copy `README.md`, `INSTALL.md`, `CLAUDE.snippet.md` or `LICENSE`.

With a local terminal instead, from the seed checkout:

```bash
TARGET=/path/to/project
mkdir -p "$TARGET/.claude/skills"
cp -R .claude/skills/openspec* "$TARGET/.claude/skills/"   # only the skills; no settings
cp -R .openspec-seed "$TARGET/"
cp -R openspec "$TARGET/"                                  # skip if the project already uses OpenSpec
```

A project that already used the OpenSpec CLI keeps its specs and changes: the file format
is the same. Remove the CLI-installed skills (`.agents/skills/openspec*` and the
`.claude/skills/openspec*` links or copies) before copying the seed's skills in.

---

## Upgrading to a newer OpenSpec release

The skills are adapted, not generated, so an upgrade is a review. Ask Claude in a session
on the seed repo:

> Upgrade this seed to OpenSpec `<X.Y.Z>`. Fetch that release's `schemas/spec-driven/`
> (schema.yaml and templates) and its `skills/` from github.com/Fission-AI/OpenSpec at tag
> `v<X.Y.Z>` into `.openspec-seed/upstream/<X.Y.Z>/`, and diff them against
> `.openspec-seed/upstream/2.2.0/`. Summarise what changed in the methodology (artifact
> instructions, templates, delta format, archive and validation rules, skill behaviour),
> ignoring changes that only concern the CLI. Propose the matching edits to
> `.openspec-seed/artifacts/`, the *OpenSpec operations* in `CLAUDE.snippet.md`, the skills
> and `preflight.sh`, and wait for my approval. Then apply them, remove `upstream/2.2.0/`,
> update the version in the docs and `.openspec-seed/README.md`, run
> `bash .openspec-seed/scripts/preflight.sh`, and commit.

## Upgrading a project that was seeded earlier

Seeded projects are independent copies. Open a session on the project's integration branch
and paste:

> Upgrade this repo's OpenSpec seed from **`<owner>/openspec-seed`** (add it read-only).
> Don't run any OpenSpec workflow in this session; land the upgrade as one commit.
> 1. Replace these seed-owned paths with the seed's copies: `.claude/skills/openspec*/`,
>    `.openspec-seed/` and `HOWTO.md`. Merge (don't overwrite) `.gitattributes`. Don't
>    create or edit any `settings.json`. If any of them has local edits, show me the diff
>    and ask first.
>    Don't touch `openspec/specs/`, `openspec/changes/` or `openspec/config.yaml`.
> 2. Update only the `## Spec-Driven Development (OpenSpec)` section of `CLAUDE.md`
>    (including *OpenSpec operations*) from the seed's `CLAUDE.snippet.md`, keeping this
>    repo's filled-in values.
> 3. Compare `openspec/config.yaml` with the seed's `config-sample.yaml` and tell me about
>    new rules I might want; don't change it without my approval.
> 4. Run `bash .openspec-seed/scripts/preflight.sh`, then commit and push.

Finish or pause in-flight changes at a step boundary first: a session keeps the skill text
it started with, so restart agents after the upgrade lands.
