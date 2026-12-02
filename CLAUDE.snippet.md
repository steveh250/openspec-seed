<!--
  CLAUDE.md snippet: Spec-Driven Development routing for OpenSpec (CLI-free).

  This is NOT a standalone CLAUDE.md. Paste the two sections below into the
  target repo's CLAUDE.md (create one if it has none), then fill the <FILL IN>
  placeholders with that repo's real layout and commands. Delete this comment
  block when you paste.

  Everything below the line is meant for the target repo's CLAUDE.md verbatim
  (after filling placeholders). The "OpenSpec operations" subsection is what the
  skills call; keep it whole.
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

This repo uses the [OpenSpec](https://github.com/Fission-AI/OpenSpec) methodology and file
format, installed as Claude Code **skills** kept in this repo. It does **not** use the
`openspec` CLI: the jobs the CLI did are the **OpenSpec operations** at the end of this
section, and the skills call them by name. Do not install or run the `openspec` CLI here.
The files stay in OpenSpec's format, so the real CLI could still read them. Provenance:
`.openspec-seed/README.md`. Day-to-day guide: `.openspec-seed/USAGE.md`.

**This project uses OpenSpec only.** Do not use spec-kit (`speckit-*`, `.specify/`) or any
other SDD kit's skills here, even if one is installed elsewhere on the machine. Do not add
anything for OpenSpec to any Claude Code `settings.json` (project or user).

**Where things live:**
- `openspec/specs/<capability-path>/spec.md`: how the system behaves today (source of truth).
- `openspec/changes/<change-name>/`: one planned change: `.openspec.yaml` (metadata),
  `proposal.md` (why/what), `specs/<capability-path>/spec.md` (delta specs: ADDED /
  MODIFIED / REMOVED / RENAMED requirements), `design.md` (how), `tasks.md` (checklist).
- `openspec/changes/archive/YYYY-MM-DD-<change-name>/`: finished changes.
- `openspec/config.yaml`: project `context` and per-artifact `rules`: non-negotiable
  constraints on every artifact. `operations.apply` / `operations.archive` guidance too.
- `.openspec-seed/artifacts/<artifact>.md`: how to write each artifact, with its template.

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

**Name the change in every request** (e.g. "apply `add-csv-export`"). With none named, the
skills use the only change in progress or ask.

**Hard gates (do not bypass):**
- No implementation code without a change whose `tasks.md` exists. Planning
  (`openspec-propose` and friends) and implementing (`openspec-apply-change`) run in
  separate requests, preferably separate sessions.
- Any change in observable behaviour updates the change's delta specs (and `design.md` /
  `tasks.md` if affected) **before** the code.
- `openspec/config.yaml` must have project `context` and no `[ALL_CAPS]` or `<FILL IN>`
  placeholders before the first change is proposed.
- Never edit `openspec/specs/` by hand except a capability's `## Purpose`; requirements
  change only through MERGE (archive or sync).
- No ARCHIVE or MERGE while VALIDATE reports an error for the change.
- Conflicts with `openspec/config.yaml`'s context or rules are resolved by changing the
  change's artifacts, or by an explicit edit to `config.yaml`, never by ignoring them.

**Seed tooling:** `bash .openspec-seed/scripts/preflight.sh` lists specs and changes with
each change's next step, checks the structure of every spec and delta, and flags SDD kits
leaking in from the machine. `preflight.sh <change>` shows one change in detail. Read-only.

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
| `openspec/specs/**` | Only by MERGE (via `openspec-archive-change` / `openspec-sync-specs`), one session at a time, on the integration branch, after the change's code has merged there |
| `openspec/config.yaml` | One session at a time, on the integration branch |
| `CLAUDE.md` | One session at a time, on the integration branch |
| `.claude/skills/openspec*/`, `.openspec-seed/` | Only when upgrading the seed (see `.openspec-seed/README.md`) |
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

### OpenSpec operations

The skills name these operations in capitals. Perform them exactly as written. Paths are
relative to the repo root. A *requirement block* runs from its `### Requirement: <name>`
line up to the next `### ` or `## ` heading (its `#### Scenario:` blocks included).
Requirement names match exactly, ignoring leading/trailing whitespace and runs of spaces.

**LIST** (`preflight.sh` prints the same).
- *Changes*: every folder in `openspec/changes/` except `archive/`. For each, count the
  tracked tasks in `tasks.md` (lines `- [ ] …`; done when the box holds only `x` or `X`):
  status `no-tasks` (no tasks file or no checkboxes), `in-progress`, or `complete`.
- *Specs*: every `openspec/specs/<capability-path>/spec.md`, with its `## Purpose` and its
  number of `### Requirement:` blocks.

**STATUS `<change>`**: the artifact graph of the spec-driven schema:
`proposal` → `specs` and `design` → `tasks` → apply.
- `proposal` is done when `proposal.md` exists.
- `specs` is done when at least one `specs/**/spec.md` exists, or *skipped* when
  `.openspec.yaml` has `skip_specs: true` (then none may exist).
- `design` is done when `design.md` exists. It is conditional: when its instruction says it
  isn't needed it may be skipped, and it then counts as satisfied.
- `tasks` is done when `tasks.md` exists. Ready once `specs` and `design` are satisfied.
- An artifact is *ready* when everything it requires is done (or skipped), else *blocked*.
- Planning is complete when proposal, specs and tasks are done or skipped. Apply needs
  `tasks`.
- Status is file existence only: a done `tasks` does not prove `specs` exists. Walk the
  `requires` edges, not just the last artifact.

**NEW `<name>`**: create a change.
1. The name is kebab-case (`^[a-z0-9]+(-[a-z0-9]+)*$`), verb-led and specific
   (`add-csv-export`).
