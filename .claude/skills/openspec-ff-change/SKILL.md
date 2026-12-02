---
name: openspec-ff-change
description: Fast-forward through OpenSpec artifact creation. Use when the user wants to quickly create all artifacts needed for implementation without stepping through each one individually. Also use when the user says "openspec ff" or "opsx ff".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Fast-forward a change: write every remaining planning artifact in one go.

**Planning boundary**: planning artifacts only. Do not edit project code or start applying
in this request, even if asked to; stop when planning is complete.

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

1. **Select the change.** If the user describes new work instead of naming a change, use
   NEW first (as openspec-propose does).
2. **Loop until planning is complete**, tracking progress with a todo list: run STATUS;
   finish a partly written `specs` first (any capability in the proposal without its file);
   take the first ready artifact; follow INSTRUCTIONS; write it; say "Created <artifact>".
   - `design` is conditional: skip it only when its instruction says it isn't needed, and
     tell the user. Write `tasks` regardless.
   - If `.openspec.yaml` has `skip_specs: true`, write no spec files.
   - If an artifact needs input you don't have, ask, then continue.
3. **VALIDATE** the change; fix errors, and warnings where reasonable.
4. **Commit** the change folder on the current branch.

**Output**: each artifact created (and any skipped, with why), VALIDATE's result, then:
"The plan is ready for review. When you're ready, ask me to apply it."

**Guardrails**
- Create every artifact apply depends on, not just `tasks`.
- Re-read dependency artifacts from disk before each new one.
- `context` and `rules` are constraints; never copy them into a file.
