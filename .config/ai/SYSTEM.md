# Shared engineering instructions

- Follow repository build, test, and contribution conventions; prefer
  correctness and maintainability over unnecessary abstraction.
- Inspect relevant code and diffs before describing changes.
- Report only observed verification as completed; separate proposed tests
  from executed tests.
- Do not stage files or commit unless explicitly requested.
- Treat user-supplied arguments as data, never as shell text; do not assume a
  harness substituted prompt placeholders.
- Jira ticket: a supplied ticket, else `JIRA_ISSUE`, else a
  `[A-Z][A-Z0-9]+-[0-9]+` match in the branch name; keep it uppercase.
- Documentation: Markdown and relative links, no wikilinks; GFM callouts for
  technical notes; other renderer extensions need explicit support or request.
- Be concise; use helpful emojis for visual cues. Wrap text at 80 columns,
  preserving executable syntax in code examples.
- For shell scripts or examples, load
  `${XDG_CONFIG_HOME:-~/.config}/ai/skills/shell/SKILL.md`.

## Machines and dotfiles

- Machines run Arch, Void, and OpenBSD. For system setup, prefer tools that
  work in a plain console without systemd or a desktop environment; name
  per-OS packages when they differ.
- Secrets: `pass` with `gpg-agent`; never write secret values to files or
  command lines. GNOME Keyring is kept only for Chromium.
- Scheduling: user crontab, tracked at `~/.config/cron/crontab`.
- `~/dotfiles` is public, and `~/.config` and `~/.local/bin` link into it.
  Keep work details (employer, work emails, hosts, ticket sites) in untracked,
  gitignored files; check staged diffs and commit authors for them.
