#!/usr/bin/env bash
#
# Link this repo's Claude Code configuration into ~/.claude.
#
# Each tracked entry is symlinked individually rather than replacing ~/.claude
# wholesale, because Claude Code writes runtime state (projects/, sessions/,
# shell-snapshots/, history.jsonl, .credentials.json) into the same directory.
#
# Safe to re-run: correct links are left alone, and anything real that is in the
# way is moved aside to <name>.bak-<timestamp> before the link is created.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
STAMP="$(date +%Y%m%d-%H%M%S)"

ENTRIES=(
  CLAUDE.md
  settings.json
  agents
  commands
  hooks
  rules
  skills
)

link() {
  local name="$1"
  local src="$REPO_DIR/$name"
  local dest="$CLAUDE_DIR/$name"

  if [ ! -e "$src" ]; then
    printf 'skip   %s (not present in repo)\n' "$name"
    return
  fi

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    printf 'ok     %s\n' "$name"
    return
  fi

  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak-$STAMP"
    printf 'backup %s -> %s.bak-%s\n' "$name" "$name" "$STAMP"
  fi

  ln -s "$src" "$dest"
  printf 'link   %s\n' "$name"
}

mkdir -p "$CLAUDE_DIR"
chmod +x "$REPO_DIR"/hooks/*.sh 2>/dev/null || true

for entry in "${ENTRIES[@]}"; do
  link "$entry"
done

printf '\nLinked into %s\n' "$CLAUDE_DIR"
