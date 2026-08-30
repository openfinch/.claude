#!/bin/bash
# PreToolUse (Bash) hook: before a command that triggers a 1Password biometric
# prompt (signed git commit, SSH-authenticated push, commit-creating rebase/merge,
# or an `op` CLI call), speak a short standardised alert so the user approves in
# time instead of letting it time out. Never blocks the tool call (always exit 0).
input=$(cat)
if printf '%s' "$input" | grep -Eq 'git (commit|push|rebase|merge)|(^|[";&| ])op '; then
  if command -v say >/dev/null 2>&1; then
    nohup say "1Password prompt awaiting approval" >/dev/null 2>&1 &
  fi
fi
exit 0
