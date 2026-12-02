---
name: openspec-update-change
description: Update an OpenSpec change by revising its existing planning artifacts and keeping them coherent with one another. Use when the user wants to revise a change's plan, fold new decisions into it, or reconcile its artifacts after an edit. Also use when the user says "openspec update change" or "opsx update". Never edits code.
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Revise a change's existing planning artifacts and keep them coherent with each other.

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

1. **Select the change.** When asking, offer the 3-4 most recently modified changes with
   their progress and mark the most recent "(Recommended)".
2. **Run STATUS** to see which artifacts exist. Only existing files are edited here.
3. **Understand the request.** A specific revision ("the design now uses X") is the
   starting edit. A bare "update" / "make this coherent" is a coherence review: check the
   artifacts against each other for contradictions, gaps and duplication.
4. **Read and reconcile.** Read every existing artifact of the change. Draft the requested
   edit in the conversation (not in files), then check every other artifact against it in
   any direction: proposal ↔ specs ↔ design ↔ tasks. Note everything now inconsistent,
   missing or contradictory. If a capability listed in the proposal lacks its spec file,
   propose creating it (following INSTRUCTIONS for `specs`). If the change is already
   coherent, say so and propose nothing.
5. **Confirm and apply, one artifact at a time.** Show each proposed revision and why, and
   write it only after the user confirms. Leave a rejected revision unwritten. For a
   substantial rewrite, follow INSTRUCTIONS for that artifact first.
6. **VALIDATE** the change after the edits and report the result.
7. **Point to the next step (guidance only; never act on it):** a missing artifact → the
   skill that writes it (openspec-continue-change); tasks already ticked → name the tasks
   whose code may no longer match the revised plan; everything done → openspec-archive-change.

**Output**: artifacts revised (and revisions rejected), files created, artifacts still
missing, where the change stands and the recommended next skill.

**Guardrails**
- Planning artifacts only: NEVER edit implementation code. If the new plan implies code
  changes, stop after revising the plan and list them.
- Don't write missing artifacts here beyond a missing spec file the user confirmed; leave
  the rest to openspec-continue-change.
- Confirm every edit with the user before writing.
- If the request changes the change's *intent* rather than refining it, suggest a new
  change with a distinct name instead.
