---
name: keel-paired-experiment
description: "Run honest paired A/B evaluations of skill, rule, or model changes with frozen commits, isolated worktrees, offline scoring, candid sample-size reporting, and reversible H1 -> H0 proposals."
---

# Keel Paired Experiment

Evaluate skill, rule, or model changes with paired controlled comparisons instead of anecdote.

## 1. Freeze Baseline, Suite & Budget

Before running any arm:
1. Pin a single Git commit SHA, one frozen evaluation suite, and an explicit per-attempt cost/step budget.
2. Preview the comparison plan offline without launching workers:
   ```sh
   # Paired component off/on preview
   keel experiment plan --case <CASE> --json

   # Paired model/config benchmark preview with cost cap
   keel benchmark plan --suite <SUITE> --json
   ```

## 2. Isolate Arm A (`H0`) vs. Arm B (`H1`)

- Run **Arm A (`H0`, baseline)** and **Arm B (`H1`, candidate)** in separate isolated Git worktrees (`git worktree add` or `keel worktree`) checked out at the exact same frozen commit.
- Change **one** variable between arms (one skill, rule, or model setting). Keep tools, test suites, timeouts, and cost caps identical.

## 3. Score Offline & Report Sample Size `N` Candidly

Score recorded attempts against the recomputed plan:

```sh
# Check for regressions (default criterion: regression)
keel benchmark score --suite <SUITE> --results <RESULTS> --json

# Explicitly test whether the challenger improves over baseline
keel benchmark score --suite <SUITE> --results <RESULTS> --criterion improvement --json
```

The default criterion is `regression`; pass `--criterion improvement` explicitly when evaluating whether a challenger improves over baseline (note that tied acceptance counts qualify under neither `regression` nor `improvement`).

In every experiment report, state candidly:
- Exact sample size **`N`** (tasks/attempts per arm)
- Pass/fail counts, deltas, and cost/latency observed in Arm A vs. Arm B
- Any skipped tasks, ties, or noisy variance — never extrapolate small-`N` results as conclusive proof

## 4. Proposal Gate & `H1 -> H0` Rollback

1. **Propose an isolated config change with verified evidence:**
   ```sh
   keel proposals propose \
     --store <STORE> \
     --config <CONFIG> \
     --suite <SUITE> \
     --results <RESULTS> \
     --evidence <EVIDENCE> \
     --change <CHANGE> \
     --active-epoch <ACTIVE_EPOCH> \
     --dry-run --json
   ```
   Re-run with `--apply` to record the content-addressed proposal ID.
2. **Require explicit owner approval and save the grant receipt:**
   ```sh
   keel proposals approve --store <STORE> --config <CONFIG> --id <ID> --owner <OWNER> --decision <DECISION> --apply > "$scratch/grant.json"
   keel proposals apply --store <STORE> --config <CONFIG> --grant "$scratch/grant.json" --apply
   ```
   Or record rejection with `keel proposals reject`.
3. **Revert immediately on regression (`H1 -> H0`):**
   ```sh
   keel rollback --store <STORE> --config <CONFIG> --grant "$scratch/grant.json" --dry-run
   keel rollback --store <STORE> --config <CONFIG> --grant "$scratch/grant.json" --apply
   ```
   Verify `keel proposals status --store <STORE> --config <CONFIG> --id <ID> --json` confirms restoration of exact prior `H0` bytes.
