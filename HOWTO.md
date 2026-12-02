# How to use OpenSpec with Claude Code (openspec-seed)

A step-by-step guide: get OpenSpec into a project, then take a change from idea to
archived spec. It works the same in **Claude Code on the web** and **local Claude Code on
Windows** (or macOS/Linux). There is nothing to install on your machine: no OpenSpec CLI,
no Node, no Claude Code settings.

- [Part 1: Install into a project](#part-1-install-into-a-project)
- [Part 2: The workflow at a glance](#part-2-the-workflow-at-a-glance)
- [Part 3: Step by step](#part-3-step-by-step)
- [Part 4: Navigating the workflow](#part-4-navigating-the-workflow)
- [Part 5: Quick reference](#part-5-quick-reference)

---

## Part 1: Install into a project

### A. New project (recommended)

1. **Once:** on the seed repo's GitHub page, open **Settings** and tick **Template
   repository**.
2. Click **Use this template → Create a new repository** and name your project.
3. Open the new repo in Claude Code:
   - **Web:** start a Claude Code session on the repo.
   - **Windows:** you need Git for Windows (Claude Code already requires it). Clone and
     open Claude Code in the folder:

     ```bash
     git clone https://github.com/<you>/<new-project>.git
     ```

4. Paste the **finalize prompt** from the seed's `README.md` ("Initialise a new project
   from this seed"). Claude:
   - merges the OpenSpec section (routing, rules and the *OpenSpec operations*) into
     `CLAUDE.md` and fills in your build/test commands, branch model and shared files,
     asking you where it needs to;
   - sets up `openspec/config.yaml`: your house principles from
     `.openspec-seed/config-sample.yaml`, or a short context written from the repo (it asks
     which);
   - removes the seed-only files (`INSTALL.md`, `CLAUDE.snippet.md`), runs the check
     script and commits.
5. Confirm it worked:

   > Run `bash .openspec-seed/scripts/preflight.sh`.

   You want `0 error(s)` and no warning about the config. Done: the skills are available
   in every Claude Code session in this repo, and only in this repo.

### B. Existing project

Open a Claude Code session on the project and use the "Alternative: let Claude copy the
seed in" prompt in the seed's `INSTALL.md`. Claude copies `.claude/skills/openspec*/`,
`.openspec-seed/` and `openspec/` in, merges `CLAUDE.md`, and stops to ask if it finds
another SDD kit (one kit per project).

### What gets installed

| Path | What it is |
|---|---|
| `.claude/skills/openspec*/` | The 13 skills (`/openspec-explore`, `/openspec-propose`, …) |
| `CLAUDE.md` (OpenSpec section) | Rules, and the operations the skills follow |
| `openspec/config.yaml` | Your project context and rules, applied to every artifact |
| `openspec/specs/` | How the system behaves today (fills up as changes are archived) |
| `openspec/changes/` | Changes in progress, plus `archive/` |
| `.openspec-seed/` | Artifact templates, the `preflight.sh` check, guides |

Nothing goes in `~/.claude`, any `settings.json`, or your PATH, so other projects
(spec-kit ones included) never see OpenSpec.

---

## Part 2: The workflow at a glance

```
  idea
   |
   v
 /openspec-explore ........ (optional) think it through, read the code; writes nothing
   |
   v
 /openspec-propose ........ writes the plan: proposal.md, specs/, design.md, tasks.md
   |
   +--> review the plan --> /openspec-update-change (revise) --+
   |                                                           |
   v  <--------------------------------------------------------+
 /openspec-apply-change ... implements tasks.md, ticking tasks off (resumable)
   |
   v
 /openspec-verify-change .. checks the code against the plan; changes nothing
   |      |
   |      +--> gaps? back to /openspec-apply-change (or update the plan)
   v
 /openspec-archive-change . merges the spec changes into openspec/specs/, archives
   |
   v
 openspec/specs/ is now the source of truth for that behaviour
```

Three habits make it work:

- **Name the change in every request** after it exists: "`/openspec-apply-change
  add-csv-export`". Several changes can be in flight at once.
- **One step per session.** Plan in one session, implement in a fresh one, verify and
  archive in another. The files carry everything the next session needs.
- **When unsure, ask `/openspec`** ("where does add-csv-export stand?") or run
  `bash .openspec-seed/scripts/preflight.sh`.

---

## Part 3: Step by step

The example throughout is a CSV export feature.

### Step 1: `/openspec-explore`: map the problem and understand the codebase

**Use it when** the idea is still fuzzy, there are several ways to do it, or you don't know
the relevant code yet. Skip it when you already know what you want.

> /openspec-explore Users keep asking for their data as a spreadsheet. Look at how account
> data is stored and served today, and help me work out what we'd need to decide.

**What happens:** Claude reads the code, tests and existing specs, asks one focused
question at a time, sketches options and trade-offs (often as ASCII diagrams) and gives a
recommendation when the evidence supports one. It keeps track of decisions vs open
questions in the conversation.

**What it writes:** nothing. No code, no files.

**You're done when** you know what you want. Claude offers to turn the decisions into a
proposal; say yes and it hands over to `/openspec-propose` with a suggested name.

### Step 2: `/openspec-propose`: draft proposal.md, specs/, design.md, tasks.md

**Before the first proposal:** `openspec/config.yaml` must have a project context with no
placeholders. If it doesn't, the skill stops and offers to fill it.

> /openspec-propose Let admins export all account data as CSV from the account page. It's
> for audits; must handle accounts with 100k rows.

**What happens:** Claude picks a name (`add-csv-export`), creates
`openspec/changes/add-csv-export/`, and writes each artifact in order, applying your
config's context and rules to each:

| File | Says | Notes |
|---|---|---|
| `proposal.md` | **Why** and **what**: motivation, what changes, which capabilities (specs) are new or modified, impact | The Capabilities list decides which spec files follow |
| `specs/<capability>/spec.md` | **What the system must do**, as a *delta*: `## ADDED` / `## MODIFIED` / `## REMOVED` / `## RENAMED Requirements`, each requirement with `SHALL`/`MUST` and `#### Scenario:` WHEN/THEN | One file per capability |
| `design.md` | **How**: context, decisions with alternatives, risks, migration | Only when the change is cross-cutting, risky or ambiguous; Claude says if it skips it |
| `tasks.md` | **The checklist**: numbered groups of `- [ ] 1.1 …` tasks, each saying how to verify it | Tests and docs land with the group that needs them |

It asks you only about things that change scope or behaviour, runs the structural checks
(VALIDATE), commits, and **stops**. It never starts coding in the same request.

**Your job now: review the plan.** Read the proposal and the specs especially: the specs
become the source of truth. To change anything:

> /openspec-update-change add-csv-export: stream the export instead of building it in
> memory, and drop the XLSX option.

It drafts the edit, checks the other artifacts still agree with it, and asks before writing
each file.

*Prefer to go one artifact at a time?* Use `/openspec-new-change add-csv-export`, then
`/openspec-continue-change add-csv-export` once per artifact (reviewing in between), or
`/openspec-ff-change add-csv-export` for the rest.

### Step 3: `/openspec-apply-change`: implement tasks from the specification

Start a **fresh session**:

> /openspec-apply-change add-csv-export

**What happens:** Claude reads the proposal, specs, design, tasks and your config, shows
progress ("0/9 tasks"), then works through `tasks.md` in order. For each task it makes the
change, runs the check the task names, ticks it (`- [x]`) and commits at sensible points.

**It pauses and asks** when a task is unclear, when the code shows the plan is wrong (it
suggests `/openspec-update-change`: the specs change before the code), or when a task
would need more than the specs describe.

**It's resumable.** Stop whenever you like ("just do task group 1"). The next
`/openspec-apply-change add-csv-export` picks up from the first unticked task. On a shared
branch like `development`, doing one task group per session keeps the branch shippable.

### Step 4: `/openspec-verify-change`: check the implementation matches the spec

> /openspec-verify-change add-csv-export

**What happens:** a read-only review that changes nothing. Claude reports:

- **Completeness:** every task ticked; every ADDED/MODIFIED requirement implemented;
  REMOVED behaviour actually gone; RENAMED behaviour unchanged.
- **Correctness:** each scenario's WHEN → THEN holds in the code, and a test covers it.
- **Coherence:** the code follows `design.md` and your config's rules.

Each issue is CRITICAL, WARNING or SUGGESTION, with file:line and a fix, then a verdict.

**If it finds gaps:** fix them with `/openspec-apply-change add-csv-export` (missing work)
or `/openspec-update-change add-csv-export` (the plan was wrong), then verify again.

### Step 5: `/openspec-archive-change`: archive completed changes

Run it on your **integration branch** (the one named in `CLAUDE.md`, e.g. `development` or
`main` after the PR merges), one archive at a time:

> /openspec-archive-change add-csv-export

**What happens:**

1. It checks the plan is complete and every task is ticked (asks if not).
2. It validates the change and stops on any error.
3. It shows what it will do to each main spec (`+2 added ~1 modified …`) and asks you to
   confirm.
4. It merges the delta specs into `openspec/specs/` (all or nothing) and moves the change
   to `openspec/changes/archive/YYYY-MM-DD-add-csv-export/`.
5. It commits both together.

**Afterwards** `openspec/specs/export/spec.md` (for example) describes the behaviour as
built, and the next change that touches it starts from there. Review the archive commit's
diff: it is your new source of truth.

Several finished changes? `/openspec-bulk-archive-change` archives them in a safe order.

---

## Part 4: Navigating the workflow

### "Where am I? What's next?"

> /openspec where do things stand?

or run `bash .openspec-seed/scripts/preflight.sh`:

```
Changes
        add-csv-export: tasks 4/9. Next: implement: openspec-apply-change
        fix-login-timeout: tasks 0/0. Next: write the delta specs: openspec-continue-change / openspec-ff-change
```

`preflight.sh add-csv-export` shows one change in detail: which artifacts exist, which tasks
are open (with line numbers), and the structural checks.

### Common situations

| Situation | Do this |
|---|---|
| Not sure which skill to use | `/openspec <describe what you want>`: it routes to the right skill |
| Idea not clear yet | `/openspec-explore` |
| Plan needs changing (before or during coding) | `/openspec-update-change <name>: <what changed>` |
| Planning was interrupted part way | `/openspec-continue-change <name>` (one artifact) or `/openspec-ff-change <name>` (the rest) |
| Implementation stopped part way | `/openspec-apply-change <name>`: resumes at the first unticked task |
| Code revealed the spec is wrong | Stop, `/openspec-update-change <name>`, then resume apply |
| Verify found gaps | `/openspec-apply-change <name>`, then verify again |
| Other work needs the new specs before this change is archived | `/openspec-sync-specs <name>` (merges without archiving) |
| Several changes are finished | `/openspec-bulk-archive-change` |
| First time, want to learn by doing | `/openspec-onboard`: one small real change through every step, explained |
| A step refuses to run | Read its message: it names the missing artifact or the failing check, and the skill that fixes it |

### Rules the skills enforce

- No code without a `tasks.md`; planning and implementing are separate requests.
- Behaviour changes update the specs **before** the code.
- `openspec/specs/` changes only through archive or sync, never by hand (except a spec's
  `## Purpose`).
- No archive while validation reports an error.
- Work stays on the current git branch; nothing creates or switches branches.

### Working in parallel

Different changes can run in different sessions at the same time: name the change in every
prompt, and keep one session per change. Archive one change at a time on the integration
branch. Locally, give each parallel agent its own `git worktree`. Details:
`.openspec-seed/USAGE.md`.

---

## Part 5: Quick reference

| Step | Command | Reads | Writes |
|---|---|---|---|
| Explore | `/openspec-explore <topic>` | code, specs, changes | nothing |
| Propose | `/openspec-propose <what to build>` | config, code, specs | `changes/<name>/` proposal, specs, design, tasks |
| Revise | `/openspec-update-change <name>: <edit>` | the change | its planning files (after you confirm) |
| Implement | `/openspec-apply-change <name>` | the change, config | code, ticks in `tasks.md` |
| Verify | `/openspec-verify-change <name>` | the change, code, tests | nothing (a report) |
| Archive | `/openspec-archive-change <name>` | the change, main specs | `openspec/specs/`, moves the change to `archive/` |
| Status | `/openspec` or `bash .openspec-seed/scripts/preflight.sh` | everything | nothing |

**More detail:** `.openspec-seed/USAGE.md` (full guide, parallel work, branch models,
troubleshooting) · `CLAUDE.md` (the rules and operations the skills follow) ·
`.openspec-seed/README.md` (how this differs from upstream OpenSpec).
