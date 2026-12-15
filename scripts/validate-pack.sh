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

try:
    import yaml  # type: ignore
except ImportError:
    yaml = None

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


def resolve_contained(rel: object, label: str) -> Path | None:
    if not isinstance(rel, str) or not rel.strip():
        errors.append(f"{label}: path must be a non-empty relative string, got {rel!r}")
        return None
    rel_path = Path(rel)
    if rel_path.is_absolute() or ".." in rel_path.parts:
        errors.append(f"{label}: path must be relative without '..' escape: {rel!r}")
        return None
    resolved = (pack_root / rel_path).resolve()
    if not resolved.is_relative_to(pack_root):
        errors.append(f"{label}: path escapes pack root: {rel!r}")
        return None
    return resolved


def parse_frontmatter(raw_block: str, rel: str) -> dict[str, object] | None:
    if yaml is not None:
        try:
            parsed = yaml.safe_load(raw_block)
        except yaml.YAMLError as exc:
            errors.append(f"{rel}: invalid YAML frontmatter: {exc}")
            return None
        if not isinstance(parsed, dict):
            errors.append(f"{rel}: frontmatter must be a YAML mapping")
            return None
        return parsed

    parsed: dict[str, object] = {}
    for lineno, raw_line in enumerate(raw_block.splitlines(), start=1):
        stripped = raw_line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if raw_line[0].isspace():
            errors.append(f"{rel}: frontmatter line {lineno} has unsupported indentation")
            return None
        if ":" not in raw_line:
            errors.append(f"{rel}: frontmatter line {lineno} missing ':'")
            return None
        key, raw_val = raw_line.split(":", 1)
        key = key.strip()
        if not re.fullmatch(r"[A-Za-z0-9_-]+", key):
            errors.append(f"{rel}: frontmatter line {lineno} has invalid key {key!r}")
            return None
        if key in parsed:
            errors.append(f"{rel}: duplicate frontmatter key {key!r}")
            return None
        val = raw_val.strip()
        if not val:
            errors.append(f"{rel}: frontmatter key {key!r} has empty value")
            return None
        if (val.startswith('"') and val.endswith('"') and len(val) >= 2) or (
            val.startswith("'") and val.endswith("'") and len(val) >= 2
        ):
            quote = val[0]
            inner = val[1:-1]
            if quote == '"':
                inner = inner.replace('\\"', '"').replace("\\\\", "\\")
            else:
                inner = inner.replace("''", "'")
            val = inner
        elif val[0] in ('"', "'"):
            errors.append(f"{rel}: frontmatter key {key!r} has unclosed quote")
            return None
        parsed[key] = val
    return parsed


installer = manifest.get("installer")
installer_path = resolve_contained(installer, "manifest.installer")
if installer_path is None or not installer_path.is_file():
    errors.append(f"missing installer path: {installer!r}")

for section in ("rules", "hooks"):
    items = manifest.get(section)
    if not isinstance(items, list) or not items:
        errors.append(f"manifest section {section!r} must be a non-empty list")
        continue
    for idx, entry in enumerate(items):
        rel = entry.get("path") if isinstance(entry, dict) else None
        resolved = resolve_contained(rel, f"manifest.{section}[{idx}]")
        if resolved is None or not resolved.is_file():
            errors.append(f"missing {section[:-1]} file: {rel!r}")

skills = manifest.get("skills")
listed_skill_dirs: set[Path] = set()
seen_manifest_names: set[str] = set()
seen_fm_names: set[str] = set()
frontmatter_re = re.compile(r"\A---\r?\n(.*?)\r?\n---\r?\n", re.DOTALL)

if not isinstance(skills, list) or not skills:
    errors.append("manifest section 'skills' must be a non-empty list")
else:
    for idx, entry in enumerate(skills):
        if not isinstance(entry, dict):
            errors.append(f"invalid skill entry: {entry!r}")
            continue
        name = entry.get("name")
        rel = entry.get("path")
        if not isinstance(name, str) or not name.strip():
            errors.append(f"skill entry missing name: {entry!r}")
            continue
        if name in seen_manifest_names:
            errors.append(f"duplicate skill name in manifest.json: {name!r}")
            continue
        seen_manifest_names.add(name)
        if not isinstance(rel, str) or not rel.endswith("/SKILL.md"):
            errors.append(f"skill {name!r} has invalid path {rel!r}")
            continue
        skill_file = resolve_contained(rel, f"manifest.skills[{idx}]")
        if skill_file is None or not skill_file.is_file():
            errors.append(f"missing skill file: {rel}")
            continue
        if skill_file.parent.name != name:
            errors.append(
                f"{rel}: parent directory {skill_file.parent.name!r} != manifest name {name!r}"
            )
        listed_skill_dirs.add(skill_file.parent)

        text = skill_file.read_text(encoding="utf-8")
        match = frontmatter_re.match(text)
        if not match:
            errors.append(f"{rel}: missing valid YAML frontmatter block")
            continue
        fm_fields = parse_frontmatter(match.group(1), rel)
        if fm_fields is None:
            continue
        fm_name = fm_fields.get("name")
        fm_desc = fm_fields.get("description")
        if not isinstance(fm_name, str) or not fm_name.strip():
            errors.append(f"{rel}: frontmatter missing non-empty 'name:'")
        else:
            if fm_name != name:
                errors.append(f"{rel}: frontmatter name {fm_name!r} != manifest name {name!r}")
            if fm_name != skill_file.parent.name:
                errors.append(
                    f"{rel}: frontmatter name {fm_name!r} != directory name {skill_file.parent.name!r}"
                )
            if fm_name in seen_fm_names:
                errors.append(f"{rel}: duplicate frontmatter name {fm_name!r}")
            seen_fm_names.add(fm_name)
        if not isinstance(fm_desc, str) or not fm_desc.strip():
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

