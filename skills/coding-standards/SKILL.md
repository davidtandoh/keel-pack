---
name: coding-standards
description: "Load stack-neutral rules for code structure, Rust, shell scripts, test design, upstream boundaries, and technical writing before editing matching files."
---

# Coding Standards

Apply only the rules relevant to the files you are modifying.

## Code Structure & Reuse

- Search and reuse existing repository helpers before introducing new abstractions.
- Keep pure decision logic separated from OS probes, filesystem I/O, and UI rendering.
- Never use blind `sleep` loops for process, socket, or UI readiness; wait on explicit EOF, exit status, sockets, or timeouts from typed policy constants.
- Bound every read, queue, cache, and batch size so oversized inputs cannot spike memory.

## Rust (`*.rs`, `Cargo.toml`)

- Deny `unsafe_code`, `unwrap_used`, `expect_used`, `panic`, `dbg_macro`, `todo`, and `unimplemented` in production code.
- Keep crates flat and dependencies minimal; gate optional runtime faces behind Cargo features.
- Run `cargo fmt --check`, `cargo clippy --all-targets --locked -- -D warnings`, and `cargo test --locked`.

## Shell Scripts (`*.sh`)

- Start with `#!/usr/bin/env bash` (`set -euo pipefail`) or `#!/bin/sh` (`set -eu`).
- Quote every variable expansion (`"$var"`), avoid `eval`, and check with `sh -n` / `bash -n` and `shellcheck` when available.
- Preview destructive or mutating operations before writing and verify checksums on downloaded artifacts.

## Test Design

- Write deterministic unit and conformance tests that prove observable behavior—not tests that pass if the subject returns nothing.
- Keep deterministic tests strictly separated from live network or model evaluations.

## Upstream Boundaries & Resilience

- Wrap external CLIs, HTTP APIs, and SDKs behind narrow adapters with explicit timeouts, bounded output, and tolerant readers.
- Fail closed on malformed schemas, symlinks on sensitive destinations, or unexpected paths.

## Technical Writing (`*.md`, `docs/`)

- Keep sentences concise and direct (one idea per sentence).
- Separate current verified behavior from proposed future design.
- Keep every relative link inside the repository root when preparing standalone exports.
