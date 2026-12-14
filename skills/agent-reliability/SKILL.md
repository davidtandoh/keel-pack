---
name: agent-reliability
description: "Apply SRE discipline to autonomous agents and AI features: SLIs/SLOs, trace-based evaluation, graduated autonomy, tool blast-radius limits, eval-gated releases, and incident postmortems."
---

# Agent Reliability

Engineering discipline for keeping agentic workflows predictable, bounded, and recoverable in production.

## Core Practices

| Practice | When to use | Concrete artifact |
| --- | --- | --- |
| **SLIs & SLOs** | Launching or reviewing an agent workflow | Task success rate, p95 latency, error-budget burn policy |
| **Trace-based SLIs** | Wiring OTel/MLflow traces for coding or ops agents | Correlation IDs, loop detection, secret redaction, noise filtering |
| **Graduated autonomy (L0–L4)** | Granting merge, spend, write, or deploy tool power | Per-action tier with promotion criteria and automatic demotion triggers |
| **Tool blast radius** | Adding MCP servers, CLIs, credentials, or cron jobs | Least-privilege credentials, `--dry-run` default, rate/byte budgets, kill switch |
| **Eval-gated releases** | Updating prompts, skills, models, tool schemas, or harnesses | Baseline vs. candidate scorecard across real slices + rollback handle (`H1 -> H0`) |
| **Drift monitoring** | Weekly trace sampling and regression watch | Sampled production traces checked for silent quality/latency decay |
| **Blameless postmortems** | After a harmful tool call, runaway loop, or quality drop | Contributing-factor map (spec, prompt, model, tool, gate) + regression test |

## Non-Negotiable Invariants

- Every mutating automation must support an explicit `--dry-run` / preview mode and a clear rollback target.
- Separate deterministic unit/conformance tests from probabilistic model benchmarks (`evals`).
- Never leave unbounded retries, polling loops, or telemetry exporters without byte/timeout caps.
