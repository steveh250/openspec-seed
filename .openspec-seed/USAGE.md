# Using OpenSpec: from first idea to an archived change

The full reference for driving OpenSpec once the seed is installed in a project. For a
shorter step-by-step walkthrough (install, then explore → propose → apply → verify →
archive), start with `HOWTO.md` at the repo root.

Everything here is done by **talking to Claude Code**, on the web or locally. You ask for a
skill by name (`/openspec-propose …`) or describe what you want to `/openspec` and it picks
the skill. Claude follows the skill and the *OpenSpec operations* in `CLAUDE.md`, writes
the artifacts and commits. There is no OpenSpec CLI to install.

---

## How OpenSpec is shaped (read this once)

- **Specs describe the system as it is.** `openspec/specs/<capability>/spec.md` holds
  requirements (`### Requirement: …` with `SHALL`/`MUST`) and scenarios
  (`#### Scenario: …` with WHEN/THEN). They are the source of truth.
- **A change is a folder.** Work is planned as `openspec/changes/<change-name>/` with
  `proposal.md` (why and what), delta specs under `specs/` (ADDED / MODIFIED / REMOVED
  requirements against the main specs), `design.md` (how; optional for small changes) and
  `tasks.md` (a checklist).
- **Archive closes the loop.** When a change is built, archiving merges its deltas into
  `openspec/specs/` and moves the folder to `openspec/changes/archive/<date>-<name>/`.
- **Changes are named, not numbered.** Name the change in every request ("apply
  `add-csv-export`"). Several changes can be in flight at once, each in its own folder.
- **Project rules live in `openspec/config.yaml`.** Its `context` and per-artifact `rules`
  are fed to the agent for every artifact. It is this project's equivalent of spec-kit's
  constitution.
- **Artifacts carry state, not conversation memory.** Plan in one session, implement in a
  fresh one; the files are all the next session needs.
- **Check state any time** with `bash .openspec-seed/scripts/preflight.sh` (or ask Claude
  to run it). It lists every change in progress with its task count and the next skill to
  use, and checks the structure of every spec and delta. `preflight.sh <change>` shows one
  change in detail.
- **Stay on the current branch.** Nothing in OpenSpec or the seed creates or switches git
  branches. Check out the right branch before a local session starts.

---

## Part 1: set the project context (once)

Finalize already did this if you followed the README. To revisit it:

> Help me set up `openspec/config.yaml`. Start from `.openspec-seed/config-sample.yaml`,
> ask me for each `[ALL_CAPS]` value, and delete the lines that don't apply to this repo.
> Keep the `schema` line.

Keep the context to constraints an agent can't infer from the code (stack decisions,
non-negotiable principles, quality targets). Run preflight afterwards; it warns while any
placeholder remains.

---

## Part 2: a change, step by step

```
explore (optional) → propose → review → apply → verify → archive
```

### Step 1 (optional): `/openspec-explore`, think it through

> /openspec-explore Users keep asking for their data as a spreadsheet. What are our options,
> and what would we need to decide?

A thinking partner: it reads the code and existing specs, asks questions and sketches
options, but writes no code. When you've decided, it offers to capture the decision as a
change.

### Step 2: `/openspec-propose`, plan the change

> /openspec-propose Let users export their account data as CSV from the account page.
> It's for admins doing audits; must work for accounts with 100k rows.

It derives a name (`add-csv-export`), creates the change folder (NEW), and writes every planning
artifact in dependency order: `proposal.md` → delta `specs/` → `design.md` → `tasks.md`,
applying `config.yaml`'s context and rules to each. It asks only about ambiguities that
change scope or behaviour, and **stops after planning**: it never starts coding in the same
request.

Prefer to go one artifact at a time? Use `/openspec-new-change add-csv-export`, then
`/openspec-continue-change add-csv-export` for each artifact (review between them), or
`/openspec-ff-change add-csv-export` to write the rest in one go.

### Step 3: review and revise

Read the proposal, the delta specs and the tasks. To change the plan:

> /openspec-update-change add-csv-export: exports must be streamed, not built in memory, and
> drop the XLSX option.

Commit the planning artifacts, then end the session.

### Step 4: `/openspec-apply-change`, build it (fresh session)

> /openspec-apply-change add-csv-export

It reads the change's artifacts, works through `tasks.md` in order, ticks each task
(`- [x]`) as it's done, and stops if it's blocked or a task conflicts with the specs. You
can stop part way ("do the first task group only") and resume in a later session; it
picks up from the unticked tasks. Review the code, run the tests, commit.

### Step 5: `/openspec-verify-change`, check before closing

> /openspec-verify-change add-csv-export

Reports completeness (every task done, every requirement implemented), correctness
(scenarios covered by code and tests) and coherence (design followed). Non-destructive. Fix
what it flags with `/openspec-apply-change` or revise the plan with
`/openspec-update-change`, then verify again.

### Step 6: `/openspec-archive-change`, merge into the specs

> /openspec-archive-change add-csv-export

Checks artifacts and tasks are complete (and asks if not), merges the delta specs into
`openspec/specs/`, and moves the change to `openspec/changes/archive/`. Run it on the
integration branch, one session at a time (see *Shared artifacts* in `CLAUDE.md`).

`/openspec-sync-specs` merges deltas into the main specs without archiving (rarely needed);
`/openspec-bulk-archive-change` archives several finished changes in one go.

### Quick reference

