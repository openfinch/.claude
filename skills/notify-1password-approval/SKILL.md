---
name: notify-1password-approval
description: Speak a short macOS text-to-speech alert ("1Password prompt awaiting approval") right before running any command that triggers a 1Password biometric/thumbprint prompt - a signed git commit, an SSH-authenticated git push, or an `op` CLI call. Use so the user knows to approve the prompt instead of letting it time out.
---

# Notify: 1Password approval pending

Some repos sign git commits with an SSH key held in 1Password, so `git commit`
(and SSH-authenticated `git push`) block on a 1Password biometric prompt. When
the prompt is not approved in time the command fails with
`1Password: failed to fill whole buffer` / `fatal: failed to write commit object`.

Before running any command that will trigger a 1Password prompt, announce it so
the user can approve in time:

```sh
say "1Password prompt awaiting approval"
```

Guidance:

- Run `say` in the same step, immediately before the triggering command, e.g.
  `say "1Password prompt awaiting approval"; git commit -F msg.txt`.
- Keep the spoken text exactly `1Password prompt awaiting approval` - short and
  standardised so it is instantly recognisable.
- Applies to: signed `git commit` / `git commit --amend`, commit-creating
  `git rebase` or `git merge`, SSH-authenticated `git push`, and `op` CLI calls.
- macOS only (`say` is built in). Skip on non-macOS hosts.
- Give the triggering command a generous timeout. If it still fails with the
  buffer error, retry once, then ask the user to unlock 1Password or offer
  `--no-gpg-sign`.
```
