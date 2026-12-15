---
name: request-workstream-router
description: "Route multi-deliverable requests safely into sequential steps or parallel isolated workers. Prevents concurrent writers from colliding on one checkout and enforces explicit scope, authority, and return contracts."
---

# Request Workstream Router

Keep one coordinator thread owning orchestration and final integration. Split work into parallel workers **only** when outcomes are genuinely independent.

## Routing Rules

1. **Map dependencies into waves:** Dependent work or overlapping files stay strictly sequential. Independent deliverables (different repos, disjoint modules, read-only research) run in parallel waves.
2. **Isolate concurrent writers:** Two concurrent writers modifying the same repository **must** each use a separate Git worktree (`git worktree add`) and branch — never share one working tree between writers. Read-only researchers may share a clean checkout.
3. **Intersect authority:** A child worker's permissions (`read`, `write`, `commit`, `push`, `deploy`) never exceed what the coordinator was granted.
4. **Prevent runaway fleets:** Before spawning workers, check host admission (`keel governor status --json` or MCP tool `keel_governor_status`, plus free RAM / load) and cap concurrent writers to healthy host capacity.

## Worker Return Contract

Every delegated workstream returns a structured handoff containing:
- **Outcome:** `passed | blocked | failed` + concise summary
- **Files:** Exact paths modified or inspected
- **Verification:** Commands run and exact pass/fail counts after the final edit
- **Git / PR evidence:** Branch name, commit SHA, PR link (if authorized)
- **Blockers & residual risk:** Unresolved questions needing owner confirmation
