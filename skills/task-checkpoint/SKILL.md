---
name: task-checkpoint
description: "Record, validate, and resume a repository task from a minimal Git-backed checkpoint (`tasks/progress/<task-id>.md`). Use after a coherent slice, before handoff, or before pausing."
---

# Task Checkpoint

Keep `tasks/progress/<task-id>.md` as the single mutable execution-state file for an active multi-step task while leaving the task spec itself as the immutable intent contract.

## When to Checkpoint

1. After finishing a coherent implementation or verification slice.
2. Before handing off to another session, reviewer, or operator.
3. Before pausing for required user input or a long break.
4. Before cleaning up a temporary worktree.

## Minimal Checkpoint Structure

Keep every checkpoint concise, branch-scoped, and free of secrets or raw transcripts:

```markdown
# Progress: <task-id>

- **Branch / Base Commit:** `<branch>` @ `<short-sha>`
- **Status:** `active` | `blocked` | `awaiting-user-input` | `done`
- **Owner / Role:** `<role-or-workstream>`

## Completed Slices
- <slice summary> — verified via `<exact command>` (`pass`)

## Remaining Work
- [ ] <next coherent slice>

## Next Action
Run `<exact command or step>` to verify or continue.
```

## Resume Rules

- When resuming from a checkpoint in a fresh session, treat recorded verification claims as **historical (`not re-run`)** until you inspect `git status`, `git diff`, and re-run the named check against the current checkout.
- Use repository-relative paths only; never store absolute host paths, tokens, or personal credentials in tracked checkpoints.
- Never claim cross-machine recoverability unless the checkpoint commit is pushed to a reachable remote branch.
