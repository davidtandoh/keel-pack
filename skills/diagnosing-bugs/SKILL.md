---
name: diagnosing-bugs
description: "Diagnose a bug, failure, or performance regression before fixing it: reproduce, isolate, form and test falsifiable hypotheses, then fix with a regression test. Use whenever something is broken, failing, flaky, leaking, or slow."
---

# Diagnosing Bugs

Follow this sequence for non-trivial bugs. Never guess a fix before building a deterministic feedback loop.

## 1. Redact Sensitive Output

Redact credentials, tokens, and auth headers as `<REDACTED>` before quoting command output or captured artifacts. Prefer environment variables over inline secrets in reproduction scripts.

## 2. Build a Tight Feedback Loop

Before reading code to form theories, construct **one fast, deterministic, red-capable command** that demonstrates the exact reported symptom:

1. **Failing test** at the seam where the bug occurs (unit, integration, or end-to-end).
2. **CLI or HTTP reproduction** against a minimal fixture or local server.
3. **Replay of captured input** (trace, log, or request payload) in isolation.
4. **Differential or bisect loop** comparing known-good vs failing revisions (`git bisect run`).

If you cannot reproduce the bug after genuine effort, stop and report what you tried plus the specific environment access or redacted trace needed.

## 3. Minimize

Shrink the reproduction to the smallest input, config, and call path that still fails. Every remaining element should be load-bearing—removing it makes the test pass.

## 4. Form Ranked Falsifiable Hypotheses

Write **3–5 ranked hypotheses** before editing code. Each must state a falsifiable prediction:

> "If `<X>` is the cause, then changing `<Y>` will eliminate the failure / `<Z>` will trigger it."

## 5. Instrument One Variable at a Time

Probe boundaries using a debugger or tagged temporary logs (e.g. `[DEBUG-<id>]`) so cleanup is a single grep. For performance regressions, measure with a profiler or timing harness before optimizing.

## 6. Fix and Lock Down

1. Write a failing regression test at the real call-site seam **before** applying the fix.
2. Apply the smallest coherent fix.
3. Remove all temporary debug logs, re-run the focused test, and run the repository verification gate.
