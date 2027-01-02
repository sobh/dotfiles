# 💬 Interactive shells

## Prompts

| Shell | Shows |
| --- | --- |
| `zsh` | The vi mode, the host over SSH, the directory, and background jobs. `:(` on the right after a command fails |
| `bash` | The directory and background jobs |
| `sh` | Its own prompt, unchanged |

The `zsh` prompt is [`zsh/prompts/sobh.zsh`](../zsh/prompts/sobh.zsh). In long
paths, the symbol moves to a line of its own. The `%` becomes a red `#` for
root.

Two others are in `zsh/prompts/`, not in use: `starship.zsh`, which needs
[Starship](https://starship.rs), and `common.zsh`. To switch, change the
`ssource` line in the prompt section of
[`zsh/interactive`](../zsh/interactive).

## `zsh`

### Vi mode

The line editor uses vi keys, and each line starts in insert mode. The cursor is
a beam in insert mode and a block in normal mode, and the prompt shows `[I]` or
`[N]`.

### History

The last 100,000 commands are in `~/.cache/zsh_history`, shared between open
shells and without duplicates. Start a command with a space to keep it out.

### Completion

Tab also expands an alias. The list of completions is cached in
`~/.cache/zcompdump` and rebuilt once a day, to start faster.

Programs generate their own completions, so Git ignores them. To add or update
one, with `jira` as the example:

```sh
mkdir -p ~/.config/shells/zsh/completions
jira completion zsh >~/.config/shells/zsh/completions/_jira
command rm -f ~/.cache/zcompdump
```

Then open a new shell.

## Integrations

Each loads only if the program is installed.

| Program | `bash` | `zsh` | `sh` |
| --- | --- | --- | --- |
| `direnv` | Yes | Yes | No |
| `fzf` | Yes | Yes | No |
| `broot` (`br`) | Yes | Yes | No |
| `aws` completion | No | Yes | No |
| `zsh-syntax-highlighting` | No | Yes | No |
| `fnm` | Follows `cd` | Follows `cd` | Keeps the version it started with |

## When the directory changes

In `bash` and `zsh`:

- The terminal learns the new directory (OSC 7), so that a new window can open
  in the same place.
- `$JIRA_ISSUE` is set from the path. In `~/trees/app/ABC-123-search` it is
  `ABC-123`, and it is unset when you leave. The shell prints each change.

## Manual pages

`less` shows manual pages in color, through the `LESS_TERMCAP_` variables. This
works in `bash` and `zsh`.
