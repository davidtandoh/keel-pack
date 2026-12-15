#!/bin/sh
set -eu

# Portable POSIX installer for keel-pack skills, starter rules, and hooks.
# Usage:
#   sh scripts/install.sh --harness all --dry-run
#   sh scripts/install.sh --harness codex|claude|antigravity|all --apply [--force]

HARNESS="all"
APPLY="0"
FORCE="0"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --harness)
      HARNESS="${2:?--harness requires a value}"
      shift 2
      ;;
    --apply)
      APPLY="1"
      shift
      ;;
    --dry-run)
      APPLY="0"
      shift
      ;;
    --force)
      FORCE="1"
      shift
      ;;
    -h|--help)
      printf 'Usage: %s [--harness codex|claude|antigravity|all] [--dry-run|--apply] [--force]\n' "$0"
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
done

case "$HARNESS" in
  codex|claude|antigravity|all) ;;
  *)
    printf 'Invalid harness %s (expected: codex, claude, antigravity, all)\n' "$HARNESS" >&2
    exit 2
    ;;
esac

PACK_ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
HOME_DIR="${HOME:?HOME is not set}"
CONFLICTS=0

if [ "$APPLY" = "1" ]; then
  MODE_LABEL="apply"
else
  MODE_LABEL="dry-run"
fi

check_target() {
  src_file="$1"
  dest_file="$2"

  if [ -L "$dest_file" ]; then
    printf 'Refusing symlink destination: %s\n' "$dest_file" >&2
    exit 1
  fi

  if [ -e "$dest_file" ]; then
    if [ -f "$dest_file" ] && cmp -s "$src_file" "$dest_file"; then
      if [ "$APPLY" = "0" ]; then
        printf '  up-to-date (skip): %s\n' "$dest_file"
      fi
    else
      if [ "$APPLY" = "0" ]; then
        if [ "$FORCE" = "1" ]; then
          printf '  would update (--force): %s\n' "$dest_file"
        else
          printf '  would update (requires --force): %s\n' "$dest_file"
        fi
      elif [ "$FORCE" = "0" ]; then
        printf 'error: existing file differs at %s (pass --force to overwrite)\n' "$dest_file" >&2
        CONFLICTS=$((CONFLICTS + 1))
      fi
    fi
  elif [ "$APPLY" = "0" ]; then
    printf '  would install: %s\n' "$dest_file"
  fi
}

install_target() {
  src_file="$1"
  dest_file="$2"
  exec_flag="$3"

  if [ -f "$dest_file" ] && cmp -s "$src_file" "$dest_file"; then
    printf '  unchanged (skip): %s\n' "$dest_file"
    return 0
  fi

  mkdir -p "$(dirname "$dest_file")"
  cp "$src_file" "$dest_file"
  if [ "$exec_flag" = "1" ]; then
    chmod +x "$dest_file"
  fi
  printf '  installed: %s\n' "$dest_file"
}

run_skill_tree() {
  phase="$1"
  target_dir="$2"
  if [ "$phase" = "apply" ] || [ "$APPLY" = "0" ]; then
    printf '==> %s (%s)\n' "$target_dir" "$MODE_LABEL"
  fi
  for skill_path in "$PACK_ROOT"/skills/*/SKILL.md; do
    skill_name="$(basename "$(dirname "$skill_path")")"
    dest_file="$target_dir/$skill_name/SKILL.md"
    if [ "$phase" = "preflight" ]; then
      check_target "$skill_path" "$dest_file"
    else
      install_target "$skill_path" "$dest_file" "0"
    fi
  done
}

run_shared_extras() {
  phase="$1"
  pack_home="$HOME_DIR/.keel-pack"
  if [ "$phase" = "apply" ] || [ "$APPLY" = "0" ]; then
    printf '==> %s (%s)\n' "$pack_home" "$MODE_LABEL"
  fi
  for hook_path in "$PACK_ROOT"/hooks/*.py; do
    hook_name="$(basename "$hook_path")"
    dest_file="$pack_home/hooks/$hook_name"
    if [ "$phase" = "preflight" ]; then
      check_target "$hook_path" "$dest_file"
    else
      install_target "$hook_path" "$dest_file" "1"
    fi
  done
  starter_src="$PACK_ROOT/rules/AGENTS.starter.md"
  starter_dest="$pack_home/rules/AGENTS.starter.md"
  if [ "$phase" = "preflight" ]; then
    check_target "$starter_src" "$starter_dest"
  else
    install_target "$starter_src" "$starter_dest" "0"
  fi
}

run_phase() {
  phase="$1"
  run_shared_extras "$phase"
  case "$HARNESS" in
    codex|all)
      run_skill_tree "$phase" "$HOME_DIR/.codex/skills"
      ;;
  esac
  case "$HARNESS" in
    claude|all)
      run_skill_tree "$phase" "$HOME_DIR/.claude/skills"
      ;;
  esac
  case "$HARNESS" in
    antigravity|all)
      run_skill_tree "$phase" "$HOME_DIR/.gemini/config/skills"
      ;;
  esac
}

run_phase preflight

if [ "$APPLY" = "0" ]; then
  exit 0
fi

if [ "$CONFLICTS" -gt 0 ]; then
  printf 'Aborting: %s conflicting file(s) found; no files were modified.\n' "$CONFLICTS" >&2
  exit 1
fi

run_phase apply
