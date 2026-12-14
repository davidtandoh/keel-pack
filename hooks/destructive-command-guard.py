#!/usr/bin/env python3
"""PreToolUse safety tripwire for catastrophic shell commands.

Reads a JSON hook payload on stdin (Claude Code / Codex / generic PreToolUse
format) and exits 2 to block objectively destructive operations:
  - Recursive `rm -r` targeting system/home roots or paths outside cwd.
  - Unleased `git push --force` / `-f` to protected branches (`main`, `master`,
    `trunk`, `release`).

Python 3 standard library only. This is a tripwire, not an OS sandbox.
"""

from __future__ import annotations

import json
import os
import re
import shlex
import sys
from pathlib import Path
from typing import Any

MAX_INPUT_BYTES = 256 * 1024
SHELL_TOOLS = {"Bash", "bash", "shell", "local_shell", "exec_command"}
PROTECTED_BRANCHES = {"main", "master", "trunk", "release"}
SACRED_ROOTS = {
    "/",
    "/*",
    "~",
    "~/",
    "$HOME",
    "${HOME}",
    "/usr",
    "/etc",
    "/var",
    "/System",
    "/Applications",
    "/Library",
    "/bin",
    "/sbin",
    "/opt",
    "/private",
}


def split_segments(tokens: list[str]) -> list[list[str]]:
    segments: list[list[str]] = []
    current: list[str] = []
    for token in tokens:
        if token in {";", "&&", "||", "|"}:
            if current:
                segments.append(current)
                current = []
        else:
            current.append(token)
    if current:
        segments.append(current)
    return segments


def strip_wrappers(segment: list[str]) -> list[str]:
    wrappers = {"env", "sudo", "command", "builtin", "nohup", "nice"}
    idx = 0
    while idx < len(segment):
        head = Path(segment[idx]).name
        if head in wrappers:
            idx += 1
            while idx < len(segment) and ("=" in segment[idx] or segment[idx].startswith("-")):
                idx += 1
            continue
        break
    return segment[idx:]


def expand_target(target: str, cwd: Path) -> Path | None:
    home = str(Path.home())
    text = target.replace("${HOME}", home).replace("$HOME", home)
    try:
        expanded = Path(text).expanduser()
        return expanded if expanded.is_absolute() else (cwd / expanded)
    except (OSError, ValueError, RuntimeError):
        return None


def check_recursive_remove(segment: list[str], cwd: Path) -> str | None:
    if not segment or Path(segment[0]).name != "rm":
        return None
    flags = "".join(t[1:] for t in segment[1:] if re.fullmatch(r"-[A-Za-z]+", t))
    if not ({"r", "R"} & set(flags)) and "--recursive" not in segment[1:]:
        return None
    targets = [t for t in segment[1:] if not t.startswith("-")]
    resolved_cwd = cwd.resolve(strict=False)
    resolved_home = Path.home().resolve(strict=False)
    for target in targets:
        if target.rstrip("/") in {s.rstrip("/") for s in SACRED_ROOTS}:
            return f"`rm -r` targets protected root {target!r}."
        if target.startswith(("~*", "~?", "~[", "$HOME*", "${HOME}*")):
            return "recursive removal uses a broad home-directory wildcard."
        resolved = expand_target(target, cwd)
        if resolved is None:
            continue
        try:
            resolved = resolved.resolve(strict=False)
        except (OSError, ValueError, RuntimeError):
            continue
        if resolved in {Path(resolved.anchor), resolved_home, resolved_cwd}:
            return f"`rm -r` resolves to protected root {resolved}."
        if resolved.parent in {resolved_cwd, resolved_home} and resolved.name in {"*", ".*"}:
            return "recursive removal targets the entire working tree or home directory."
        try:
            resolved.relative_to(resolved_cwd)
        except ValueError:
            return f"`rm -r` targets {resolved}, which is outside working directory {resolved_cwd}."
    return None


def check_force_push(segment: list[str]) -> str | None:
    if not segment or Path(segment[0]).name != "git" or "push" not in segment[1:]:
        return None
    forced = any(t in {"--force", "-f"} or t.startswith("--force=") for t in segment[1:])
    if not forced or "--force-with-lease" in segment[1:]:
        return None
    for token in segment[1:]:
        branch = token.split(":")[-1].lstrip("+")
        if branch in PROTECTED_BRANCHES:
            return f"unleased `git push --force` targets protected branch {branch!r}."
    return "unleased `git push --force` is blocked; use `--force-with-lease` on feature branches."


def extract_command(payload: dict[str, Any]) -> tuple[str | None, Path]:
    tool_name = str(payload.get("tool_name") or payload.get("tool") or "")
    if tool_name and tool_name not in SHELL_TOOLS:
        return None, Path.cwd()
    tool_input = payload.get("tool_input") or payload.get("input") or {}
    if isinstance(tool_input, str):
        command = tool_input
    elif isinstance(tool_input, dict):
        command = tool_input.get("command") or tool_input.get("cmd")
    else:
        command = None
    cwd_raw = payload.get("cwd") or os.getcwd()
    return (command if isinstance(command, str) else None), Path(str(cwd_raw))


def main() -> int:
    raw = sys.stdin.read(MAX_INPUT_BYTES + 1)
    if not raw.strip() or len(raw.encode("utf-8", errors="ignore")) > MAX_INPUT_BYTES:
        return 0
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError:
        return 0
    if not isinstance(payload, dict):
        return 0

    command, cwd = extract_command(payload)
    if not command:
        return 0
    try:
        tokens = shlex.split(command)
    except ValueError:
        return 0

    for raw_seg in split_segments(tokens):
        seg = strip_wrappers(raw_seg)
        reason = check_recursive_remove(seg, cwd) or check_force_push(seg)
        if reason:
            print(f"destructive-command-guard blocked command: {reason}", file=sys.stderr)
            return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
