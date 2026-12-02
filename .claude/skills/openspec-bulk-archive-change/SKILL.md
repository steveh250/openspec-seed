---
name: openspec-bulk-archive-change
description: Archive multiple completed OpenSpec changes at once. Use when archiving several parallel changes. Also use for a plural archive request - "openspec bulk-archive", "opsx bulk-archive", "openspec archive all", or "openspec archive these changes".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Archive several finished changes in one session, one after another.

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

1. **Choose the changes.** Show LIST with each change's task progress and ask which to
   archive (offer the `complete` ones as the default selection). Never assume "all".
2. **Check the branch** as openspec-archive-change does: integration branch, one session at
   a time, pulled first.
3. **Pre-flight every selected change**: STATUS, unticked tasks, VALIDATE. Report a table:
   change → artifacts ok?, tasks N/M, validate errors/warnings, capabilities touched.
4. **Find overlaps**: changes whose deltas touch the same capability. Order them oldest
   first (`created:` in `.openspec.yaml`), so later deltas apply on top of earlier ones,
   and warn that a later MODIFIED must contain the earlier one's result (or it will undo
   it). If two changes MODIFY the same requirement, stop and ask how to reconcile.
5. **Confirm** the list, the order, and any change with unticked tasks or warnings.
6. **Archive each change in order** with ARCHIVE (skipping its per-change questions already
   answered in step 5). If one fails, stop: report what was archived and what wasn't;
   earlier archives stay done.
7. **Commit** after each change, e.g. `openspec: archive <name>`.

**Output**: a table of each change → archived to / skipped / failed (with why), and the
specs each one merged into.

**Guardrails**
- Never MERGE a change with a VALIDATE error.
- Stop at the first failure; don't skip ahead past a failed change that later ones depend on.
