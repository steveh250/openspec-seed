# .openspec-seed: provenance, pin and upgrades

This folder, `.claude/hooks/ensure-openspec.mjs`, `.claude/settings.json`,
`.claude/skills/openspec*/`, `.agents/skills/` and `openspec/` install
[OpenSpec](https://github.com/Fission-AI/OpenSpec) as project-local Claude Code skills that
work in Claude Code cloud sessions and in local Claude Code on Windows, macOS and Linux.
They were deployed from the portable **openspec-seed** (see the seed's `INSTALL.md`).

## Pin

- Upstream: `Fission-AI/OpenSpec`, npm package `@fission-ai/openspec`
- Version: **2.2.0** (released 2026-11-24), recorded in `seed.json` with the Node minimum
  (22.20.0) and the workflow list.
- Workflows: all 12 (`propose explore new continue apply update ff sync archive
  bulk-archive verify onboard`) plus the `openspec` router: OpenSpec's "custom" profile with
  everything selected, rather than its 6-workflow "core" default. Trim the list in
  `seed.json` and run `refresh-skills.mjs` to install fewer.

## Generated, unmodified

- `.claude/skills/openspec*/` and `.agents/skills/openspec*/`: exactly what
  `openspec init --scope project --tools claude` writes for the workflows above, at the pinned
  version. `refresh-skills.mjs` regenerates them; nothing in them is edited by hand.
- `.agents/skills/.openspec-target`: OpenSpec's record of the tools set up in this
  project (`claude`).
- `openspec/specs/.gitkeep`, `openspec/changes/archive/.gitkeep`: the empty project layout
  `openspec init` creates.

## Authored for the seed

- `openspec/config.yaml`: `openspec init`'s template plus `skillsScope: project` and a
  pointer to the config sample.
- `config-sample.yaml`: the house principles from the spec-kit seed's
  `constitution-sample.md`, condensed into OpenSpec's `context` / `rules` / `operations`.
  Validated against OpenSpec 2.2.0 (`openspec instructions` returns the context and rules).
- `.claude/hooks/ensure-openspec.mjs` + `.claude/settings.json`: the SessionStart hook,
  env and allow-rule (see deviations 2 and 3).
- `scripts/doctor.mjs`, `scripts/refresh-skills.mjs`, `scripts/lib.mjs`: Node-only, so
  they run unchanged on Windows.
- `.gitattributes`, `CLAUDE.snippet.md`, `USAGE.md`.

## How the seed differs from a plain `openspec init` (and why)

1. **Skills are plain files, not symlinks.** OpenSpec 2.x writes the skills once to
   `.agents/skills/` and links each one into `.claude/skills/`. A committed symlink checks
   out on Windows as a small text file unless `core.symlinks` and Developer Mode are both
   on, and Claude Code then can't load the skill. The seed commits real copies in both
   places. OpenSpec itself falls back to copies where links can't be made, and
   `openspec update` accepts them as up to date (tested with 2.2.0).

2. **The CLI is installed by a hook, not assumed.** OpenSpec's skills call the `openspec`
   CLI for every step (`instructions`, `status`, `new change`, `archive`, …). A cloud
   container starts without it, so a SessionStart hook installs the pinned version when it's
   missing. In cloud sessions it also replaces a different version; locally it never
   replaces an existing install (other projects may rely on it) and only reports the
   mismatch. `OPENSPEC_SEED_AUTO_INSTALL=0` turns local installs off. The hook is Node, so the
   same file runs in a Linux container and on Windows.

3. **Skills stay project-scoped, always.** OpenSpec 2.1 made machine-wide skills the
   default and `openspec update` may offer to switch. Machine-wide skills would appear in
   every project on the machine, including spec-kit ones. The seed pins the project scope
   three ways: `skillsScope: project` in `openspec/config.yaml` (which `openspec init
   --scope project` does *not* write by itself in 2.2.0), `OPENSPEC_SKILLS_SCOPE=project` in
   `.claude/settings.json`, and a CLAUDE.md rule not to run `openspec init` / `update` /
   `config profile` in sessions.

4. **Upgrades are hermetic.** `refresh-skills.mjs` runs the pinned release's own `init` in
   a throwaway folder under a throwaway HOME, then copies only `openspec*` skill folders in.
   Your real OpenSpec config, global skills and known-projects list are never read or
   written, and the workflow list comes from `seed.json`, not from whatever profile the
   machine happens to have.

5. **Telemetry and update checks are off** (`OPENSPEC_TELEMETRY=0`,
   `OPENSPEC_NO_UPDATE_CHECK=1`). The version is pinned on purpose, and the cloud
   container's network shouldn't be spent on analytics. Remove the two keys from
   `.claude/settings.json` to turn them back on.

6. **Cloud-session rules live in `CLAUDE.md`, not in the skills.** Unlike spec-kit,
   OpenSpec's skills never create branches and already stop after planning, so they need no
   edits. The seed's `CLAUDE.snippet.md` adds what they don't cover: current-branch-only,
   name the change in every request, plan and apply in separate sessions, a *Shared
   artifacts* table (main specs change only through archive, one session at a time), and
   "one SDD kit per project".

7. **House principles are config, not a constitution.** OpenSpec has no constitution file.
   The principles go in `openspec/config.yaml`, where OpenSpec injects them into every
   artifact's instructions. There is no hard gate in the skills, so the doctor and
   `CLAUDE.md` both flag an unfilled config.

## Upgrading

See the seed's `INSTALL.md` ("Upgrading OpenSpec in the seed", "Upgrading a project that
was seeded earlier"). In short:

```bash
node .openspec-seed/scripts/refresh-skills.mjs --dry-run --version X.Y.Z   # preview
node .openspec-seed/scripts/refresh-skills.mjs --version X.Y.Z             # apply, re-pin
node .openspec-seed/scripts/doctor.mjs
```

After an upgrade, re-check deviation 3: confirm `openspec init --scope project` and
`openspec update` still honour `skillsScope: project` and `OPENSPEC_SKILLS_SCOPE`, and that
`openspec update` still accepts plain-file copies.
