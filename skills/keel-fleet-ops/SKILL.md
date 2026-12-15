---
name: keel-fleet-ops
description: "Day-0 fleet setup, daily admission checks, bounded cleanup, operator queue, and read-only MCP diagnostics for Keel (v0.1.1+)."
---

# Keel Fleet Operations

Use Keel's read-only surfaces before dispatching heavy work or modifying host state. Every mutating command requires a preview (`--dry-run` or omitted `--apply`) and explicit owner approval.

## 1. Day-0 Setup

1. Preview a host-calibrated fleet manifest (`laptop`, `station`, or `worker`):
   ```sh
   keel init --profile laptop --json
   ```
   Write `fleet.yaml` only after checking the preview (`keel init --profile laptop --output ~/.config/keel/fleet.yaml --apply`).
2. Verify prerequisites, config validity, and host pressure:
   ```sh
   keel doctor --json
   ```
3. Open Keel Studio locally in strict read-only mode on `127.0.0.1:7420`:
   ```sh
   keel ui --read-only --config ~/.config/keel/fleet.yaml
   ```
   In interactive mode (when `--read-only` is omitted, which enables a local loopback interactive session cookie), pressing **Take over** acquires an exclusive takeover lease (`cli_only`) rather than browser PTY typing, and **Hand back** returns control cleanly.

## 2. Daily Check & Admission

1. Check local host pressure and `allow_background_spawns` before spawning concurrent coding workers:
   ```sh
   keel governor status --config fleet.yaml --json
   ```
   - `green`: healthy; normal worker admission.
   - `yellow`: elevated pressure; throttle concurrency and avoid heavy parallel builds.
   - `red`: overloaded; hold new worker dispatches until pressure clears.
   Check fleet-wide host and account routing with:
   ```sh
   keel route --config fleet.yaml
   ```
2. Inspect live coding workers, backends, and stale lease reaping:
   ```sh
   keel workers --config fleet.yaml --json
   keel workers backends --config fleet.yaml --json
   keel workers reap --dry-run --json
   ```

## 3. Bounded Hygiene, Queue & Skill Review

1. **Bounded cleanup (`keel cleanup`, alias `keel housekeep`):** Always preview allowlisted candidates first:
   ```sh
   keel cleanup --dry-run --json
   ```
   Reclaim Tier 1 safe targets only with explicit approval (`keel cleanup --tier safe --apply`).
2. **Open operator decisions:**
   ```sh
   keel decisions --json
   ```
3. **Relay & aggregate outbox (`keel inbox`, alias `keel front-door`):**
   ```sh
   keel inbox status --config fleet.yaml --json
   ```
4. **Offline skill decay & knowledge candidates (`keel skill-review`, alias `keel backpass`):**
   ```sh
   keel skill-review --traces <receipts> --json
   ```

## 4. Read-Only MCP Diagnostics (`keel mcp`)

Start the read-only stdio MCP server with `keel mcp` (optionally `--config fleet.yaml`). Use only the 12 read-only diagnostic tools:

| Group | MCP Tools |
| --- | --- |
| Host readiness & hygiene | `keel_status`, `keel_doctor`, `keel_inspect`, `keel_governor_status` |
| Fleet, cleanup & proposals | `keel_workers`, `keel_decisions`, `keel_housekeep`, `keel_proposals`, `keel_advise` |
| Redacted session diagnostics | `keel_sessions_list`, `keel_sessions_search`, `keel_sessions_read` |

Never attempt mutating operations through MCP; keep state changes explicit via CLI preview and owner confirmation.
