#!/bin/sh
set -eu

# Portable POSIX installer for keel-pack skills, starter rules, and hooks.
# Usage:
#   sh scripts/install.sh --harness all --dry-run
#   sh scripts/install.sh --harness codex|claude|antigravity|all --apply

HARNESS="all"
APPLY="0"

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
    -h|--help)
      printf 'Usage: %s [--harness codex|claude|antigravity|all] [--dry-run|--apply]\n' "$0"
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

copy_skill_tree() {
  target_dir="$1"
  printf '==> %s (%s)\n' "$target_dir" "$([ "$APPLY" = "1" ] && echo apply || echo dry-run)"
  if [ "$APPLY" = "1" ]; then
    mkdir -p "$target_dir"
  fi
  for skill_path in "$PACK_ROOT"/skills/*/SKILL.md; do
    skill_dir="$(dirname "$skill_path")"
    skill_name="$(basename "$skill_dir")"
    dest="$target_dir/$skill_name"
    if [ "$APPLY" = "1" ]; then
      mkdir -p "$dest"
      cp "$skill_path" "$dest/SKILL.md"
    else
      printf '  would install %s -> %s/SKILL.md\n' "$skill_name" "$dest"
    fi
  done
}

install_shared_extras() {
  pack_home="$HOME_DIR/.keel-pack"
  printf '==> %s (%s)\n' "$pack_home" "$([ "$APPLY" = "1" ] && echo apply || echo dry-run)"
  if [ "$APPLY" = "1" ]; then
    mkdir -p "$pack_home/hooks" "$pack_home/rules"
    cp "$PACK_ROOT"/hooks/*.py "$pack_home/hooks/"
    chmod +x "$pack_home"/hooks/*.py
    cp "$PACK_ROOT/rules/AGENTS.starter.md" "$pack_home/rules/AGENTS.starter.md"
  else
    printf '  would install hooks and starter rules -> %s\n' "$pack_home"
  fi
}

install_shared_extras

case "$HARNESS" in
  codex|all)
    copy_skill_tree "$HOME_DIR/.codex/skills"
    ;;
esac

case "$HARNESS" in
  claude|all)
    copy_skill_tree "$HOME_DIR/.claude/skills"
    ;;
esac

case "$HARNESS" in
  antigravity|all)
    copy_skill_tree "$HOME_DIR/.gemini/antigravity/skills"
    ;;
esac