| Step | Skill | Needs first | Produces / updates |
|---|---|---|---|
| Explore | `openspec-explore` | — | conversation; optionally a new change |
| Propose | `openspec-propose` | filled `config.yaml` | `changes/<name>/` proposal, specs, design, tasks |
| Step-by-step plan | `openspec-new-change`, `-continue-change`, `-ff-change` | — | the same artifacts, one at a time |
| Revise | `openspec-update-change` | a change | its planning artifacts |
| Implement | `openspec-apply-change` | `tasks.md` | code; `tasks.md` ticks |
| Verify | `openspec-verify-change` | implemented change | report (no file changes) |
| Archive | `openspec-archive-change` | verified change | `openspec/specs/`; change moved to `archive/` |
| Ask / route | `openspec` | — | answers, or hands off to the right skill |
| Learn | `openspec-onboard` | — | a guided practice change |

---

## Working without feature branches (e.g. `development` / `hotfix` / `main`)

OpenSpec never looks at the branch name: a change is a folder. So in a repo with only
long-lived branches:

- Run every step on the integration branch (`development`). Several changes coexist there
  as separate folders.
- Keep the branch shippable: apply one task group per session and commit only when tests
  pass. Unticked tasks simply wait.
- Archive on `development` once a change is verified.
- Hotfixes still update specs: a behaviour change on `hotfix` gets a small change folder
  (`/openspec-propose fix-…`) or, for a one-line fix, an edit to the in-flight change's
  delta specs, in the same commit as the code.

Record the branch model in `CLAUDE.md` so every session knows which branch to expect.

## Several changes in parallel

- **One session per change.** Two sessions on the same change both edit its `tasks.md` and
  conflict.
- **Names don't collide by number** (OpenSpec has none), but two sessions could choose the
  same name. Before proposing, Claude fetches and checks the integration branch's
  `openspec/changes/`. If a name was taken anyway, rename the folder merged second.
- **Main specs are shared.** Two changes that modify the same capability both carry deltas
  against it. Archive them one at a time on the integration branch; the second archive
  applies its deltas on top of the first.
- **Local agents need one `git worktree` each**, never one shared checkout (one agent's
  `git pull` rewrites files under the others). In a repo without feature branches, give
  each agent a short-lived branch off `development` and merge it back after the step.
- **Cloud sessions** are separate clones; sessions on the same branch just pull when a push
  is rejected.

---

## One Claude Code, several SDD kits

You can use spec-kit in one project and OpenSpec in another from the same Claude Code
install, as long as each kit lives in its project:

1. **Claude Code loads skills from two places**: `~/.claude/skills/` (every project) and
   `<project>/.claude/skills/` (that project only). Both seeds put their skills in the
   project. Keep `~/.claude/skills/` free of `speckit-*` and `openspec*` skills, and
   `~/.claude/commands/` free of `speckit*` and `opsx` commands.
2. **Upstream OpenSpec installs machine-wide by default.** Its CLI (`openspec init`
   without `--scope project`, or `npx skills add Fission-AI/OpenSpec -g`) puts skills in
   `~/.agents/skills` and links them into `~/.claude/skills`, where every project, spec-kit
   ones included, then sees them. This seed needs no CLI, so don't run those commands at
   all.
3. **Nothing goes in Claude Code settings.** The seed adds no hooks, env or permissions to
   any `settings.json` (project `.claude/settings.json` or user `~/.claude/settings.json`),
   so your own hooks are untouched and a spec-kit project sees nothing from OpenSpec.
4. **Nothing is installed on the machine.** No CLI, no Node packages. Everything OpenSpec
   needs is in the project's files.
5. **Keep SDD routing in each project's `CLAUDE.md`**, never in `~/.claude/CLAUDE.md`.
6. **One kit per project.** Don't install both seeds into the same repo; preflight warns if
   it finds `.specify/` or `speckit-*` skills next to OpenSpec.
7. **Check with preflight.** `bash .openspec-seed/scripts/preflight.sh` lists any
   machine-wide SDD skills or commands it finds, any OpenSpec mention in a Claude Code
   settings file, and any second kit in the project.

To clean up a machine that has OpenSpec installed globally, look in `~/.claude/skills/` and
`~/.agents/skills/` (on Windows, `%USERPROFILE%\.claude\skills` and
`%USERPROFILE%\.agents\skills`) for `openspec*` folders and delete them. Projects built
from this seed keep working: they carry their own copies.

---

## Troubleshooting

- **A skill mentions running `openspec …`**: the project has upstream (CLI) skills, not
  the seed's. Preflight warns about this. Replace `.claude/skills/openspec*/` with the
  seed's copies.
- **Preflight: "OpenSpec mentioned in Claude Code settings"**: something other than the
  seed added an OpenSpec hook, env var or permission to a `settings.json`. The seed needs
  none of it; remove it if you don't want it there.
- **A skill says the project isn't set up for OpenSpec**: there is no `openspec/` folder at
  the repo root, or the session started in a subfolder. Run preflight.
- **`$'\r': command not found` from preflight on Windows**: the script was checked out
  with CRLF line endings. Make sure the seed's `.gitattributes` is in the repo, then
  re-check the scripts out: delete `.openspec-seed/scripts/preflight.sh` and
  `parse-spec.awk`, and run `git checkout -- .openspec-seed/scripts` (or re-clone).
- **Preflight error on a spec you didn't touch**: someone edited `openspec/specs/` by hand.
  Fix the structure it reports; requirements should only change through archive or sync.
- **Archive refuses a MODIFIED block**: the block must contain every existing scenario of
  that requirement. Copy the whole current block from the main spec, then edit it.
