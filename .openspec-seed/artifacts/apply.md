# Step: apply

- **Requires:** tasks
- **Tracks:** `openspec/changes/<name>/tasks.md`
- **Context files to read first:** `proposal.md`, every delta spec under `specs/`,
  `design.md` (if present), `tasks.md`, and `openspec/config.yaml` (`context`, `rules`,
  `operations.apply.guidance`).

## Instruction

Read context files, work through pending tasks, mark complete as you go. Pause if you hit
blockers or need clarification.

- Work through unchecked tasks in order. Tick each one (`- [ ]` → `- [x]`) as soon as it is
  done and its verification (named in the task) passes, not in a batch at the end.
- Keep code changes minimal and scoped to the task.
- If implementation reveals that the specs or design are wrong or incomplete, stop and
  suggest updating the artifacts (the openspec-update-change skill) before continuing: the
  specs change before the code.
- Follow `operations.apply.guidance` from `openspec/config.yaml` when present.
