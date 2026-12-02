---
name: openspec-apply-change
description: Implement tasks from an OpenSpec change. Use when the user wants to start implementing, continue implementation, or work through tasks. Also use when the user says "openspec apply", "opsx apply", or "openspec implement".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Implement a change's tasks, ticking each one off as it is done.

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

1. **Select the change.**
2. **Check it can be applied** with STATUS. If `tasks.md` doesn't exist, the plan isn't
   ready: show which artifacts are missing and suggest openspec-continue-change or
   openspec-ff-change. Do not start implementing. If every task is already ticked, say so
   and suggest openspec-verify-change, then openspec-archive-change.
3. **Load context** with INSTRUCTIONS for `apply`: read `.openspec-seed/artifacts/apply.md`,
   then `proposal.md`, every delta spec, `design.md` (if present), `tasks.md`, and
   `openspec/config.yaml` (`context`, `rules`, `operations.apply.guidance`). Treat
   `context` as required input and `operations.apply.guidance` as advice to follow where it
   fits; neither is evidence that a task is done, and neither overrides the user.
4. **Show progress**: "N/M tasks complete" and the remaining tasks.
5. **Implement tasks in order, until done or blocked.** For each unchecked task:
   - Say which task you're on.
   - Make the code change, keeping it minimal and focused.
   - Run the verification the task names (test, command, observable result).
   - Re-read the task's line in `tasks.md` to make sure it still says what you
     implemented, then tick it: `- [ ]` → `- [x]`.
   - Commit at sensible points, on the current branch only.
6. **Pause** (and report) when: a task is unclear; implementation shows the design or
   specs are wrong (suggest openspec-update-change; specs change before code); a task
   needs work beyond the specs and tasks, or you're tempted to drop, narrow, defer or carve
   exceptions out of specified behavior to make it fit (surface it and ask); an error or
   blocker occurs; or the user interrupts.
7. **On completion or pause, show status**: tasks completed this session, overall "N/M",
   and either "All tracked tasks are complete. Review or verify the change
   (openspec-verify-change), then ask to archive it." or why you paused, with options.

**Guardrails**
- Read the context files before starting.
- Tick a task only when it is done and verified; tick it immediately, not in a batch.
- Never change the specs to match code you've written: change them first, with the user.
- Copy no `context` or guidance text into code or artifacts.
