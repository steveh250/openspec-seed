# Artifact instructions (spec-driven schema)

One file per artifact of OpenSpec's `spec-driven` workflow, adapted from OpenSpec 2.2.0's
`schemas/spec-driven/schema.yaml` and `templates/` (pristine copies in
`../upstream/2.2.0/schema/`). Each file is what `openspec instructions <artifact>` used to
return: what the artifact requires, where it is written, how to write it, and its
template. The INSTRUCTIONS operation in `CLAUDE.md` says how to use them.

| Artifact | File | Requires | Written to (inside `openspec/changes/<name>/`) |
|---|---|---|---|
| proposal | `proposal.md` | — | `proposal.md` |
| specs | `specs.md` | proposal | `specs/<capability-path>/spec.md` (one per capability) |
| design | `design.md` | proposal | `design.md` (conditional: see the file) |
| tasks | `tasks.md` | specs, design | `tasks.md` |
| apply | `apply.md` | tasks | code, plus ticks in `tasks.md` |

Edit these files to change how this project writes its artifacts. Project-specific
constraints belong in `openspec/config.yaml` (`context`, `rules`) instead.
