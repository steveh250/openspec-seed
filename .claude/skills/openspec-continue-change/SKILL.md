---
name: openspec-continue-change
description: Continue working on an OpenSpec change by creating the next artifact. Use when the user wants to progress their change, create the next artifact, or continue their workflow. Also use when the user says "openspec continue" or "opsx continue".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Continue a change by writing its next artifact: exactly one per invocation.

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
2. **Run STATUS.**
3. **Act on it:**
   - **First, finish a partly written `specs`.** `specs` counts as done once any spec file
     exists, so an interrupted run can leave some capabilities without a file. Compare the
     capabilities the proposal lists with the files under `specs/`; if any are missing,
     write only the missing ones (following INSTRUCTIONS for `specs`), then stop.
   - **Planning complete** (proposal, specs or skipped, tasks): say so, show the status,
     and suggest: "Planning is complete! The plan is ready for review. When you're ready,
     ask me to apply it." STOP.
   - **An artifact is ready**: take the first ready one in the order proposal, specs,
     design, tasks. Follow INSTRUCTIONS for it and write it. If it is `design` and its
     instruction says it isn't needed, tell the user and offer to go straight to `tasks`
     instead. Show what was created and what it unlocks. STOP after ONE artifact.
   - **Nothing ready** (shouldn't happen): show STATUS and suggest checking the change.
4. **Show progress** after writing: STATUS, "N/4 artifacts", and what's next.

**Guardrails**
- One artifact per invocation.
- Re-read dependency artifacts from disk before writing.
- Never edit project code.
- `context` and `rules` are constraints for you; never copy them into a file.
