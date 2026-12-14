---
name: system-design-assessment
description: "Assess a design before building it: boundaries, data ownership, security, reliability, deployment, scale, and sync vs. async trade-offs. Use when designing, redesigning, or migrating a system or adding a service/datastore. Skip small local changes."
---

# System Design Assessment

Produce a reviewable design decision before implementation. Recommend the smallest architecture that satisfies current requirements — complexity must earn its keep with concrete evidence.

## 1. Check Materiality First

A full design assessment is warranted when a change alters:
- Application or process boundaries
- Data ownership, persistence schemas, retention, or deletion lifecycle
- Trust boundaries, authentication, or secret handling
- Availability, failure modes, deployment topology, or sync vs. async communication

If the change is local and preserves every boundary above, record why in the implementation plan and return to `spec-delivery-loop`.

## 2. Establish Known vs. Unknown Constraints

List each constraint explicitly as **known**, **unknown**, or **not applicable**:
- Target workload, latency, concurrency, and growth expectations
- Durability, consistency, and availability requirements
- Data sensitivity and blast-radius limits
- Deployment target, operational capacity, and rollback requirements

Never invent numbers for unknowns. Ask the owner if an answer changes the architecture; otherwise record an explicit bounded assumption and how implementation will test it.

## 3. Evaluate Applicable Lenses Only

| Lens | Inspect when |
| --- | --- |
| Full-stack & APIs | User journeys, API contracts, or client/server boundaries change |
| Data & lifecycle | Ownership, schema evolution, migrations, backups, or retention change |
| Boundaries & comms | Service splits, queue/event introduction, or sync vs. async shifts occur |
| Security & reliability | Auth, credentials, rate limits, failure recovery, or idempotency matter |
| Operations & rollback | Deployment, telemetry, alerts, cost bounds, or rollback paths change |

## 4. Compare & Decide

1. Compare at least two viable options (always including the simplest incremental evolution) against the same constraints.
2. State each option's benefits, failure modes, migration cost, and operational burden. Run a bounded spike/prototype when technical uncertainty blocks a fair comparison.
3. Recommend the smallest option that meets today's constraints, naming the trigger evidence that would justify upgrading later.
4. Record accepted durable architectural choices in `docs/adr/` (see `domain-modeling`).
