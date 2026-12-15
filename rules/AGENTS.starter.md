# Starter Engineering Rules (`AGENTS.starter.md`)

Drop these defaults into your repository `AGENTS.md`, `CLAUDE.md`, or `~/.gemini/GEMINI.md` and customize them for your stack.

## Change Discipline
- **Smallest coherent change:** Reuse existing helpers and patterns before inventing new abstractions. Keep unrelated code and comments intact.
- **Explicit boundaries & hot paths:** Bound caches, queues, batches, and telemetry buffers. Never add blind `sleep` calls in code or tests.
- **Uniform handling:** Prefer data/table mappings over copy-pasted `if/elif` branches.

## Verification & Truthfulness
- **Tests prove behavior:** Run focused tests first, then the repository's full format, lint, and test gate after your final edit.
- **Report only what you ran:** State exact commands, observed counts, and any skipped or environment-scoped checks. Never extrapolate unprinted numbers.
- **Diagnose before fixing:** Reproduce failures reliably before proposing fixes (`diagnosing-bugs`).

## Multi-Agent & Safety
- **Isolate concurrent writers:** Every parallel coding worker owns its own Git worktree and branch.
- **Proposal-first & plain-English cleanup (Spec 22):** Keep mutating sweeps (`keel cleanup --dry-run` [alias `keel housekeep`], prompt/rule updates) behind explicit preview, Tier 1 allowlists (`--tier safe --apply`), and recorded rollback (`H1 -> H0`).
- **Pinned component separation (Spec 21):** Keep baseline CLI tools (`mise`) separate from `components.lock` v2 sidecar/adapter pins (`track: upstream | fork`, per-host `source_override`), and verify pins (`keel component check-pins`) before previewing `keel component sync --dry-run`.
- **Public hygiene:** Scan staged diffs before pushing to public repositories (`hooks/public-hygiene-check.py --staged`).