parser_mode = "PyYAML" if yaml is not None else "strict-stdlib"
print(
    f"OK: manifest v{manifest.get('version')} verified ({parser_mode}) "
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

printf '==> Exercising scripts/install.sh against temporary HOME\n'
TMP_HOME="$TMP_DIR/home"
mkdir -p "$TMP_HOME"

# 1. Dry-run against clean temp HOME
HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --dry-run >"$TMP_DIR/dryrun.out"
if [ -e "$TMP_HOME/.keel-pack" ] || [ -e "$TMP_HOME/.codex" ] || [ -e "$TMP_HOME/.claude" ] || [ -e "$TMP_HOME/.gemini" ]; then
  printf 'ERROR: --dry-run created files in %s\n' "$TMP_HOME" >&2
  exit 1
fi

# 2. Apply across all harnesses against clean temp HOME
HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --apply >"$TMP_DIR/apply1.out"

skill_count=0
for src_skill in "$PACK_ROOT"/skills/*/SKILL.md; do
  skill_name="$(basename "$(dirname "$src_skill")")"
  skill_count=$((skill_count + 1))
  for base_dir in "$TMP_HOME/.codex/skills" "$TMP_HOME/.claude/skills" "$TMP_HOME/.gemini/config/skills"; do
    dest_skill="$base_dir/$skill_name/SKILL.md"
    if [ ! -f "$dest_skill" ] || ! cmp -s "$src_skill" "$dest_skill"; then
      printf 'ERROR: missing or mismatched installed skill at %s\n' "$dest_skill" >&2
      exit 1
    fi
  done
done
if [ "$skill_count" -ne 21 ]; then
  printf 'ERROR: expected 21 skills installed per harness, got %s\n' "$skill_count" >&2
  exit 1
fi

for hook_src in "$PACK_ROOT"/hooks/*.py; do
  hook_dest="$TMP_HOME/.keel-pack/hooks/$(basename "$hook_src")"
  if [ ! -x "$hook_dest" ] || ! cmp -s "$hook_src" "$hook_dest"; then
    printf 'ERROR: missing or non-executable hook at %s\n' "$hook_dest" >&2
    exit 1
  fi
done
if [ ! -f "$TMP_HOME/.keel-pack/rules/AGENTS.starter.md" ] || ! cmp -s "$PACK_ROOT/rules/AGENTS.starter.md" "$TMP_HOME/.keel-pack/rules/AGENTS.starter.md"; then
  printf 'ERROR: missing or mismatched starter rules in %s/.keel-pack/rules\n' "$TMP_HOME" >&2
  exit 1
fi

# 3. Re-run --apply when all files are identical -> exits 0 (unchanged/up-to-date)
HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --apply >"$TMP_DIR/apply2.out"
if ! grep -q "unchanged (skip)" "$TMP_DIR/apply2.out"; then
  printf 'ERROR: expected unchanged (skip) output on idempotent re-run\n' >&2
  exit 1
fi

# 4. Modify one target SKILL.md: --apply without --force must fail & preserve modified bytes; --force restores
TARGET_SKILL="$TMP_HOME/.gemini/config/skills/keel-fleet-ops/SKILL.md"
SRC_SKILL="$PACK_ROOT/skills/keel-fleet-ops/SKILL.md"
printf '# modified sentinel\n' > "$TARGET_SKILL"
cp "$TARGET_SKILL" "$TMP_DIR/sentinel.txt"

set +e
HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --apply >"$TMP_DIR/conflict.out" 2>"$TMP_DIR/conflict.err"
rc=$?
set -e
if [ "$rc" -eq 0 ]; then
  printf 'ERROR: expected --apply without --force to fail on modified file\n' >&2
  exit 1
fi
if ! cmp -s "$TMP_DIR/sentinel.txt" "$TARGET_SKILL"; then
  printf 'ERROR: --apply without --force modified %s despite preflight failure\n' "$TARGET_SKILL" >&2
  exit 1
fi

HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --apply --force >"$TMP_DIR/force.out"
if ! cmp -s "$SRC_SKILL" "$TARGET_SKILL"; then
  printf 'ERROR: --apply --force failed to restore %s\n' "$TARGET_SKILL" >&2
  exit 1
fi

# 5. Replace target SKILL.md with a symlink -> --apply --force MUST refuse symlink target
rm -f "$TARGET_SKILL"
ln -s "$SRC_SKILL" "$TARGET_SKILL"

set +e
HOME="$TMP_HOME" sh "$PACK_ROOT/scripts/install.sh" --harness all --apply --force >"$TMP_DIR/symlink.out" 2>"$TMP_DIR/symlink.err"
rc=$?
set -e
if [ "$rc" -eq 0 ]; then
  printf 'ERROR: expected --apply --force to refuse symlink destination %s\n' "$TARGET_SKILL" >&2
  exit 1
fi
if ! grep -q "Refusing symlink destination" "$TMP_DIR/symlink.err"; then
  printf 'ERROR: missing symlink refusal error message\n' >&2
  exit 1
fi
if [ ! -L "$TARGET_SKILL" ]; then
  printf 'ERROR: symlink at %s was unexpectedly altered\n' "$TARGET_SKILL" >&2
  exit 1
fi

printf 'OK: installer preflight, apply, idempotency, --force, and symlink refusal checks passed\n'
printf 'OK: keel-pack validation succeeded\n'
