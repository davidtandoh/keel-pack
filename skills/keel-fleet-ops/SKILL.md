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
   Write `fleet.yaml` only after checking the preview (`keel init --profile laptop --apply`).
2. Verify prerequisites, config validity, and host pressure:
   ```sh
   keel doctor --json
   ```
3. Open Keel Studio locally (read-only on `127.0.0.1:7420` by default):
   ```sh
   keel ui
   ```

## 2. Daily Check & Admission

1. Check host admission before spawning concurrent coding workers:
   ```sh
   keel governor status --json
   ```
   - `green`: healthy; normal worker admission.
   - `yellow`: elevated pressure; throttle concurrency and avoid heavy parallel builds.
   - `red`: overloaded; hold new worker dispatches until pressure clears.
2. Inspect live coding workers and lease state:
   ```sh
   keel workers --json
   keel workers backends
   keel workers reap
   ```
   Pass `--config fleet.yaml` when checking across declared fleet hosts.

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
   keel skill-review --json
   ```

## 4. Read-Only MCP Diagnostics (`keel mcp`)

Start the read-only stdio MCP server with `keel mcp` (optionally `--config fleet.yaml`). Use only the 12 read-only diagnostic tools:

| Group | MCP Tools |
| --- | --- |
| Host & Fleet | `keel_status`, `keel_doctor`, `keel_inspect`, `keel_governor_status`, `keel_advise` |
| Queue & Workers | `keel_decisions`, `keel_housekeep`, `keel_workers`, `keel_proposals` |
| Session Transcripts | `keel_sessions_list`, `keel_sessions_search`, `keel_sessions_read` |

Never attempt mutating operations through MCP; keep state changes explicit via CLI preview and owner confirmation.
