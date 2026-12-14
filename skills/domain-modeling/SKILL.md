---
name: domain-modeling
description: "Sharpen a project's vocabulary (GLOSSARY.md) and record durable Architecture Decision Records (docs/adr/). Use when design terms are ambiguous, a bounded context shifts, or hard-to-reverse technical decisions settle."
---

# Domain Modeling

Build and maintain a crisp shared language and an append-only log of key technical decisions while designing.

## House Conventions First

1. Check `AGENTS.md`, `CLAUDE.md`, or `CONTRIBUTING.md` for existing glossary or ADR rules.
2. Reuse existing `GLOSSARY.md` / `docs/glossary.md` and `docs/adr/` templates if present.
3. When none exist, create files lazily only as needed:
   - `GLOSSARY.md` at repository root (or per bounded context with `GLOSSARY-MAP.md`)
   - `docs/adr/NNNN-<slug>.md` for accepted decisions

## Active Discipline

- **Challenge conflicting terms immediately:** If code, specs, or stakeholders use two names for one concept (or one overloaded term like "account" for both Customer and User), propose one canonical term and define the boundary.
- **Probe edge cases:** Stress-test definitions with concrete lifecycle scenarios (e.g., partial cancellation, retries, expired leases, offline transitions).
- **Cross-reference code:** Verify domain statements against actual types and handlers; surface mismatches rather than glossing over them.
- **Keep vocabulary pure:** `GLOSSARY.md` defines domain terms and invariants — not implementation tasks or scratch notes.

## When to Write an ADR

Create an ADR **only** when all three hold:
1. **Hard to reverse:** changing direction later carries real migration cost.
2. **Surprising without context:** future contributors will ask why this path was chosen.
3. **Result of a real trade-off:** concrete alternatives were evaluated and rejected for explicit reasons.

Accepted ADRs are append-only: never overwrite history; supersede an old decision with a new linked ADR (`Supersedes: NNNN`).
