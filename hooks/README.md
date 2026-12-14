# Wiring Safety & Hygiene Hooks

Both hooks in `hooks/` use Python 3 standard library only, fail closed (`exit 2`) with a clear diagnostic on `stderr`, and run in milliseconds.

## Claude Code (`~/.claude/settings.json`)

Add `destructive-command-guard.py` as a `PreToolUse` matcher for `Bash`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "python3 \"$HOME/.keel-pack/hooks/destructive-command-guard.py\"",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

## Git `pre-commit` Hook

Wire `public-hygiene-check.py` into `.git/hooks/pre-commit` so secrets, private keys, symlinks, or `.env` files never slip into a commit:

```sh
#!/bin/sh
set -eu
python3 "$HOME/.keel-pack/hooks/public-hygiene-check.py" --staged
```

Optional: pass `--denylist <term>` or export `KEEL_HYGIENE_DENYLIST=internal-host,corp-name` to catch private hostnames or account identifiers automatically.

## Quick Self-Test

```sh
# Should exit 0:
printf '{"tool_name":"Bash","tool_input":{"command":"git status"},"cwd":"."}\n' | python3 hooks/destructive-command-guard.py

# Should exit 2 (blocked):
printf '{"tool_name":"Bash","tool_input":{"command":"git push --force origin main"},"cwd":"."}\n' | python3 hooks/destructive-command-guard.py

# Should exit 0 on a clean repo:
python3 hooks/public-hygiene-check.py --path .
```
