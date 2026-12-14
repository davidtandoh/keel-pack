---
name: grill-me
description: "Stress-test a plan, design, or idea interactively by walking its decision tree one question at a time until no silent assumptions remain. Use on any 'grill' request or before committing to ambiguous specs."
---

# Grill Me

Interview the user systematically until shared understanding is reached. Map decisions as a **dependency tree**: settle prerequisite choices before downstream questions that depend on them.

## Protocol

1. **Do your own homework first:** Never ask the user about facts you can inspect directly from the repository, config, or environment. Read code/files first so every question targets a genuine human judgment call.
2. **Work the frontier one question at a time:** Pick the single highest-leverage open decision whose prerequisites are settled.
3. **Give a concrete recommendation:** Frame the question clearly with trade-offs and word it so a simple confirmation accepts your recommended option.

```markdown
**Q1 — <Decision Title>:** <Concise explanation of the trade-off and options>

Recommended: <Your recommended answer and why>
```

4. **Recompute the tree after each reply:** Update downstream branches based on the settled answer and ask the next frontier question until no silent assumptions remain.
5. **Confirm before acting:** Do not edit files or start implementation while open frontier questions remain unconfirmed.
