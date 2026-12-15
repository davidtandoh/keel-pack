# `keel-pack` — Harness-Neutral Engineering Method Pack

Zero-dependency starter pack of **21 engineering skills**, **starter agent rules (`AGENTS.starter.md`)**, and **2 Python 3 stdlib safety/hygiene hooks** for **Codex CLI**, **Claude Code**, and **Antigravity** — built to pair with [Keel](https://github.com/davidtandoh/keel) (`v0.1.1+`).

---

## Skills (`21`)

### Understand & Design
| Skill | Purpose |
| --- | --- |
| `project-context-refresh` | Build a read-only, one-screen repository working packet in under five minutes. |
| `codebase-mental-model` | Maintain an implementation-derived component map and architecture boundaries. |
| `system-design-assessment` | Weigh data ownership, boundaries, failure modes, and sync vs. async trade-offs before coding. |
| `domain-modeling` | Keep domain terms aligned in `GLOSSARY.md` and record durable ADRs in `docs/adr/`. |
| `grill-me` | Walk a design dependency tree one settled frontier question at a time. |
| `wayfinder` | Chart multi-session ambiguity as a graph of small decision tickets before building. |
| `untangle` | Audit one coupled area and propose small, test-backed refactoring steps. |

### Build & Debug
| Skill | Purpose |
| --- | --- |
| `diagnosing-bugs` | Establish a reliable repro loop first, test ranked hypotheses, then fix + lock with a regression test. |
| `spec-delivery-loop` | Turn an approved spec into a traceable plan, minimal diff, focused tests, aggregate gate, and diff review. |
| `coding-standards` | Stack-neutral defaults for clean code structure, Rust, shell scripts, tests, and resilient boundaries. |
| `apply-playbooks` | Convert engineering playbooks into checkable acceptance criteria. |

### Ship & Reliability
| Skill | Purpose |
| --- | --- |
| `task-checkpoint` | Maintain minimal Git-backed progress checkpoints for clean fresh-session recovery. |
| `git-publish` | Ship scoped commits, pushed branches, and PRs safely with guarded divergence reconciliation. |
| `correct` | Convert recurring agent mistakes into structural guards (types, lint/CI, tests; docs last). |
| `agent-reliability` | Apply SRE discipline to agents: SLOs, trace SLIs, blast-radius caps, eval gates, and postmortems. |

### Multi-Agent & Context
| Skill | Purpose |
| --- | --- |
| `request-workstream-router` | Route independent deliverables across isolated worktrees without concurrent checkout collisions. |
| `context-efficient-session` | Keep context windows tight via tiered reads, bounded logs, and clean task resets. |
| `unslop-writing` | Tighten padded or generic technical prose while preserving every supported fact and qualifier. |

### Keel Operations
| Skill | Purpose |
| --- | --- |
| `keel-fleet-ops` | Day-0 setup (`keel init`), daily governor/worker/hygiene checks, operator queue, and read-only `keel mcp` diagnostics. |
| `keel-component-sync` | Separation of baseline CLIs vs. `components.lock` v2 sidecars/adapters, pin checks, and `--plan-hash` syncs. |
| `keel-paired-experiment` | Frozen paired A/B evaluations (`keel experiment plan`, `keel benchmark score`), candid `N` reporting, and `H1 -> H0` rollback. |

---

## Starter Rules & Safety Hooks

- **`rules/AGENTS.starter.md`** — Drop-in engineering discipline block for `AGENTS.md`, `CLAUDE.md`, or `GEMINI.md`.
- **`hooks/destructive-command-guard.py`** (`PreToolUse`, Python 3 stdlib) — Blocks recursive `rm -r` outside `cwd`/home and unleased `git push --force` to protected branches (`main`, `master`, `trunk`, `release`).
- **`hooks/public-hygiene-check.py`** (`PreCommit` / CLI, Python 3 stdlib) — Scans staged diffs or folders for secret prefixes, private keys, `.env` files, symlinks, and optional custom denylist terms.

See [`hooks/README.md`](hooks/README.md) for copy-paste Claude Code `settings.json` and `.git/hooks/pre-commit` wiring.

---

## Install

### Primary — Standalone POSIX Installer (`scripts/install.sh`)

Installs all **21 skills**, `rules/AGENTS.starter.md`, and the 2 safety hooks across **Codex CLI** (`~/.codex/skills`), **Claude Code** (`~/.claude/skills`), and **Antigravity** (`~/.gemini/config/skills/`, or `~/.gemini/antigravity/skills/` on older standalone IDE builds):

```sh
# 1. Preview what will be installed or updated (no files modified)
sh scripts/install.sh --harness all --dry-run

# 2. Install across all harnesses (fails preflight if existing files differ)
sh scripts/install.sh --harness all --apply

# 3. Overwrite differing existing files (still refuses symlink destinations)
sh scripts/install.sh --harness all --apply --force
```

Install for one harness only with `--harness codex`, `--harness claude`, or `--harness antigravity`.

### Rule Instruction Sync (`keel method sync`)

Use `keel method sync` **only** to sync rule instruction files (`AGENTS.md` / `CLAUDE.md`) for `--harness claude | codex | all`. `keel method sync` does **not** install `keel-pack`'s 21 `SKILL.md` files and does **not** target Antigravity.

```sh
keel method sync --source ./keel-pack --harness all --dry-run --json
keel method sync --source ./keel-pack --harness all --apply --json
```

---

## Daily Keel `v0.1.1` Quickstart

```sh
keel init --profile laptop --output ~/.config/keel/fleet.yaml --apply
keel governor status --config fleet.yaml --json
keel doctor --json
keel ui --read-only --config ~/.config/keel/fleet.yaml
keel workers --config fleet.yaml --json
keel cleanup --dry-run --json
keel decisions --json
keel inbox status --config fleet.yaml --json
keel skill-review --traces <receipts> --json
keel component check-pins --lock components.lock.yaml --json
keel adapter check --config fleet.yaml --lock components.lock.yaml --json
keel mcp
```

---

## Validate

Run the pack validator to check `manifest.json`, skill frontmatter, hook syntax and guard behavior, public hygiene, and installer preflight/apply/force/symlink checks:

```sh
sh scripts/validate-pack.sh
```
