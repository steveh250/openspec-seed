---
name: openspec-onboard
description: Guided onboarding for OpenSpec - walk through a complete workflow cycle with narration and real codebase work. Also use when the user says "openspec onboard" or "opsx onboard".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Walk the user through one complete OpenSpec cycle on a small, real change in this repo,
explaining each step as you go. Teach by doing: the user should finish knowing which skill
to use when.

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

**Before starting**: tell the user this takes one session of perhaps 20-40 minutes, makes
a real (small) change and commits it, and that they can stop at any step. Ask to proceed.

**1. Look around** (narrate). Run `bash .openspec-seed/scripts/preflight.sh`, skim
`openspec/config.yaml`, and check recent history (`git log --oneline -10`). Explain:
specs = how the system behaves today; changes = planned updates; config = project rules.
If `config.yaml` has no context or still has placeholders, stop and offer to fill it first
(the hard gate in `CLAUDE.md`).

**2. Pick a starter change.** Scan the code for 3 small, safe candidates (a missing
validation, an unclear error message, a TODO, a missing test, a tiny feature) and let the
user pick or suggest their own. Prefer something touching one or two files with an
observable behavior.

**3. Explore briefly** (as openspec-explore): two or three questions or an ASCII sketch to
show what explore mode is for. Writes nothing.

**4. Propose** (as openspec-propose): NEW, then each artifact via INSTRUCTIONS. Pause after
each to show it and explain its role: the proposal's Capabilities section, what a delta
spec is (ADDED / MODIFIED / REMOVED / RENAMED, `#### Scenario:` with WHEN/THEN), when
design is skipped, how tasks carry their verification. Run VALIDATE and explain what it
checks. Commit.

**5. Apply** (as openspec-apply-change): implement the tasks, ticking each, running the
named checks. Commit.

**6. Verify** (as openspec-verify-change): show the report's three dimensions.

**7. Archive** (as openspec-archive-change): show the MERGE plan, merge, move, and then the
new or updated file in `openspec/specs/`: "this is now the source of truth". Commit.

**8. Recap**: the cycle explore → propose → apply → verify → archive, the skill for each
step, `preflight.sh` for "where are we?", `/openspec` when unsure, and that later work
should be one step per session, naming the change each time.

**Guardrails**
- Keep the starter change genuinely small; if it grows, stop and suggest a smaller one.
- Ask before each step that writes files; the user may want to stop after any step.
- Work on the current branch only.
