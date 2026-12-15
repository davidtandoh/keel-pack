---
name: keel-component-sync
description: "Enforce separation between baseline CLI tools and pinned sidecars/adapters (components.lock v2), verify fleet pins, and execute component syncs safely with dry-run plan hashes."
---

# Keel Component Sync

Keep baseline developer CLI toolchains separate from pinned sidecars and adapters so fleet upgrades remain deterministic, auditable, and reversible.

## 1. Component Pinning Separation Rules

1. **Baseline CLI tools (`mise`):** Manage general developer runtimes and baseline CLIs through `mise` or host package managers outside `components.lock` v2 execution.
2. **Pinned sidecars & adapters (`components.lock` v2):** Lock Keel-managed sidecars and ecosystem adapters with explicit provenance:
   - `track: upstream | fork` — record whether a component tracks upstream releases or a maintained fork.
   - `source_override` — keyed **per component at the top level of `fleet.yaml`** (not per host; `hosts` entries have no `source_override` field) to point a component at a local path or mirror without editing shared lockfile pins.

## 2. Verify Pins & Adapter Policy (Read-Only)

Run structural lock, host drift, and adapter checks before planning any sync:

```sh
# 1. Structural lock check: verify lockfile schema, pins, and provenance
keel component check-pins --lock components.lock.yaml --json

# 2. Host drift check: compare configured fleet hosts against the lockfile
keel component check-pins --config fleet.yaml --lock components.lock.yaml --json

# 3. Cross-check active adapters against fleet policy and the lockfile
keel adapter check --config fleet.yaml --lock components.lock.yaml --json
```

Use `keel adapter list --config fleet.yaml --json` to inspect adapter safety invariants.

## 3. Preview, Approve & Execute Sync

1. **Preview the sync plan (`--dry-run`):**
   ```sh
   keel component sync --config fleet.yaml --lock components.lock.yaml --dry-run --json
   ```
   Scope to one tool with `--tool <TOOL>` if needed. Inspect the returned `plan_sha256`, target versions, and host actions.
2. **Optional local plan receipt (`--apply`):** Pass `--apply` instead of `--execute` to write a local plan receipt only without dispatching host upgrades.
3. **Execute only with explicit approval and `--plan-hash`:**
   ```sh
   keel component sync --config fleet.yaml --lock components.lock.yaml --execute --plan-hash <plan_sha256>
   ```
   - `--execute --plan-hash <plan_sha256>` enforces host safety preflight and delegates upgrades to each host's component owner (while shared CLI baselines in `mise` stay managed via `mise` outside lock execution).
   - Never execute without the exact `plan_sha256` from the `--dry-run` preview.
   - Never silently overwrite `track: fork` entries or top-level `source_override` settings in `fleet.yaml`.
   - Re-run `keel component check-pins --config fleet.yaml --lock components.lock.yaml --json` and `keel adapter check` after syncing to confirm fleet convergence.
