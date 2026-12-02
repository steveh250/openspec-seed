---
name: openspec-sync-specs
description: Sync delta specs from an OpenSpec change to main specs. Use when the user wants to update main specs with changes from a delta spec, without archiving the change. Also use when the user says "openspec sync" or "opsx sync".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Merge a change's delta specs into the main specs without archiving the change. Rarely
needed: archiving does the same merge. Use it when other work must build on the new specs
before this change is archived.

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

1. **Select the change.** If `.openspec.yaml` has `skip_specs: true` or there are no delta
   specs, say there's nothing to sync and stop.
2. **Check the branch** as openspec-archive-change does: integration branch, one session at
   a time, pulled first.
3. **VALIDATE** the change; stop on errors.
4. **Show the plan** per spec (`+added ~modified -removed →renamed`, new specs) and ask to
   confirm.
5. **Perform MERGE.** It is all or nothing.
6. **Commit** the main specs, e.g. `openspec: sync specs from <name>`.

**Output**: per spec, what changed; any new spec with the `TBD` Purpose.

**Note for later archive:** ARCHIVE re-runs MERGE. Already-applied ADDED blocks are
skipped when identical, REMOVED blocks already gone are noted, and MODIFIED / RENAMED
re-apply cleanly only if the main spec wasn't changed since. If the delta is edited after
syncing, sync again before archiving.

**Guardrails**
- Never edit main-spec requirements by hand.
- Leave the change folder where it is.
