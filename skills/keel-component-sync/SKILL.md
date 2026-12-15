---
name: keel-component-sync
description: "Enforce Spec 21 separation between baseline CLI tools and pinned sidecars/adapters (components.lock v2), verify fleet pins, and execute component syncs safely with dry-run plan hashes."
---

# Keel Component Sync

Keep baseline developer CLI toolchains separate from pinned sidecars and adapters so fleet upgrades remain deterministic, auditable, and reversible.

## 1. Spec 21 Separation Rules

1. **Baseline CLI tools (`mise`):** Manage general developer runtimes and baseline CLIs through `mise` or host package managers outside `components.lock`.
2. **Pinned sidecars & adapters (`components.lock` v2):** Lock Keel-managed sidecars and ecosystem adapters with explicit provenance:
   - `track: upstream | fork` — record whether a component tracks upstream releases or a maintained fork.
   - `source_override` — isolate per-host local paths or mirror sources under host overrides instead of editing shared lockfile pins.

## 2. Verify Pins & Adapter Policy (Read-Only)

Run both read-only checks before planning any sync:

```sh
# Verify lockfile pins and provenance across declared hosts
keel component check-pins --lock components.lock.yaml --json

# Cross-check active adapters against fleet policy and the lockfile
keel adapter check --config fleet.yaml --lock components.lock.yaml --json
```

Use `keel component check-pins --config fleet.yaml --lock components.lock.yaml --json` to compare configured hosts, and `keel adapter list --config fleet.yaml --json` to inspect adapter safety invariants.

## 3. Preview, Approve & Execute Sync

1. **Preview the sync plan (`--dry-run`):**
   ```sh
   keel component sync --config fleet.yaml --lock components.lock.yaml --dry-run --json
   ```
   Scope to one tool with `--tool <TOOL>` if needed. Inspect the returned `plan_sha256`, target versions, and host actions.
2. **Optional local receipt:** Pass `--apply` instead of `--execute` to record a local receipt of proposed actions without dispatching host upgrades.
3. **Execute only with explicit approval and `--plan-hash`:**
   ```sh
   keel component sync --config fleet.yaml --lock components.lock.yaml --execute --plan-hash <plan_sha256>
   ```
   - Never execute without the exact `plan_sha256` from the `--dry-run` preview.
   - Never silently overwrite `track: fork` entries or per-host `source_override` settings.
   - Re-run `keel component check-pins` and `keel adapter check` after syncing to confirm fleet convergence.
