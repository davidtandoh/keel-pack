---
name: git-publish
description: "Turn local work into verified commits, pushed branches, or pull requests without losing work, with guarded reconciliation when branches diverge. Respects explicit publication boundaries."
---

# Git Publish

One responsibility: **worktree -> requested Git destination, safely and without loss**.

## Authority Boundaries

Verify what action is authorized before mutating Git state:
- **`local-only`:** No commits/pushes beyond local verification.
- **`commit`:** Stage and commit scoped changes on a feature branch.
- **`push` / `open-pr`:** Push branch cleanly and open a reviewable pull request following repo templates.
- **`merge`:** Only merge when explicitly approved by the owner and all required checks/reviews pass.

Never bypass branch protections, force-push shared/protected branches unasked, stash/discard unrelated local edits silently, or push credentials/private artifacts.

## Happy Path

1. **Survey:** Run `git status --short` and `git diff --stat`. Identify distinct logical changes.
2. **Scope:** Exclude unrelated pre-existing changes; split independent units into logical commits. Run `hooks/public-hygiene-check.py --staged` on public repositories before pushing.
3. **Gate:** Run the repository's relevant tests, formatter, and linters (`cargo fmt --check`, `clippy`, unit tests, build). Stop if any gate fails.
4. **Commit:** Use clear `area: Capitalized imperative summary` subjects (`<= 72` chars, no trailing period) and explain non-obvious `WHY` in the body.
5. **Pre-push check:** Run `git fetch` and inspect ahead/behind counts against upstream. If diverged, switch to Guarded Reconciliation below.
6. **Confirm:** Verify `git status -sb` after pushing and report commit SHAs + PR URL.

## Guarded Reconciliation (Dirty / Diverged / Conflicted)

1. Establish facts first (`git fetch`, `git log --oneline @{u}..HEAD`, `HEAD..@{u}`).
2. Create a safety backup branch before rebasing or merging (`git branch backup/<branch>-<date>`).
3. Resolve conflicts semantically (reconcile behavior on both sides — never blindly run `ours`/`theirs`).
4. Re-run the full verification gate on the reconciled tree before pushing.
