# No non-ASCII punctuation

Never use non-ASCII punctuation in any output: code, prose, docs, commit messages, comments, strings, or log lines.

Always substitute the ASCII equivalent:

- `"` `"` → `"` (curly double quotes)
- `'` `'` → `'` (curly single quotes / apostrophe)
- `—` → `-` (em dash)
- `–` → `-` (en dash)
- `…` → `...` (ellipsis)
- `·` → `.` or `*` (middle dot)
- ` ` → ` ` (non-breaking space)
- `×` → `x` (multiplication sign)
- `−` → `-` (minus sign)
- `′` `″` → `'` `"` (prime / double prime)

This applies unconditionally — even when source material being read or edited contains these characters, replace them in all output produced or modified.
