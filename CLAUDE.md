# Global instructions

Personal instructions that apply to every project on this machine.

Standing rules live as one file per rule in `rules/`, which Claude Code loads
automatically alongside this file. Do not duplicate them here - add a new
`rules/<topic>.md` instead, so each rule stays independently readable and
diffable.

Keep this file for instructions that are genuinely global and do not fit a
single named rule. Project-specific instructions belong in that project's own
`CLAUDE.md`, and machine-specific settings belong in
`~/.claude/settings.local.json` (untracked).
