# dotclaude

Version-controlled Claude Code configuration, symlinked into `~/.claude`.

## Install

```sh
git clone <this-repo> ~/Work/Personal/dotclaude
cd ~/Work/Personal/dotclaude
./install.sh
```

`install.sh` is idempotent. Anything already in place that is not the expected
symlink is moved to `<name>.bak-<timestamp>` before linking, so re-running it is
safe and never destroys existing config.

## What is tracked

| Entry          | Purpose                                                       |
| -------------- | ------------------------------------------------------------- |
| `CLAUDE.md`    | Global instructions applied to every project                   |
| `settings.json`| Global settings: hooks, notification preferences               |
| `rules/`       | One standing rule per file, loaded alongside `CLAUDE.md`       |
| `skills/`      | Personal skills, each a directory with a `SKILL.md`            |
| `commands/`    | Slash commands, one Markdown file per command                  |
| `hooks/`       | Hook scripts referenced by `settings.json`                     |
| `agents/`      | Personal subagent definitions                                  |

## What is deliberately not tracked

Claude Code writes runtime state into `~/.claude` next to the tracked entries.
None of it belongs in version control, and some of it is sensitive:

- `.credentials.json`, `~/.claude.json` and its backups - auth tokens and MCP
  server credentials.
- `projects/`, `sessions/`, `todos/`, `history.jsonl` - conversation transcripts
  and session state.
- `backups/`, `file-history/`, `session-env/`, `shell-snapshots/`, `ide/` -
  caches and scratch state.
- `settings.local.json` - machine-specific settings that should differ per
  machine.

Because entries are symlinked individually rather than replacing `~/.claude`
wholesale, this state simply stays where Claude Code puts it and is never seen
by git. The `.gitignore` repeats the same list as a second line of defence.

## Conventions

**Portable paths.** Anything in `settings.json` that points at a script uses
`$HOME`, never a hardcoded `/Users/<name>` path, so the repo works on any
machine.

**Global settings stay global.** A hook that only makes sense inside one project
belongs in that project's `.claude/settings.json`, referenced through
`$CLAUDE_PROJECT_DIR`, not here. A project-specific hook installed globally
fires in every session and breaks on any machine that lacks that checkout.

**Machine-specific settings go in `settings.local.json`.** That file is
untracked and merges over `settings.json`, so per-machine differences never
create merge conflicts in the shared config.

**One rule per file.** Add `rules/<topic>.md` rather than growing `CLAUDE.md`,
so each rule stays independently readable, diffable, and easy to remove.

## Adding to the repo

New config is created directly inside the repo, then linked if it is a new
top-level entry:

```sh
# A new rule or command needs no install step - the parent dir is already linked.
$EDITOR rules/my-new-rule.md

# A new top-level entry does.
mkdir output-styles
./install.sh
```

Add the entry's name to the `ENTRIES` array in `install.sh` so a fresh machine
picks it up.
