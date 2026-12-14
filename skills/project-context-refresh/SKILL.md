---
name: project-context-refresh
description: "Establish reliable working context in a repository in under five minutes: a concise working packet, not a file dump. Use when starting substantial work, resuming after a break, or planning in an unfamiliar codebase. Read-only."
---

# Project Context Refresh

Establish trustworthy working context before planning or editing code.
This skill reads and summarizes repository facts; it never modifies files or branches.

## Workflow

1. **Collect deterministic Git & build signals:**
   - Current branch, default branch, ahead/behind counts, dirty file count, and recent commit subjects (`git status -sb`, `git log -n 8 --oneline`).
   - Stack, package manifests, test/lint gate commands, and CI workflows (`.github/workflows/`, `Makefile`, `Cargo.toml`, `package.json`, `pyproject.toml`).
2. **Read maps and instructions, not full source trees:**
   - Read repository instructions (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`) in full.
   - Read existing architecture/component maps (`ARCHITECTURE.md`, `docs/design.md`, `docs/codebase-mental-model.md`). If none exists, note that `codebase-mental-model` can build one on request.
   - Check any existing checkpoint or open task notes (`tasks/`, `docs/adr/`).
3. **Verify docs against reality:**
   - Compare claimed state in READMEs, architecture docs, or checkpoints against recent commits and current manifests. Flag contradictions as drift.
4. **Produce a one-screen working packet:**

```markdown
## <repo> — working context
At a glance: <one sentence: what this system is>
State: <branch> (<ahead/behind/dirty>), last commit <when / subject>
Stack & gates: <language/runtime> · run `<gate command>` before handoff
Mental model: <path to map, or "none — offer to build">
Watch out: <drift findings, dirty files, unpushed work — omit if none>
Start here: <single clearest next action>
```

## Rules

- Strictly read-only: no file writes, no branch switches, no destructive commands.
- Fit the summary on one screen; link to files instead of pasting whole configs.
- Treat missing maps, stale docs, or failing local baseline checks as findings to report honestly.
