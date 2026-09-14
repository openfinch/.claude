#!/bin/bash
# PreToolUse (Bash) hook: before a command that can trigger a 1Password biometric
# prompt (signed git commit, SSH-authenticated push, commit-creating rebase/merge,
# or an `op` CLI call), speak a short standardised alert so the user approves in
# time instead of letting it time out. Never blocks the tool call (always exit 0).
#
# Speaks only when post-notify-1password-approval.sh saw the signer fail within WINDOW
# seconds, so a first attempt stays silent and a retry does not. The command
# regex below is duplicated in that file; change both together.

STATE="${TMPDIR:-/tmp}/1p-ssh-agent-fail"
WINDOW=120

command -v jq >/dev/null 2>&1 || exit 0
command -v say >/dev/null 2>&1 || exit 0

input=$(cat)

[ "$(printf '%s' "$input" | jq -r '.tool_name // empty')" = "Bash" ] || exit 0

cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
printf '%s' "$cmd" | grep -Eq 'git +(commit|push|rebase|merge)|(^|[";&| ])op ' || exit 0

[ -f "$STATE" ] || exit 0

# BSD stat (macOS). Linux needs: stat -c %Y
prev=$(stat -f %m "$STATE" 2>/dev/null || echo 0)
now=$(date +%s)

if [ $((now - prev)) -lt "$WINDOW" ]; then
  nohup say "1Password prompt awaiting approval" >/dev/null 2>&1 &
fi

exit 0