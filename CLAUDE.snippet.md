<!--
  CLAUDE.md snippet: Spec-Driven Development routing for OpenSpec.

  This is NOT a standalone CLAUDE.md. Paste the two sections below into the
  target repo's CLAUDE.md (create one if it has none), then fill the <FILL IN>
  placeholders with that repo's real layout and commands. Delete this comment
  block when you paste.

  Everything below the line is meant for the target repo's CLAUDE.md verbatim
  (after filling placeholders).
-->

---

## Build, test & lint

<!-- FILL IN: replace with this repo's real install/test/lint/run commands.
     Single-deployable example: -->

| Task | Command |
|------|---------|
| Install | `<FILL IN>` |
| Test | `<FILL IN>` |
| Lint | `<FILL IN>` |
| Run | `<FILL IN>` |

<!-- If this repo has more than one deployable, use a row per deployable with an
     Area column instead, and list the same tags in openspec/config.yaml's tasks rule. -->

## Spec-Driven Development (OpenSpec)

This repo uses [OpenSpec](https://github.com/Fission-AI/OpenSpec) for spec-driven
development, installed as Claude Code **skills** kept in this repo (not on the machine).
Provenance, pin and upgrade: `.openspec-seed/README.md`. Day-to-day guide:
`.openspec-seed/USAGE.md`.

**This project uses OpenSpec only.** Do not use spec-kit (`speckit-*`, `.specify/`) or
any other SDD kit's skills here, even if one is installed elsewhere on the machine.

**Where things live:**
- `openspec/specs/<capability>/spec.md`: how the system behaves today (source of truth).
- `openspec/changes/<change-name>/`: one planned change: `proposal.md` (why/what),
  `specs/**` (delta specs: ADDED / MODIFIED / REMOVED requirements), `design.md` (how),
  `tasks.md` (checklist).
- `openspec/changes/archive/`: finished changes; archiving merges their deltas into
  `openspec/specs/`.
- `openspec/config.yaml`: project context and per-artifact rules. Its `context` and
  `rules` are non-negotiable constraints on every proposal, design and task list.

**Workflow: one skill per step** (invoke by name, e.g. `/openspec-propose`; `/openspec`
routes a request you're unsure about):

1. `openspec-explore` (optional): think a problem through; writes no code.
2. `openspec-propose`: create a change and all its planning artifacts in one go.
   (Step by step instead: `openspec-new-change`, then `openspec-continue-change` per
   artifact, or `openspec-ff-change` for the rest.)
3. `openspec-update-change`: revise a change's plan.
4. `openspec-apply-change`: implement the change's `tasks.md`, ticking tasks off.
5. `openspec-verify-change`: check the code against the change before archiving.
6. `openspec-archive-change`: merge the deltas into `openspec/specs/` and archive.
   (`openspec-sync-specs` merges without archiving; `openspec-bulk-archive-change` for
   several.) `openspec-onboard` is a guided first run.

**Name the change in every request** (e.g. "apply `add-csv-export`"). With none named,
the skills use the only change in progress or ask. Change names are kebab-case, verb-led
and specific (`add-csv-export`, not `export`); before creating one, `git fetch` and check
the integration branch's `openspec/changes/` so two sessions don't pick the same name.

**Hard gates (do not bypass):**
- No implementation code without a change whose `tasks.md` exists. Planning
  (`openspec-propose` and friends) and implementing (`openspec-apply-change`) run in
  separate requests, preferably separate sessions.
- Any change in observable behaviour updates the change's delta specs (and `design.md` /
  `tasks.md` if affected) **before** the code.
- `openspec/config.yaml` must have project `context` and no `[ALL_CAPS]` or `<FILL IN>`
  placeholders before the first change is proposed.
- Never edit `openspec/specs/` by hand; it changes only through archive or sync.
- Conflicts with `openspec/config.yaml`'s context or rules are resolved by changing the
  change's artifacts, or by an explicit edit to `config.yaml`, never by ignoring them.

**OpenSpec CLI and seed tooling:**
- The skills drive the `openspec` CLI, pinned in `.openspec-seed/seed.json`. **Before the
  first OpenSpec skill or `openspec` command in a session, run
  `node .openspec-seed/scripts/ensure-cli.mjs` once** (and again if `openspec` is ever
  "command not found"). It installs the pinned CLI when none is present; its one-line
  message says whether it is ready.
- Check state any time: `node .openspec-seed/scripts/doctor.mjs` (CLI, skills, separation
  from other projects, config placeholders, changes in progress with their next step).
- Do **not** add anything for OpenSpec to any Claude Code `settings.json` (project or
  user): no hooks, env, or permissions. The seed needs none, and settings can reach beyond
  this project.
- Do **not** run `openspec init`, `openspec update`, `openspec config profile`, or
  `npx skills add` in a session: they rewrite seed-managed files or machine-wide state.
  Skills are refreshed only with `node .openspec-seed/scripts/refresh-skills.mjs`.

**Branch & session rules:**
- Work on the **current git branch only**. Never `git checkout -b`, `git switch -c`, or
  `git branch`: a cloud session can only push to the current branch, and locally the
  user checks out the intended branch before the session starts.
- Branch model: `<FILL IN>`
  <!-- FILL IN: state the repo's branches and where OpenSpec work lands. Feature-branch
       repos: e.g. "one branch per change, PR into main; archive after merge, on main".
       No-feature-branch repos: e.g. "long-lived development / hotfix / main only; all
       OpenSpec work (proposals, code, archive) runs on development, which is promoted to
       main". Changes are identified by openspec/changes/<name>/, never by a branch. -->
- Commit artifacts as they are produced (proposal, specs, design, tasks, code).
- One change per session; one step (plan, apply, verify/archive) per session is best.

**Shared artifacts (files more than one change touches):**
Everything under `openspec/changes/<name>/` belongs to one change. Any other document or
record that several changes update is shared; sessions working on different changes in
parallel would otherwise conflict on it or overwrite each other's entries. Every shared
artifact is listed here with the one way it is changed, and sessions follow that rule. A
session that has to change an unlisted one appends only, tags the entry with its change
name, and flags the file in its report so a row gets added here. Source code is not
covered: code conflicts between changes are ordinary merges.

| File | How it is changed |
|------|-------------------|
| `openspec/specs/**` | Only by `openspec-archive-change` / `openspec-sync-specs`, one session at a time, on the integration branch, after the change's code has merged there |
| `openspec/config.yaml` | One session at a time, on the integration branch |
| `CLAUDE.md` | One session at a time, on the integration branch |
| `.claude/skills/openspec*/`, `.agents/skills/` | Only by `refresh-skills.mjs` (see `.openspec-seed/README.md`) |
| `<FILL IN>` | `<FILL IN>` |

<!-- FILL IN: add a row for every other file several changes update, e.g. DECISIONS.md,
     CHANGELOG.md, README.md, a docs/ set the config's context requires, a migrations
     index. Give each exactly one rule:
     - Append-only, keyed by change: add entries/rows tagged with the change name (e.g.
       "[add-csv-export]"); never edit, renumber or reorder another change's entries, so a
       merge conflict is always "keep both". Suits documents every change must update.
     - Change-local first: the change records it in its own design.md; only cross-cutting
       items are copied here, one session at a time.
     - One file per entry: e.g. docs/decisions/NNNN-title.md instead of one log.
     - Serialized: edited by one session at a time on the integration branch.
     Delete the placeholder row if the repo has no other shared artifacts. -->
