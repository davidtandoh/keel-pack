---
name: context-efficient-session
description: "Keep agent context windows lean and accurate using explicit context tiers, bounded command output capture, and fresh session starts backed by Git checkpoints."
---

# Context-Efficient Session

Large transcripts dilute reasoning and waste tokens. Keep active context focused on verified facts and durable state.

## Context Tiers

1. **Minimal startup:** Concise global rules and essential environment facts only.
2. **Task-selected:** Current spec, relevant repository instructions, exact failing tests or diffs.
3. **On-demand:** Only the specific skill(s) needed for this deliverable — never preload unrelated instructions.
4. **Delegated:** Offload noisy multi-file searches or large log inspection to bounded subagents that return tight summaries.
5. **Durable history:** Store progress in Git commits and `task-checkpoint` notes rather than relying on long chat histories.

## Practical Habits

- **Locate before reading:** Use targeted search (`rg -n`) first, then read only relevant line ranges (`StartLine..EndLine`) rather than whole large files.
- **Cap noisy build/test output:** Redirect long test logs to a bounded artifact and inspect only the failure summary rather than pasting thousands of log lines into context.
- **Start fresh at task boundaries:** Once a coherent deliverable is committed and checkpointed via `task-checkpoint`, start a clean session for the next independent task.
