---
name: openspec-propose
description: Propose a new OpenSpec change with all artifacts generated in one step. Use when the user wants to quickly describe what they want to build and get a complete proposal with design, specs, and tasks ready for implementation. Also use when the user says "openspec propose" or "opsx propose".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Propose a new change: create the change and write all its planning artifacts in one step.

**Planning boundary**: This workflow creates planning artifacts only. The request that
triggered it authorizes planning only, even if it asks to build or fix something. Do not
edit project code. After the planning artifacts are complete, stop and wait for a new
request before starting the apply workflow.

The artifacts (spec-driven schema): `proposal.md` (what & why), delta specs
`specs/<capability-path>/spec.md` (what the system must do), `design.md` (how; conditional),
`tasks.md` (implementation steps).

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

**Steps**

1. **Understand the request.** If no clear input is given, ask: "What change do you want to
   work on? Describe what you want to build or fix." Derive a kebab-case, verb-led name
   ("add user authentication" → `add-user-auth`). Do not proceed without understanding
   what the user wants. Ask before creating anything about ambiguity that would materially
   affect scope, observable behavior, compatibility, or acceptance criteria; for minor
   details make a reasonable assumption and record it in the artifacts.
2. **Check the project context.** Read `openspec/config.yaml`. If it has no `context` or
   still has `[ALL_CAPS]` / `<FILL IN>` placeholders, stop: the hard gate in `CLAUDE.md`
   requires a filled config first. Offer to fill it.
3. **Create the change** with NEW. If a change with that name exists, ask whether to
   continue it (then use openspec-continue-change) or pick another name.
4. **Write every planning artifact, in dependency order.** Track progress with a todo list.
   Loop: run STATUS; take the first *ready* artifact; follow INSTRUCTIONS for it; write it;
   say "Created <artifact>"; repeat.
   - `specs` is written one file per capability listed in the proposal; follow its
     instruction to write them one at a time.
   - `design` is conditional: skip it only when its instruction says it isn't needed; tell
     the user, and don't reconsider it. `tasks` is then still written.
   - If `.openspec.yaml` has `skip_specs: true`, write no spec files.
   - Stop when proposal, specs (or skipped), design (or deliberately skipped) and tasks all
     exist.
5. **Check the result** with VALIDATE for the change. Fix any error in the artifacts; fix
   warnings where reasonable.
6. **Commit** the change folder on the current branch.

**Output**: the change name and location; each artifact created with a one-line summary,
plus any skipped and why; VALIDATE's result; then: "The plan is ready for review. When
you're ready, ask me to apply it (openspec-apply-change <name>)."

**Guardrails**
- Planning only: never edit project code or start applying in this request.
- Create every artifact the apply step transitively depends on, not just `tasks`.
- Always re-read dependency artifacts from disk before writing the next one.
- `context` and `rules` from `config.yaml` are constraints for you; never copy them into a
  file.