2. Stop if `openspec/changes/<name>/` or `openspec/changes/archive/*-<name>/` exists. Run
   `git fetch` and check the integration branch's `openspec/changes/` for the same name.
3. Create `openspec/changes/<name>/.openspec.yaml` containing exactly
   `schema: spec-driven` and `created: <YYYY-MM-DD>` (today, local date), one per line.
4. Create `openspec/changes/archive/` and `openspec/specs/` if missing. Never create
   `openspec/` itself in a repo that doesn't have it: stop and say OpenSpec isn't set up.

**INSTRUCTIONS `<artifact>` `<change>`**: before writing any artifact (or applying):
1. Read `.openspec-seed/artifacts/<artifact>.md`: its instruction is authoritative and its
   template is the file's structure.
2. Read `openspec/config.yaml`: apply `context` (all artifacts) and `rules.<artifact>` as
   constraints. **Never copy them into the artifact.**
3. Re-read from disk every artifact it requires (the user may have edited them).
4. Inspect the relevant code, tests and docs before drafting; keep it read-only and
   proportional. Ground scope and tasks in what you find; ask about ambiguities that change
   scope, behaviour, compatibility or acceptance criteria.
5. Write the file at the artifact's output path, then confirm it exists.

**VALIDATE `<change>` | specs | all**: report every *error* and *warning* with file and
line. Errors block MERGE and ARCHIVE; warnings are shown and fixed where reasonable. Run
`bash .openspec-seed/scripts/preflight.sh <change>` first: it does the structural checks
(marked †); do the rest by reading.
- *Change* (`proposal.md`): error if `## Why` or `## What Changes` is missing or empty, or
  `## Why` is under 50 characters; warning over 1000. Error if the change has no delta
  spec and no `skip_specs: true`, or has both. Warning over 10 delta files.
- *Delta spec* (each `specs/<capability-path>/spec.md`):
  - † Error: a `## ` section other than `Purpose` / `ADDED Requirements` /
    `MODIFIED Requirements` / `REMOVED Requirements` / `RENAMED Requirements`, or no
    requirement in any of the four.
  - † Error: an ADDED or MODIFIED requirement whose description (text before its first
    scenario) lacks `SHALL` or `MUST`, or that has no `#### Scenario:` (exactly four `#`).
    Warning: a scenario without a WHEN/GIVEN and a THEN step; an ADDED description over
    500 characters.
  - Error: a REMOVED requirement without `**Reason**` and `**Migration**`.
  - † Error: a RENAMED `FROM:` not followed immediately by its `TO:`, or a stray one.
  - Error: a name twice in one section, or in two of ADDED / MODIFIED / REMOVED; a REMOVED
    naming a RENAMED `FROM`; an ADDED equal to a RENAMED `TO`; a MODIFIED naming a renamed
    requirement by its old name.
  - Against `openspec/specs/<capability-path>/spec.md`: when it doesn't exist, MODIFIED or
    RENAMED is an error (REMOVED is ignored with a note) and a missing or sub-50-character
    `## Purpose` is a warning. When it exists: a MODIFIED, REMOVED or RENAMED `FROM` name
    that isn't there is an error (say if a near match differing only in case or spacing
    exists); a RENAMED `TO` or ADDED name already there is an error unless the ADDED block
    is identical (already synced); a MODIFIED block missing one of the existing
    requirement's `#### Scenario:` names is an error.
- *Main spec* (each `openspec/specs/**/spec.md`): † error without `## Purpose` or
  `## Requirements`, or with no requirement; † the requirement rules above; warning for a
  Purpose under 50 characters or still `TBD …`.
- *Tasks*: † warning for a task line that isn't `- [ ] N.M …` or `- [x] N.M …`.

**MERGE `<change>`**: apply the change's deltas to the main specs (archive and sync use
this). Plan every file first; write nothing unless every file merges cleanly.
For each delta `openspec/changes/<change>/specs/<capability-path>/spec.md`, with target
`openspec/specs/<capability-path>/spec.md`:
1. **New target** (file missing): only ADDED applies. Start from exactly:
   `# <capability-path> Specification` / blank / `## Purpose` / blank / the delta's
   `## Purpose` text, or `TBD - created by archiving change <change>. Update Purpose after
   archive.` / blank / `## Requirements`.
2. **Existing target**: keep everything outside `## Requirements` unchanged, then apply in
   this order:
   1. RENAMED: change the block's header to the `TO` name; keep its content and position.
   2. REMOVED: delete the block. (Not there: note it as already removed.)
   3. MODIFIED: replace the whole block with the delta's block, in the same position.
   4. ADDED: append each block, in delta order, at the end of `## Requirements`. Skip one
      identical to an existing block (already synced).
3. Separate blocks with exactly one blank line; end the file with one newline. Keep any
   text between `## Requirements` and the first requirement.
4. If a target ends up with no requirements, the capability is retired: ask the user before
   deleting `openspec/specs/<capability-path>/`.
5. Re-check each merged spec with VALIDATE (main spec rules). Report per spec:
   `+added ~modified -removed →renamed`, and name any spec left with the `TBD` Purpose.

**ARCHIVE `<change>`**: finish a change.
1. STATUS: if planning artifacts are missing, show which and ask before going on.
2. Count unchecked tasks; if any, list them and ask before going on.
3. VALIDATE the change; stop on any error.
4. Unless `skip_specs: true`, MERGE. Stop if it fails; nothing is written.
5. Move `openspec/changes/<change>/` to
   `openspec/changes/archive/<YYYY-MM-DD>-<change>/` (today, local date) with `git mv`
   (a plain move for files git doesn't track yet). Stop if that folder exists.
6. Follow `operations.archive.guidance` in `openspec/config.yaml`. Commit the merged specs
   and the move together; report what was archived and merged.
