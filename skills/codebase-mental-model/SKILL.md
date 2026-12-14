---
name: codebase-mental-model
description: "Build, explain, or maintain a diagram-led map of how a codebase's components interact. Modes: orient, build, refresh, check."
---

# Codebase Mental Model

Maintain a concise, implementation-derived architecture map so engineers and agents can understand component ownership and boundaries quickly.

## Modes

| Mode | Question Answered | Writes? |
| --- | --- | --- |
| `orient` | "How do the main components fit together?" | No |
| `build` | Repository lacks a map — create `docs/architecture.md` (or `docs/codebase-mental-model.md`) | Yes (one file) |
| `refresh` | Material interaction or boundary changed — update the existing map | Yes (existing file) |
| `check` | Does the map match actual code and config? — report drift | No |

## Rules

1. **Discover before creating:** Check for existing `ARCHITECTURE.md`, `docs/architecture.md`, `docs/context.md`, or `README.md` architecture sections first. Extend rather than duplicating.
2. **Derive from implementation, not folklore:** Verify components, entry points, data stores, and trust boundaries directly from source code, schemas, and build files. Mark anything unverified explicitly.
3. **Keep altitude at components and boundaries:** Name components by responsibility, show data/control flow with small single-question Mermaid or ASCII diagrams, and include a one-line takeaway under each diagram.
4. **Refresh alongside boundary changes:** Whenever a change alters component ownership, public APIs, persistence, or deployment boundaries, update the map in the same PR.
