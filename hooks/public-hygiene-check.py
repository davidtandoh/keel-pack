#!/usr/bin/env python3
"""Public-hygiene scanner for staged Git diffs or repository directories.

Checks for:
  - Private key headers and common API/token prefixes
  - Tracked or staged `.env` credential files
  - Symlinks inside exportable trees
  - Optional project-specific denylist terms (`--denylist` or `KEEL_HYGIENE_DENYLIST`)

Python 3 standard library only. Exits 0 on clean, 2 on violation.
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

MAX_FILE_BYTES = 2 * 1024 * 1024
DEFAULT_SECRET_PATTERNS = [
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
    re.compile(r"\b(?:sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})\b"),
    re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b"),
]
FORBIDDEN_FILENAMES = {".env", ".env.local", ".env.production", "id_rsa", "id_ed25519"}
SKIP_DIRS = {".git", "target", "node_modules", "__pycache__", ".venv"}


def scan_text(label: str, text: str, deny_terms: list[str]) -> list[str]:
    findings: list[str] = []
    for idx, line in enumerate(text.splitlines(), start=1):
        for pat in DEFAULT_SECRET_PATTERNS:
            if pat.search(line):
                findings.append(f"{label}:{idx}: secret/credential pattern matched")
        folded = line.lower()
        for term in deny_terms:
            if term and term.lower() in folded:
                findings.append(f"{label}:{idx}: denylist term {term!r} matched")
    return findings


def scan_path(root: Path, deny_terms: list[str]) -> list[str]:
    findings: list[str] = []
    for current, dirs, files in os.walk(root, followlinks=False):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        cur_path = Path(current)
        for d in list(dirs):
            if (cur_path / d).is_symlink():
                findings.append(f"{cur_path / d}: symlink directory not allowed in public tree")
        for name in files:
            p = cur_path / name
            if p.is_symlink():
                findings.append(f"{p}: symlink file not allowed in public tree")
                continue
            if name in FORBIDDEN_FILENAMES:
                findings.append(f"{p}: sensitive filename {name!r}")
                continue
            try:
                if p.stat().st_size > MAX_FILE_BYTES:
                    continue
                data = p.read_bytes()
            except OSError as exc:
                findings.append(f"{p}: unreadable ({exc})")
                continue
            if b"\x00" in data[:4096]:
                continue
            findings.extend(scan_text(str(p), data.decode("utf-8", errors="replace"), deny_terms))
    return findings


def scan_staged(deny_terms: list[str]) -> list[str]:
    proc = subprocess.run(
        ["git", "diff", "--cached", "--name-only", "--diff-filter=ACMR"],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        return [f"git diff --cached failed: {proc.stderr.strip()}"]
    findings: list[str] = []
    for rel in proc.stdout.splitlines():
        rel = rel.strip()
        if not rel:
            continue
        p = Path(rel)
        if p.name in FORBIDDEN_FILENAMES:
            findings.append(f"{rel}: staged sensitive filename {p.name!r}")
            continue
        if p.is_symlink():
            findings.append(f"{rel}: staged symlink not allowed")
            continue
        if not p.is_file() or p.stat().st_size > MAX_FILE_BYTES:
            continue
        data = p.read_bytes()
        if b"\x00" in data[:4096]:
            continue
        findings.extend(scan_text(rel, data.decode("utf-8", errors="replace"), deny_terms))
    return findings


def main() -> int:
    parser = argparse.ArgumentParser(description="Public repository hygiene check.")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--path", type=Path, help="Directory or file to scan.")
    group.add_argument("--staged", action="store_true", help="Scan staged Git files.")
    parser.add_argument("--denylist", action="append", default=[], help="Extra case-insensitive forbidden terms.")
    args = parser.parse_args()

    env_terms = [t.strip() for t in os.environ.get("KEEL_HYGIENE_DENYLIST", "").split(",") if t.strip()]
    deny_terms = [*args.denylist, *env_terms]

    findings = scan_staged(deny_terms) if args.staged else scan_path(args.path, deny_terms)
    if findings:
        for item in findings:
            print(f"hygiene-violation: {item}", file=sys.stderr)
        return 2
    print("OK: public hygiene check passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
