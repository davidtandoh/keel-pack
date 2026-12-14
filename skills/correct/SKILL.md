---
name: correct
description: "Turn a mistake agents keep repeating into a structural guard (architecture, types, lint/CI check, or test; docs last), proven against a real past instance."
---

# Correct

When contributors or agents keep repeating the same mistake, change the repository so the next contributor cannot easily make it. Assume every future contributor reads only the nearest file and takes the shortest path that compiles.

## 1. Identify the Mistake Class

Group repeated issues (two or more occurrences) from recent commits, reverts, review comments, or instruction overrides. Record each occurrence by commit SHA, PR reference, or file path.

## 2. Fix at the Highest Effective Level

1. **Architecture:** Give each piece of state one owner, delete dead patterns an agent might copy, and replace hand-synced lists with a single source of truth.
2. **Types, Lint, or Hooks:** Make invalid states unrepresentable at compile time, add a CI/lint check whose error message names the right API, or use a `PreToolUse` hook when the mistake is an unsafe CLI action.
3. **Behavioral Tests:** Add a deterministic test that fails when the invariant breaks (and would not pass if the implementation were stubbed).
4. **Docs / Rules (Last Resort):** Only for genuine judgment calls. Pair every rule in `AGENTS.md` / `CLAUDE.md` with what enforces it:

| Rule | Enforced By | Evidence |
| --- | --- | --- |
| Every config field appears in JSON Schema | `schema_sync` test fails on drift | `<commit>` |

## 3. Prove the Guard Fails on the Mistake

1. Reproduce the past mistake in the working tree (or build the smallest equivalent failing case).
2. Run the new guard and confirm it **fails** with a clear diagnostic pointing to the fix.
3. Restore the working tree, run the guard cleanly, and include it in the repository's verification gate.

Never weaken an existing check or silence a warning without an explicit reason, owner, and expiry date.
