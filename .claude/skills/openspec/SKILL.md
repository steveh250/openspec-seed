---
name: openspec
description: The starting point for anything OpenSpec. Use when the user asks for OpenSpec work without naming a skill, is unsure how to do something in OpenSpec, asks where a change stands or what to do next, or asks for several OpenSpec steps at once. Also use when the user says "openspec" and no more specific OpenSpec skill fits.
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

OpenSpec helps people and coding agents agree on what software should do, and keeps that
agreement true as the code changes. Each change is planned as an update to the specs,
reviewed before code is written, and merged into them once it is built.

You are the starting point for anything OpenSpec in this project. Work out what the user
needs, then answer their question, hand the request to the skill that does it, or run
several skills in order.

**No CLI.** This project runs OpenSpec without the `openspec` CLI. Words in capitals (LIST,
STATUS, NEW, INSTRUCTIONS, VALIDATE, MERGE, ARCHIVE) are the operations defined in
`CLAUDE.md` under *OpenSpec operations* (if `CLAUDE.md` lacks that section, read it from
`CLAUDE.snippet.md`). Read that section before the first step and follow it exactly. Never
install or run the `openspec` CLI.

**Project check.** If `openspec/` does not exist at the repo root, the project isn't set up
for OpenSpec. If you chose this skill yourself (the user didn't name OpenSpec or this
skill), set OpenSpec aside and handle the request normally. If the user asked for OpenSpec,
stop and say the project needs the openspec-seed installed; create nothing.

**Selecting the change** (when this skill works on one): use the name the user gave; else
the change named earlier in this conversation; else, if LIST shows exactly one change, that
one; otherwise show LIST's changes (name, task progress) and ask. Announce "Using change:
<name>" and how to pick another.

**How OpenSpec fits together**

- `openspec/specs/` says how the system behaves today.
- `openspec/changes/<name>/` holds one planned change: its proposal, spec updates (deltas),
  design and tasks.
- A change usually goes: explore (optional), propose, apply, verify (optional), archive.
  Archiving merges the deltas into the specs and moves the change to
  `openspec/changes/archive/`.
- `openspec/config.yaml` holds the project's context and rules for every artifact.
- `.openspec-seed/artifacts/` says how each artifact is written; `CLAUDE.md` holds the
  operations that replace the CLI; `.openspec-seed/USAGE.md` is the guide for people.

**Where things stand / what next**: run `bash .openspec-seed/scripts/preflight.sh` (or
LIST, then STATUS for a change). Say where things stand in a sentence or two, name the next
step and its skill, and offer to do it. Don't start until the user says so.

**How do I …?** Answer from `.openspec-seed/USAGE.md` and `CLAUDE.md`.

**Pick the skill**

| The user wants to | Use |
|---|---|
| think an idea or problem through before deciding what to build | `openspec-explore` |
| describe what to build and get the whole plan: proposal, specs, design, tasks | `openspec-propose` |
| start a change and write its plan one artifact at a time | `openspec-new-change` |
| write the next artifact of a change | `openspec-continue-change` |
| write every remaining artifact of a change at once | `openspec-ff-change` |
| revise the plan of an existing change | `openspec-update-change` |
| implement the tasks of a change | `openspec-apply-change` |
| check the code against a change before archiving it | `openspec-verify-change` |
| update the main specs from a change and keep the change open | `openspec-sync-specs` |
| finish a change and archive it | `openspec-archive-change` |
| archive several finished changes at once | `openspec-bulk-archive-change` |
| take a guided first run through OpenSpec | `openspec-onboard` |

- If the request could mean more than one row, ask which, naming the choices.

**Several steps at once** ("implement this change, then archive it"): run the skills in
order, one at a time, finishing each before the next. Respect planning boundaries: a
planning skill never starts implementation in the same request. Stop if a skill needs user
input, and say what remains.
