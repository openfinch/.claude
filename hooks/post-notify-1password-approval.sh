#!/bin/bash
# PostToolUse / PostToolUseFailure (Bash) hook: record a 1Password signer
# failure so the PreToolUse hook can announce the next attempt. Never blocks the
# tool call (always exit 0).
#
# Must be registered on both events: a failed signed commit exits non-zero, which
# fires PostToolUseFailure (message in .error), not PostToolUse (output in
# .tool_response).
#
# Pairs with pre-notify-1password-approval.sh. The command regex below is
# duplicated in that file; change both together.

STATE="${TMPDIR:-/tmp}/1p-ssh-agent-fail"
SIGNER_ERROR='1Password: failed to fill whole buffer'

command -v jq >/dev/null 2>&1 || exit 0

input=$(cat)

# Only Bash tool calls.
[ "$(printf '%s' "$input" | jq -r '.tool_name // empty')" = "Bash" ] || exit 0

# Only commands that can raise a 1Password prompt. Reading .tool_input.command
# keeps the match off the description field.
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
printf '%s' "$cmd" | grep -Eq 'git +(commit|push|rebase|merge)|(^|[";&| ])op ' || exit 0

# An interrupt says nothing about the signer. Leave the marker as it is.
[ "$(printf '%s' "$input" | jq -r '.is_interrupt // false')" = "true" ] && exit 0

# Flatten every string in the response (success) or error (failure) rather than
# guessing which field holds stderr, so a schema change does not silently break
# the match. tool_input is excluded so the command text itself cannot match.
out=$(printf '%s' "$input" | jq -r '[(.tool_response, .error) | .. | strings] | join("\n")')

if printf '%s' "$out" | grep -qF "$SIGNER_ERROR"; then
  : > "$STATE"
elif printf '%s' "$out" | grep -qF 'failed to write commit object'; then
  # Signer failed for an unstated reason. Not attributable to 1Password, so
  # neither set nor clear the marker.
  :
else
  # A signing command that did not fail this way. Streak over.
  rm -f "$STATE"
fi

exit 0
