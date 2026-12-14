---
name: untangle
description: "Audit one named area of a codebase for tangled structure (hidden links, needless coupling, surplus abstractions, special cases), write a decision log, and propose small ordered refactors. Not for third-party forks, bug hunts, or whole-repo rewrites."
---

# Untangle

Make one area of a codebase easier to change: code that changes together lives together, unrelated concerns are decoupled, and volatile layers depend on stable core types.

## 0. Scope Guard

Stop and clarify if:
- No specific directory, module, or concern is named (avoid whole-repo refactors in one pass).
- The area belongs to an actively tracked third-party upstream fork (structural churn creates permanent merge conflicts).

## 1. Catalogue Every Structural Problem (Read-Only)

Walk the named area asking: **Should these pieces change together?** Record each defect with exact `file:line` anchors:
- **Hidden links:** Code that must stay in sync without an explicit shared type, constant, or test (e.g., duplicated validation lists).
- **Needless links:** Unrelated responsibilities coupled in one file, state struct, or interface.
- **Surplus layers:** Pass-through wrappers, unused interfaces, or single-use abstractions adding indirection without decoupling.
- **Special cases:** Ad-hoc `if/else` branches compensating for an unmodelled invariant.

Use `git log --name-only -- <area>` to see which files empirically change together.

## 2. Redesign From First Principles

Write a durable decision log (e.g., `docs/untangle/<area-slug>.md`) before touching code:
- State the target module boundaries and dependency direction.
- Map each structural problem above to the single clean change that eliminates it (avoid fixing symptoms case-by-case).
- Record why chosen boundaries beat alternatives.

## 3. Propose Small, Ship-Ready Steps

Order the refactor into small, independent increments where:
- Each step preserves observable behavior (or names a fixed bug explicitly).
- The system builds and passes tests after every single step.
- Each step lists the existing tests covering it (plus new regression tests to add before structural moves).

Wait for owner approval, then deliver one clean increment at a time via `spec-delivery-loop`.
