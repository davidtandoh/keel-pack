---
name: apply-playbooks
description: "Find engineering playbooks that apply to a build or change task, convert their key rules into checkable acceptance criteria, and report verified adherence."
---

# Apply Playbooks

Ensure build, API, reliability, and operational changes follow the repository's engineering playbooks and feed back lessons learned.

## 1. Locate Applicable Playbooks

Check for a local playbooks directory in order:

1. `$AGENT_PLAYBOOKS_PATH` (explicit override; fail if invalid).
2. `docs/playbooks/` or `playbooks/` inside the repository.

If no playbooks index exists in the current repository, note that in one line and continue with standard project rules (`AGENTS.md` / `coding-standards`).

## 2. Convert Key Rules Into Acceptance Criteria

For each matching playbook:

1. Read its `applies_when` scope and key rules.
2. Add each applicable rule as a checkable item in your task plan or acceptance list.
3. Explicitly drop rules that do not fit the task, stating why.

## 3. Build and Record Deviations

Meet every selected rule during implementation. If an explicit task constraint requires deviating from a playbook rule, document the deviation and rationale—silent deviations are treated as defects during review.

## 4. Report in PR / Handoff Summary

End your change summary or PR description with a `## Playbooks followed` section listing:

- Each playbook applied and how its key rules were verified.
- Any justified deviations.
- Any proposed playbook updates or gaps discovered during the task (or `None`).
