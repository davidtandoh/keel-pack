---
name: wayfinder
description: "Chart an effort too large for one session as a map of small decision tickets under tasks/, resolving one frontier ticket per session until specs are clear enough to build."
---

# Wayfinder

When a goal spans multiple sessions and the route is still foggy, separate **deciding what to build** from **building it**. Wayfinder charts a dependency graph of decision tickets, then resolves the frontier cleanly without coding prematurely.

## Map Layout

Store effort state cleanly in the repository (or match the repo's existing task layout):
- `tasks/wayfinder/<effort-slug>/map.md` — concise index listing **Destination**, **Not yet specified** (known fog), **Out of scope**, and **Decisions so far**.
- `tasks/wayfinder/<effort-slug>/NN-<ticket-slug>.md` — one focused question per file with `Status: open | claimed | resolved | out-of-scope`, `Type: grilling | prototype | research | task`, `Blocked by: none | NN`, and an `## Answer` section once settled.

## Ticket Types

- **`grilling`** *(human-in-the-loop)*: Settle design choices via `grill-me`, one question at a time. Never answer on the human's behalf.
- **`prototype`** *(human-in-the-loop)*: Build the cheapest throwaway sketch/CLI mock to compare variants empirically.
- **`research`** *(agent-run)*: Inspect codebases, docs, schemas, or benchmarks to settle factual blockers with linked evidence.
- **`task`** *(either)*: Non-design prerequisite (e.g., provisioning access or capturing baseline measurements) that unblocks a decision.

## Workflow

1. **Chart the map (Session 1):** Confirm the destination with the user, identify known fog (do not pre-slice unanswerable fog), and write initial frontier tickets (`Status: open`).
2. **Work the frontier:** Claim the lowest-numbered open ticket whose `Blocked by:` prerequisites are all `resolved`. Resolve it according to its type, write `## Answer`, update `map.md`, graduate newly clear fog into concrete tickets, and checkpoint via `task-checkpoint`.
3. **Hand off to build:** Once no open/claimed tickets or fog remain, synthesize settled decisions into an approved specification and ordered build tasks, then switch to `spec-delivery-loop`.
