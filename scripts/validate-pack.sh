#!/bin/sh
set -eu

# Portable POSIX validator for keel-pack manifest, skills, hooks, and installer.

PACK_ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
TMP_DIR="$(mktemp -d)"

cleanup() {
  if [ -n "${TMP_DIR:-}" ] && [ -d "$TMP_DIR" ]; then
    find "$TMP_DIR" -depth -delete
  fi
}
trap cleanup EXIT INT TERM

printf '==> Validating manifest.json, skills, rules, and hooks\n'
python3 - "$PACK_ROOT" "$TMP_DIR" <<'PY'
import json
import py_compile
import re
import sys
from pathlib import Path

pack_root = Path(sys.argv[1]).resolve()
tmp_dir = Path(sys.argv[2]).resolve()
manifest_path = pack_root / "manifest.json"

try:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
except (OSError, json.JSONDecodeError) as exc:
    print(f"ERROR: failed to parse manifest.json: {exc}", file=sys.stderr)
    sys.exit(1)

if not isinstance(manifest, dict):
    print("ERROR: manifest.json must be a JSON object", file=sys.stderr)
    sys.exit(1)

errors: list[str] = []

installer = manifest.get("installer")
if not isinstance(installer, str) or not (pack_root / installer).is_file():
    errors.append(f"missing installer path: {installer!r}")

for section in ("rules", "hooks"):
    items = manifest.get(section)
    if not isinstance(items, list) or not items:
        errors.append(f"manifest section {section!r} must be a non-empty list")
        continue
    for entry in items:
        rel = entry.get("path") if isinstance(entry, dict) else None
        if not isinstance(rel, str) or not (pack_root / rel).is_file():
            errors.append(f"missing {section[:-1]} file: {rel!r}")

skills = manifest.get("skills")
listed_skill_dirs: set[Path] = set()
frontmatter_re = re.compile(r"\A---\r?\n(.*?)\r?\n---\r?\n", re.DOTALL)

if not isinstance(skills, list) or not skills:
    errors.append("manifest section 'skills' must be a non-empty list")
else:
    for entry in skills:
        if not isinstance(entry, dict):
            errors.append(f"invalid skill entry: {entry!r}")
            continue
        name = entry.get("name")
        rel = entry.get("path")
        if not isinstance(name, str) or not name.strip():
            errors.append(f"skill entry missing name: {entry!r}")
            continue
        if not isinstance(rel, str) or not rel.endswith("/SKILL.md"):
            errors.append(f"skill {name!r} has invalid path {rel!r}")
            continue
        skill_file = (pack_root / rel).resolve()
        if not skill_file.is_file():
            errors.append(f"missing skill file: {rel}")
            continue
        listed_skill_dirs.add(skill_file.parent)

        text = skill_file.read_text(encoding="utf-8")
        match = frontmatter_re.match(text)
        if not match:
            errors.append(f"{rel}: missing valid YAML frontmatter block")
            continue
        fm_fields: dict[str, str] = {}
        for line in match.group(1).splitlines():
            if ":" in line:
                key, value = line.split(":", 1)
                fm_fields[key.strip()] = value.strip().strip('"').strip("'")
        fm_name = fm_fields.get("name", "")
        fm_desc = fm_fields.get("description", "")
        if not fm_name:
            errors.append(f"{rel}: frontmatter missing non-empty 'name:'")
        elif fm_name != name:
            errors.append(f"{rel}: frontmatter name {fm_name!r} != manifest name {name!r}")
        if not fm_desc:
            errors.append(f"{rel}: frontmatter missing non-empty 'description:'")

skills_root = pack_root / "skills"
if not skills_root.is_dir():
    errors.append("missing skills/ directory")
else:
    for child in sorted(skills_root.iterdir()):
        if not child.is_dir():
            errors.append(f"unexpected non-directory in skills/: {child.name}")
            continue
        if child.resolve() not in listed_skill_dirs:
            errors.append(f"orphan skill directory not listed in manifest.json: skills/{child.name}")

hook_files = sorted((pack_root / "hooks").glob("*.py"))
if not hook_files:
    errors.append("no Python hooks found under hooks/")
for hook in hook_files:
    try:
        py_compile.compile(str(hook), cfile=str(tmp_dir / f"{hook.name}c"), doraise=True)
    except py_compile.PyCompileError as exc:
        errors.append(f"Python syntax check failed for {hook.name}: {exc}")

if errors:
    for err in errors:
        print(f"ERROR: {err}", file=sys.stderr)
    sys.exit(1)

print(
    f"OK: manifest v{manifest.get('version')} verified "
    f"({len(skills)} skills, {len(manifest.get('rules', []))} rules, {len(hook_files)} hooks)"
)
PY

printf '==> Testing hooks/destructive-command-guard.py\n'
GUARD="$PACK_ROOT/hooks/destructive-command-guard.py"

set +e
printf '{"tool_name":"Bash","tool_input":{"command":"rm -rf /"},"cwd":"."}\n' | python3 "$GUARD" 2>"$TMP_DIR/guard.err"
rc=$?
set -e
if [ "$rc" -ne 2 ]; then
  printf 'ERROR: expected exit 2 for destructive command, got %s\n' "$rc" >&2
  exit 1
fi

set +e
printf '{"tool_name":"Bash","tool_input":{"command":"git status"},"cwd":"."}\n' | python3 "$GUARD"
rc=$?
set -e
if [ "$rc" -ne 0 ]; then
  printf 'ERROR: expected exit 0 for git status, got %s\n' "$rc" >&2
  exit 1
fi
printf 'OK: destructive-command-guard.py passed block (exit 2) and allow (exit 0) checks\n'

printf '==> Running hooks/public-hygiene-check.py\n'
python3 "$PACK_ROOT/hooks/public-hygiene-check.py" --path "$PACK_ROOT"

printf '==> Dry-running scripts/install.sh with temporary HOME\n'
TMP_HOME="$TMP_DIR/home"
mkdir -p "$TMP_HOME"
HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --dry-run

printf 'OK: keel-pack validation succeeded\n'
