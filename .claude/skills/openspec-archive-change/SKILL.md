---
name: openspec-archive-change
description: Archive a completed OpenSpec change. Use when the user wants to finalize and archive a change after implementation is complete. Also use when the user says "openspec archive" or "opsx archive".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Archive a finished change: merge its delta specs into the main specs and move it to
`openspec/changes/archive/`.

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

1. **Select the change.** Never guess for an archive: if none was named or named earlier,
   show LIST and ask, even when only one exists.
2. **Check the branch.** Archive runs on the integration branch named in `CLAUDE.md`'s
   branch model, one session at a time (see *Shared artifacts*). If the current branch
   isn't it, say so and ask before going on. Pull first so the main specs are current.
3. **Perform ARCHIVE** exactly as defined in `CLAUDE.md`. It covers: missing artifacts and
   unticked tasks (ask before continuing), VALIDATE (stop on errors), MERGE into
   `openspec/specs/` (all or nothing), and the move to
   `openspec/changes/archive/<YYYY-MM-DD>-<name>/`.
   - Before MERGE, show the user what it will do per spec (`+added ~modified -removed
     →renamed`, and any new spec) and ask for confirmation.
   - If MERGE would retire a capability (no requirements left), ask before deleting it.
4. **Commit** the merged specs and the moved change together on the current branch, e.g.
   `openspec: archive <name>`.

**Output**: the archive location; per spec, what was merged; any new spec left with the
`TBD` Purpose (ask the user for one-line purposes and edit those main specs); warnings
that were accepted.

**Guardrails**
- Never MERGE or move with a VALIDATE error outstanding.
- Never edit main-spec requirements by hand to "make it fit": fix the delta and re-run.
- Follow `operations.archive.guidance` from `openspec/config.yaml` when present.
