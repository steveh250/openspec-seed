---
name: openspec-new-change
description: Start a new OpenSpec change using the experimental artifact workflow. Use when the user wants to create a new feature, fix, or modification with a structured step-by-step approach. Also use when the user says "openspec new change" or "opsx new".
license: MIT
metadata:
  adapted-from: "OpenSpec 2.2.0 (MIT, FISSION AI INC); see .openspec-seed/README.md"
---

Start a new change and show the first artifact's instructions, without writing it.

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

1. **If no clear input is given, ask** (open-ended): "What change do you want to work on?
   Describe what you want to build or fix." Derive a kebab-case, verb-led name
   ("add user authentication" → `add-user-auth`). Do not proceed without understanding what
   the user wants to build.
2. **Create the change** with NEW. If the name is not kebab-case, ask for a valid one. If a
   change with that name exists, suggest continuing it (openspec-continue-change) instead.
3. **Show STATUS**: `proposal` is ready; `specs` and `design` wait on it; `tasks` waits on
   them.
4. **Show the first artifact's instructions**: summarize the instruction and show the
   template from `.openspec-seed/artifacts/proposal.md`, and mention any `context` /
   `rules.proposal` from `openspec/config.yaml` that will apply.
5. **STOP** and wait for the user's direction.

**Output**: change name and location; the artifact sequence (proposal → specs, design →
tasks); status 0/4; the proposal template; then: "Ready to create the first artifact? Just
describe what this change is about and I'll draft it, or ask me to continue."

**Guardrails**
- Do NOT create any artifact yet: only `.openspec.yaml` exists after this skill.
- Commit nothing until the first artifact exists, unless the user asks.
