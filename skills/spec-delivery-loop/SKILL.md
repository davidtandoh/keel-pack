---
name: spec-delivery-loop
description: "Turn an approved spec, task, or ticket into a verified change: plan, smallest coherent change, focused tests, aggregate gate, independent diff review, bounded repair, and evidence handoff."
---

# Spec Delivery Loop

Every stage produces a verifiable artifact; never advance on self-report alone.

```text
approved intent -> risk tier -> traceable plan -> plan check
  -> smallest coherent change -> focused tests -> aggregate gate
  -> blast-radius & diff review -> bounded repair -> evidence handoff
```

## Risk Tiers

Classify the change before writing code using explicit risk factors rather than file count alone:

| Tier | Trigger Factors | Required Verification |
| --- | --- | --- |
| `low` | Local refactor, docs, or isolated test with directly revertible diff | Focused tests + standard gate |
| `standard` | New feature, internal API, or behavior change | Traceable plan + focused tests + aggregate gate + diff review |
| `high` | Security, auth, credentials, filesystem, persisted state, public API, or agent hooks/skills | Independent plan & diff review + aggregate/security gates + rollback plan |
| `critical` | Destructive migration, external release, or production infra change | Human plan approval + full gates + live canary + rehearsed rollback |

## Stages

1. **Establish Intent:** Confirm acceptance criteria, constraints, non-goals, and authority boundaries (especially for external mutations, Git pushes, or releases).
2. **Plan With Traceability:** Map each acceptance criterion to the owning component, proposed change, and verification command. Name explicit non-goals and reuse checks.
3. **Implement Smallest Coherent Change:** Reuse existing helpers and invariants. Keep responsibilities single-purpose and boundaries explicit.
4. **Focused Tests Then Aggregate Gate:** Write focused tests that fail before the change and pass after it, then run the full repository check (`fmt`, `lint`, `test`).
5. **Independent Diff Review:** Review the diff against the acceptance criteria, edge cases, failure modes, and blast radius—ideally from a fresh session or second model without sharing prior justification.
6. **Disposition Findings & Handoff:** Fix or explicitly justify every finding, re-run affected gates after the final edit, and report exact file paths, commands run, and residual risks.
