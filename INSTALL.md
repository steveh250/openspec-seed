# openspec-seed: install and upgrade

A standalone seed that installs [OpenSpec](https://github.com/Fission-AI/OpenSpec) into a
repository as project-local Claude Code skills, for Claude Code cloud sessions and local
Claude Code (Windows, macOS, Linux). The seed is **self-contained**: nothing in it points
back at this repo once copied.

## What's in the seed

```
README.md                      ← seed README (replaced by the project's own at finalize)
INSTALL.md                     ← this file (seed tooling; delete from each seeded project)
CLAUDE.snippet.md              ← merge into the project's CLAUDE.md, then delete
LICENSE                        ← MIT (seed + OpenSpec copyright)
.gitattributes                 ← LF line endings everywhere (CRLF only for .bat/.cmd)
.claude/
└── skills/openspec*/          ← 13 OpenSpec skills (plain files) — what Claude Code loads
                                 (no settings.json: the seed never adds or edits one)
.agents/skills/                ← OpenSpec's own copy of the same skills + .openspec-target
openspec/
├── config.yaml                ← schema, skillsScope: project, project context (to fill)
├── specs/                     ← main specs (empty)
└── changes/archive/           ← archived changes (empty)
.openspec-seed/
├── README.md                  ← provenance, pin, deviations, upgrade guide (keep)
├── USAGE.md                   ← day-to-day guide (keep)
├── seed.json                  ← pinned OpenSpec version, Node minimum, workflow list
├── config-sample.yaml         ← house principles as OpenSpec context + rules
└── scripts/
    ├── ensure-cli.mjs         ← installs the pinned openspec CLI when missing
    ├── doctor.mjs             ← read-only health and state check
    ├── refresh-skills.mjs     ← regenerate skills from the pinned release
    └── lib.mjs                ← shared helpers
```

Everything runs on Node (which OpenSpec needs anyway), so the same scripts work in a cloud
container, in Git Bash, in PowerShell and in cmd.

**No Claude Code settings are touched.** The seed ships no `.claude/settings.json` and
never edits one, project or user: no hooks, env or permission rules. Your existing hooks
(usage monitoring, for example) are left exactly as they are, and nothing OpenSpec-related
can reach projects that use spec-kit or anything else. Instead of a hook, the project's
`CLAUDE.md` tells Claude to run `ensure-cli.mjs` before OpenSpec work.

---

## Step 0 (once): make this repo a template

In this repo's **Settings**, tick **Template repository**. That's what makes "Use this
template" below work.

---

## Install into a new project (recommended: "Use this template")

1. On this repo's GitHub page, click **Use this template → Create a new repository**, and
   name your project. GitHub creates an independent copy (not a fork).
2. Open a Claude Code session on it: **web**, or **locally** (next section).
3. Paste the finalize prompt from [`README.md`](README.md#initialise-a-new-project-from-this-seed).
4. Claude reports the doctor output and the commit it pushed. Expect
   `OpenSpec is usable here` with no warnings once the config context is filled.

### What Claude does during finalize, for reference

1. Merge `CLAUDE.snippet.md`'s two sections (`## Build, test & lint` and
   `## Spec-Driven Development (OpenSpec)`) into `CLAUDE.md`: create or merge, don't
   duplicate an existing build/test section, fill every `<FILL IN>` from the repo's real
   commands, existing branches and shared documents (with a proposed rule each, for your
   approval), and drop the snippet's leading comment.
2. Fill `openspec/config.yaml`: either your house principles from
   `.openspec-seed/config-sample.yaml` with the `[ALL_CAPS]` tokens resolved, or a short
   context written from the repo. `schema: spec-driven` and `skillsScope: project` stay.
3. Replace the seed README with a project README; delete `INSTALL.md` and
   `CLAUDE.snippet.md`.
4. Run `node .openspec-seed/scripts/ensure-cli.mjs`, then
   `node .openspec-seed/scripts/doctor.mjs`. No `settings.json` is created or edited.
5. Commit and push to the current branch. Cloud sessions only push to the current branch and
   never create or switch branches. Locally, check out the branch you want the install on
   **before** starting the session (for a `development` / `hotfix` / `main` repo, normally
   `development`).

---

## Local Claude Code on Windows

One-time machine prerequisites:

1. **Git for Windows** (Claude Code on Windows uses its Git Bash to run commands).
2. **Node.js 22.20 or newer** (`node --version`). OpenSpec 2.2.0 requires it.
3. Nothing else. You do **not** need `core.symlinks` or Developer Mode: the seed stores the
   skills as plain files.

Per project:

1. Create the repo from the template on GitHub, then clone it:

   ```bash
   git clone https://github.com/<you>/<new-project>.git
   ```

2. Open Claude Code in that folder and paste the finalize prompt. Claude runs
   `node .openspec-seed/scripts/ensure-cli.mjs`, which prints one of:
   - `OpenSpec CLI 2.2.0 ready.`: already installed.
   - `Installed OpenSpec CLI 2.2.0.`: it ran `npm install -g @fission-ai/openspec@2.2.0`
     (Claude asks you to approve running the script).
   - `OpenSpec CLI 2.x is on PATH, older/newer than 2.2.0 …`: you already have another
     version. It is left alone because other projects may use it; run the `npm install -g`
     it suggests if you want them to match.

To check without installing, run `node .openspec-seed/scripts/ensure-cli.mjs --check`.
The global `openspec` CLI does nothing outside a folder that has `openspec/`, so it doesn't
affect spec-kit projects.

---

## Claude Code on the web (cloud sessions)

Nothing to set up. A fresh container has no `openspec`, so at the start of OpenSpec work
in each new session Claude runs `ensure-cli.mjs`, which installs the pinned CLI (about 3
seconds) and turns OpenSpec's telemetry off inside that throwaway container. It needs the
npm registry, which the default cloud network policy allows. If your environment blocks
package registries, allow `registry.npmjs.org` in the environment's network settings.

Optional speed-up: add `npm install -g @fission-ai/openspec@2.2.0` to the cloud
environment's setup script. That installs the CLI into the environment, not into any
settings file, and has no effect on spec-kit projects that share the environment.

---

## Alternative: let Claude copy the seed in (no template repos, or an existing project)

Open a Claude Code session on the target repo and paste (substitute your seed repo):

> Install the OpenSpec seed into this repository. The seed is the GitHub repo
> **`<owner>/openspec-seed`**, files at the repo root. Add it to the session read-only and
> copy in `.claude/skills/openspec*/`, `.agents/skills/`, `.openspec-seed/` and `openspec/`
> verbatim, and merge its `.gitattributes` into this repo's. Do not create or edit any
> `settings.json`. If this
> repo already has an `openspec/` folder, keep its `config.yaml`, `specs/` and `changes/`
> and only add `skillsScope: project` to the config. If it has OpenSpec skills or
> `/opsx` commands from an earlier install, tell me before replacing them. If it has
> spec-kit (`.specify/`, `speckit-*` skills), stop and ask me: one SDD kit per project. Then
> merge the `CLAUDE.snippet.md` sections into `CLAUDE.md` and fill the placeholders as in the
> seed's finalize prompt, run `node .openspec-seed/scripts/ensure-cli.mjs` and
> `node .openspec-seed/scripts/doctor.mjs`, and commit and push
> to the current branch. Do not copy `README.md`, `INSTALL.md`, `CLAUDE.snippet.md` or
> `LICENSE`.

With a local terminal instead, from the seed checkout:

```bash
TARGET=/path/to/project
mkdir -p "$TARGET/.claude/skills"
cp -R .claude/skills/openspec* "$TARGET/.claude/skills/"   # only the skills; no settings
cp -R .agents .openspec-seed "$TARGET/"
cp -R openspec "$TARGET/"                          # skip if the project already uses OpenSpec
```

---

## Upgrading OpenSpec in the seed

Ask Claude in a session on the seed repo (no terminal needed):

> Upgrade this seed to OpenSpec `<X.Y.Z>`. Read the OpenSpec CHANGELOG entries between
> the current pin in `.openspec-seed/seed.json` and `<X.Y.Z>` and summarise anything that
> affects project-scoped skills, the CLI's Node requirement, `openspec/config.yaml` or
> Windows. Then run `node .openspec-seed/scripts/refresh-skills.mjs --version <X.Y.Z>`,
> run `node .openspec-seed/scripts/doctor.mjs`, update the version in `README.md`,
> `INSTALL.md` and `.openspec-seed/README.md` (and `nodeMinimum` in `seed.json` if it
> changed), and commit and push.

`refresh-skills.mjs` runs the new release's own `openspec init --scope project` in a
throwaway folder under a throwaway HOME and copies the skills in as plain files, so the
skills always match what that release generates and your machine's OpenSpec state is never
touched. Pick a release that is at least a week or two old.

## Upgrading a project that was seeded earlier

Seeded projects are independent copies. Open a session on the project's integration branch
and paste:

> Upgrade this repo's OpenSpec seed from **`<owner>/openspec-seed`** (add it read-only).
> Don't run any OpenSpec workflow in this session; land the upgrade as one commit.
> 1. Replace these seed-owned paths with the seed's copies: `.openspec-seed/scripts/`,
>    `.openspec-seed/README.md`, `.openspec-seed/USAGE.md`, `.openspec-seed/config-sample.yaml`,
>    `.openspec-seed/seed.json`, `.claude/skills/openspec*/` and `.agents/skills/`. Merge
>    (don't overwrite) `.gitattributes`. Don't create or edit any `settings.json`. If any of
>    them has local edits, show me the diff and ask first. Don't touch `openspec/specs/`, `openspec/changes/` or
>    `openspec/config.yaml`.
> 2. Update only the `## Spec-Driven Development (OpenSpec)` section of `CLAUDE.md` from the
>    seed's `CLAUDE.snippet.md`, keeping this repo's filled-in values.
> 3. Compare `openspec/config.yaml` with the seed's `config-sample.yaml` and tell me about
>    new rules I might want; don't change it without my approval.
> 4. Run `node .openspec-seed/scripts/ensure-cli.mjs` and
>    `node .openspec-seed/scripts/doctor.mjs`, then commit and push.

Finish or pause in-flight changes at a step boundary first: a session keeps the skill text
it started with, so restart agents after the upgrade lands.
