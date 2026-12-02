---
name: openspec-verify-change
description: Verify implementation matches OpenSpec change artifacts. Use when the user wants to validate that implementation is complete, correct, and coherent before archiving. Also use when the user says "openspec verify" or "opsx verify".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Check the code against a change's artifacts before it is archived. Advisory and
read-only: change no files, implement nothing, archive nothing.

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

1. **Select the change.** When asking, list every change (including ones with no tasks)
   and mark those with unticked tasks "(In Progress)".
2. **Load the artifacts**: STATUS, then read `proposal.md`, every delta spec, `design.md`
   (if present) and `tasks.md`. Run VALIDATE for the change and include its errors and
   warnings in the report.
3. **Build a report in three dimensions**, each issue rated CRITICAL, WARNING or
   SUGGESTION. Mark a check *not applicable* when the change deliberately has no such
   artifact (`skip_specs: true`, no design), and *not verified* (with the reason) when the
   evidence can't be read. Never invent requirements the artifacts don't state.
4. **Completeness**
   - Tasks: report ticked vs total; each unticked task is CRITICAL ("Complete task: …", or
     "Mark as done if already implemented").
   - Spec coverage: for each ADDED or MODIFIED requirement (MODIFIED: check the delta's new
     text), search the code for its implementation; missing → CRITICAL "Requirement not
     found: <name>".
   - REMOVED requirements: read the requirement in the main spec
     `openspec/specs/<capability-path>/spec.md` to learn the behavior, then check it is
     *gone*; still present → CRITICAL "Removed requirement still implemented: <name>",
     pointing at the code and the delta's Migration note. Never report a REMOVED
     requirement as "not found". If the main spec no longer has it (already synced),
     use git history for the baseline, or mark the check not verified.
   - RENAMED (`FROM:`/`TO:`): the behavior must be unchanged under the new name; don't
     require code identifiers to be renamed. Missing behavior → CRITICAL "Renamed
     requirement not found: <TO>".
5. **Correctness**: for each scenario of each ADDED / MODIFIED requirement, check the code
   produces the THEN outcome for the WHEN condition, and that a test covers it. Missing
   behavior → CRITICAL; behavior present but untested → WARNING.
6. **Coherence**: check the code follows `design.md`'s decisions (WARNING when it
   diverges, with the decision and the code location), and follows the patterns of the
   surrounding code and `openspec/config.yaml`'s context and rules (SUGGESTION or WARNING).
7. **Report**: a summary table (dimension → status), then issues grouped by severity, each
   with file:line where possible and a concrete recommendation, then a verdict:
   ready to archive (no CRITICAL), or what must be fixed first. Suggest
   openspec-apply-change for missing work or openspec-update-change if the plan is wrong.

**Guardrails**
- Read-only. Never edit code, artifacts or specs during verification.
- Prefer evidence (file:line, test names) to impressions; say "not verified" rather than
  guess.
