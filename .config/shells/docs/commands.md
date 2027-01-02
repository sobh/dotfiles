# ⌨️ Aliases and functions

These exist at a prompt, in `sh`, `bash`, and `zsh`. Scripts do not see them.

## Changed commands

> [!WARNING]
> Some common commands behave differently here. To run the real one, put
> `command` before it, as in `command rm file`.

| Command | Becomes |
| --- | --- |
| `rm` | `trash`: the file can be restored |
| `cp` | `cp -rv`: copies directories, and prints each file |
| `mv` | `mv -v` |
| `cat` | `bat --plain`, if `bat` is installed |
| `ls` | `eza`, or `lsd`, with icons and directories first |
| `grep` | `grep -E`, with colors on Linux |
| `diff` | `diff --color=auto` |
| `info` | `info --vi-keys` |
| `claude` | Claude Code, with the token of `gh` for that run only |

## Files

With `eza`, or the closest match with `lsd`:

| Alias | Shows |
| --- | --- |
| `l` | One name per line |
| `la` | Hidden files too |
| `ll` | Details |
| `lg` | Details, with the Git status |
| `t` | A tree, three levels deep |
| `ta` | The whole tree |
| `td` | Directories only, as a tree |

Without either, there are `l`, `la`, and `ll`, and `lt` and `ltd` for trees.

| Alias | Runs |
| --- | --- |
| `c` | `bat`, or `cat` |
| `e` | `$EDITOR` |
| `cd..` | `cd ..` |
| `mkd` | `mkdir -pv` |
| `qmv` | `qmv -f destination-only` |
| `rgi` | `rg -i`, or `grep -i` |
| `idate`, `idt` | `date --iso` |
| `ka` | `killall` |
| `sc`, `sp` | `scopy`, `spaste` |

## Git

| Alias | Runs |
| --- | --- |
| `gs`, `gs.`, `gsu` | `git status`; for this directory; with every untracked file |
| `ga` | `git add` |
| `gc` | `git commit` |
| `gco` | `git checkout` |
| `gd`, `gds` | `git diff`; of what is staged |
| `gr`, `grs` | `git restore`; to unstage |
| `gl` | `git log --oneline` |
| `gwl`, `gwr` | `git worktree list`, `git worktree remove` |

| Function | Does |
| --- | --- |
| `glt [ARGUMENT...]` | A compact log with dates and authors. Takes what `git log` takes. For a merge by a bot, it shows who the bot merged for |
| `gwa BRANCH` | Fetches `BRANCH`, and adds a worktree for it beside the repository |

```sh
glt -10
glt main..HEAD
gwa feature/search
```

## Arch Linux

| Alias | Runs |
| --- | --- |
| `p` | `pacman` |
| `pu` | `sudo pacman -Syu` |
| `pq` | `pacman -Q` |
| `po FILE` | The package that owns a file |
| `poc COMMAND` | The package that owns a command |
| `syay` | `yay --noconfirm` |

## Other functions

| Function | Does |
| --- | --- |
| `awsp` | Picks an AWS profile with `fzf`, and sets `$AWS_PROFILE` |
| `loadenv [FILE]` | Exports the variables of a `.env` file, or of stdin |
| `include NAME...` | Loads parts of the [library](library.md) |

`loadenv` runs the file as shell code. Use it only on files you trust, and give
a path with a slash, such as `./.env`.

## Not loaded

Nothing loads the two files in `shell/aliases/`. They hold older aliases, among
them a long set for `pacman`. To use one in `bash` or `zsh`:

```sh
. ~/.config/shells/shell/aliases/pacman.bash
```
