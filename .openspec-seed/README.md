# .openspec-seed: provenance, deviations and upgrades

This folder, `.claude/skills/openspec*/` and `openspec/` implement the
[OpenSpec](https://github.com/Fission-AI/OpenSpec) methodology as Claude Code skills that
need **no OpenSpec CLI**, for Claude Code cloud sessions and local Claude Code on Windows,
macOS and Linux. They were deployed from the portable **openspec-seed** (see the seed's
`INSTALL.md`). The seed adds nothing to any Claude Code `settings.json`, project or user,
and installs nothing on the machine.

## Path taken

**Upstream fetch + adapt.** The seed was adapted from OpenSpec's own release files, not
reconstructed from memory. The pristine sources are kept under `upstream/2.2.0/` for
diffing on upgrade.

- Upstream: `Fission-AI/OpenSpec` (npm `@fission-ai/openspec`)
- Release: **2.2.0** (tag `v2.2.0`, 2026-11-24)
- Schema: `spec-driven` (proposal → specs, design → tasks → apply)

## Kept verbatim (in `upstream/2.2.0/`, reference only; Claude Code doesn't load them)

- `schema/schema.yaml` and `schema/templates/{proposal,spec,design,tasks}.md`
- `skills/openspec*/SKILL.md` (+ the router's `references/`): the 13 skills
  `openspec init` generates for the full workflow set.

## Authored for the seed

- `.claude/skills/openspec*/SKILL.md` (13): same names, triggers and behaviour as
  upstream's, rewritten to call the *OpenSpec operations* in `CLAUDE.md` instead of the
  CLI. About 775 lines against upstream's ~3,000, mostly because CLI plumbing, store
  handling and lifecycle hooks are gone.
- `CLAUDE.snippet.md` → the project's `CLAUDE.md`: routing, hard gates, branch rules, the
  *Shared artifacts* table, and the **OpenSpec operations** (LIST, STATUS, NEW,
  INSTRUCTIONS, VALIDATE, MERGE, ARCHIVE).
- `artifacts/*.md`: the schema's per-artifact instructions and templates, one file each,
  with CLI references replaced by the operations.
- `scripts/preflight.sh` + `scripts/parse-spec.awk`: read-only status and structural
  checks in bash/awk (Git Bash on Windows).
- `config-sample.yaml`: the house principles from the spec-kit seed's
  `constitution-sample.md`, as OpenSpec `context` / `rules` / `operations`.
- `openspec/config.yaml` (from `openspec init`'s template) and the empty `openspec/specs/`,
  `openspec/changes/archive/`.
- `.gitattributes`, `USAGE.md`.

## Deviations from upstream (and why)

1. **No CLI.** Upstream's skills call the `openspec` CLI for every step: `instructions`
   (templates, schema guidance, project context), `status` (artifact graph), `new change`,
   `validate`, `archive` (merging deltas into the main specs), `list`. A cloud container
   starts without it, Windows needs Node 22.20+ for it, and keeping it present meant either
   a SessionStart hook (a `settings.json` entry) or relying on Claude to install it. Each
   CLI job is now an operation written out in `CLAUDE.md`, and the skills call them by
   name. The templates and instructions the CLI served from its package are vendored in
   `artifacts/`.

2. **The file format is unchanged.** Change folders (`.openspec.yaml` with `schema` and
   `created`), proposal/design/tasks, delta specs (ADDED / MODIFIED / REMOVED / RENAMED,
   `#### Scenario:`), main specs (`# <cap> Specification`, `## Purpose`,
   `## Requirements`) and archive folders (`archive/YYYY-MM-DD-<name>/`) are exactly
   OpenSpec's. The real CLI can still read, validate and archive a seeded project.

3. **MERGE follows the CLI's archive algorithm**, taken from `src/core/specs-apply.ts`:
   operations applied in the order RENAMED → REMOVED → MODIFIED → ADDED; renamed and
   modified blocks stay in place; added blocks are appended; a new capability gets
   `# <path> Specification` / `## Purpose` (the delta's, or the `TBD - created by archiving
   change …` placeholder) / `## Requirements`; a MODIFIED block that drops an existing
   scenario is refused; all files are planned before any is written. Tested: for a
   rename + modify + add change and a new-capability change, the steps as written produce
   the same main specs as `openspec archive` 2.2.0.

4. **VALIDATE is split between a script and reading.** `preflight.sh` does the
   structural rules deterministically (sections, `#### Scenario:` level, SHALL/MUST, at
   least one scenario, RENAMED pairing, REMOVED Reason/Migration, duplicate names, targets
   that must or mustn't exist in the main spec, dropped scenarios, task line format,
   proposal Why/What Changes). The rest is read by Claude from the rules in `CLAUDE.md`.
   Tested against `openspec validate --strict` and `openspec archive` on two valid and
   eight broken changes: preflight passed both valid ones and failed all eight. It is
   stricter than `openspec validate` in two places, both of which upstream's archive also
   rejects or its schema requires: REMOVED without Reason/Migration, and MODIFIED naming a
   requirement that doesn't exist.

5. **Only the `spec-driven` schema.** Custom schemas, stores (`--store`), worksets,
   lifecycle actions and the Copilot integration are CLI features and are not carried
   over.

6. **Cloud-session rules in `CLAUDE.md`.** Current branch only; name the change in every
   request; plan and apply in separate sessions; a *Shared artifacts* table (main specs
   change only through MERGE, one session at a time, on the integration branch); one SDD
   kit per project.

7. **House principles are config, not a constitution.** OpenSpec has no constitution file.
   The principles go in `openspec/config.yaml`, which INSTRUCTIONS applies to every
   artifact. `CLAUDE.md`'s hard gates and `preflight.sh` both flag an unfilled config.

8. **`skillsScope: project`** stays in `openspec/config.yaml`. The seed doesn't need it,
   but if someone does run the upstream CLI in the project, it stops `openspec update`
   from moving skills machine-wide.

## Trade-offs to know about

- MERGE and the non-structural VALIDATE rules are done by Claude following written steps,
  not by tested code. `preflight.sh` catches the structural mistakes before and after, and
  everything lands as a reviewable git diff, but review archive commits.
- Upstream improvements don't arrive automatically; see "Upgrading" in the seed's
  `INSTALL.md`. Upstream released 2.0, 2.1 and 2.2 within two weeks; most of that churn
  was CLI and installer work that this seed doesn't carry.

## Upgrading

See the seed's `INSTALL.md` ("Upgrading to a newer OpenSpec release"): fetch the new
release's schema, templates and skills into `upstream/<new>/`, diff against
`upstream/2.2.0/`, carry the methodology changes into `artifacts/`, the operations, the
skills and `preflight.sh`, then drop the old baseline.
