# Artifact: proposal

- **Requires:** nothing
- **Output:** `openspec/changes/<name>/proposal.md`

## Instruction

Create the proposal document that establishes WHY this change is needed.

Sections:
- **Why**: 1-2 sentences on the problem or opportunity. What problem does this solve? Why now?
  (VALIDATE requires 50 to 1000 characters.)
- **What Changes**: Bullet list of changes. Be specific about new capabilities, modifications,
  or removals. Mark breaking changes with **BREAKING**.
- **Capabilities**: Identify which specs will be created or modified:
  - **New Capabilities**: List capabilities being introduced. Each becomes a new
    `specs/<capability-path>/spec.md`. Name each capability for a durable system behavior
    (for example, `user-auth`), not the work in this change (for example,
    `add-login-endpoint`). Choose a cohesive boundary that can own related requirements as
    the system evolves; avoid broad catch-all capabilities. Use kebab-case for path segments
    you introduce (e.g., `user-auth` or `identity/user-auth`) and follow the project's
    existing spec organization.
  - **Modified Capabilities**: List existing capabilities whose REQUIREMENTS are changing.
    Only include if spec-level behavior changes (not just implementation details). Each
    needs a delta spec file. Use the exact existing path under `openspec/specs/`. Leave
    empty if no requirement changes.
- **Impact**: Affected code, APIs, dependencies, or systems.

IMPORTANT: The Capabilities section is critical. It creates the contract between proposal
and specs phases. Research existing specs before filling this in: run the LIST operation
with specs for the project's capability inventory, then read the `## Purpose` and the
`### Requirement:` headers of any that look related. Reuse an existing capability's exact
path instead of introducing a near-duplicate name. That skim is only an overview: before
deciding what is already covered or what should change, read each relevant spec in full,
including scenarios. Each capability listed here will need a corresponding spec file.

Every change must either declare at least one capability (new or modified) or explicitly
opt out of specs: VALIDATE rejects a change with zero deltas unless the change's
`.openspec.yaml` sets `skip_specs: true`. Use `skip_specs: true` only when no spec-level
behavior changes (pure refactor, tooling, docs). Specs describe behavior, so if behavior
does not change, no spec should change either. Do not invent a requirement just to
satisfy validation.

Keep it concise (1-2 pages). Focus on the "why" not the "how": implementation details
belong in design.md.

This is the foundation: specs, design, and tasks all build on this.

## Template

```markdown
# Proposal

## Why

<!-- Explain the motivation for this change. What problem does this solve? Why now? -->

## What Changes

<!-- Describe what will change. Be specific about new capabilities, modifications, or removals. -->

## Capabilities

### New Capabilities
<!-- Capabilities being introduced. Name each capability for a cohesive system
     behavior that can own related requirements as the system evolves. Do not name
     implementation tasks or proposal sections. Avoid broad catch-all names. Use
     kebab-case for path segments you introduce (e.g., user-auth or identity/user-auth)
     that follow the project's existing spec organization. Each creates
     specs/<capability-path>/spec.md. -->
- `<capability-path>`: <brief description of what this capability covers>

### Modified Capabilities
<!-- Existing capabilities whose REQUIREMENTS are changing (not just implementation).
     Only list here if spec-level behavior changes. Each needs a delta spec file.
     Use the exact existing path under openspec/specs/. Leave empty if no requirement
     changes. A change with no capabilities at all (pure refactor, tooling, docs)
     must set `skip_specs: true` in its .openspec.yaml - VALIDATE rejects a
     zero-delta change without that marker. Do not invent a requirement just to
     satisfy validation. -->
- `<existing-capability-path>`: <what requirement is changing>

## Impact

<!-- Affected code, APIs, dependencies, systems -->
```
