---
name: tasks
description: >-
  Read, add, or update the user's work tasks in Taskwarrior, including Jira
  issues synced by bugwarrior.
---

# ✅ Work tasks

Work tasks live in Taskwarrior (`task`, v3). Jira issues assigned to the user
are imported by bugwarrior, tagged `jira`, into the project set by
`project_template` in `~/.config/bugwarrior/bugwarrior.toml`.

## 📥 Read

- Sync Jira first when freshness matters: `bugwarrior-sync -- --quiet`
  (checks the token first; plain `bugwarrior pull` can close every task).
- Read with JSON, not reports: `task status:pending export`. Narrow with
  filters, e.g. `task +jira status:pending export`.
- Jira fields are UDAs: `jiraid`, `jirasummary`, `jirastatus`, `jiraurl`.

## ✏️ Change

- Add local tasks with `task add project:<name> [priority:H|M|L]
  [due:<date>] <description>`; prefix filter-like words with `--`.
- Refer to tasks by `uuid` from the export; numeric IDs change.
- Do not edit or close `+jira` tasks to change Jira: the next pull overwrites
  them. Update the Jira issue instead, then pull.
- Add `rc.confirmation=off` only for changes the user requested.
