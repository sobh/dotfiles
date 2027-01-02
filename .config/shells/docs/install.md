# 🚀 Installation

## Requirements

`bootstrap.sh` needs a POSIX `sh` and `readlink`. The configuration uses the
programs below when they are installed, and works without them unless noted.

| Program | For |
| --- | --- |
| `trash` | `rm`, which is an alias of it: without it, `rm` fails at a prompt |
| `eza` or `lsd`, `bat`, `rg` | Listing, showing, and searching files |
| `fzf` | Searching history and files, and `awsp` |
| `direnv` | Variables per project |
| `fnm` | Node.js versions |
| `broot` | `br` |
| `zsh-syntax-highlighting` | Colors while typing in `zsh`, on Linux and OpenBSD |

A few names come from the author's dotfiles and are not in this repository:
`load_console_colors`, which runs at login on a Linux console only if the color
theme is there too, `scopy` and `spaste`, behind two aliases, and the editor
`zvim`, the value of `$EDITOR`.

## Install

Clone the repository anywhere, then run `bootstrap.sh` from the clone:

```sh
git clone https://github.com/sobh/shells.git
cd shells
./bootstrap.sh -n # Show what it would do
./bootstrap.sh    # Link everything; stops if a file is in the way
```

If you already have a `~/.zshrc` or another startup file, it changes nothing and
lists what is in the way. To move those files to a backup and go on:

```sh
./bootstrap.sh -b
```

Backups go to a new directory in `~/.local/state/shells/backup/` each time.
Running `bootstrap.sh` again is safe. Open a new terminal to use the result.

> [!IMPORTANT]
> The links point into the clone, so keep it where it is. If you move it, run
> `bootstrap.sh -b` again from the new place.

## What it links

| Link in `~` | To |
| --- | --- |
| `.config/shells` | The clone |
| `.profile` | `sh/profile` |
| `.bash_profile`, `.bashrc`, `.bash_logout` | `bash/bash_profile`, `bash/bashrc`, `bash/logout` |
| `.zshenv`, `.zshrc`, `.zlogin`, `.zlogout` | `zsh/env`, `zsh/interactive`, `zsh/login`, `zsh/logout` |
| `.local/bin/include.sh` | `lib/include.sh`; see [Library for scripts](library.md) |
| `.config/fish`, `.config/nushell` | `fish/` and `nushell/`, only where they exist |

Git ignores `fish/` and `nushell/`, because those programs write most of what is
in them. A new clone has neither.

## Settings for one machine

Put them in `shell/local.env`. Git ignores it, and every shell loads it:

```sh
# ~/.config/shells/shell/local.env
export EMAIL=me@example.org
```

It loads before `$PATH` is built. See [Environment](environment.md).

## Update

The files are links, so a pull is enough. Run `bootstrap.sh` after it, in case
there is a new link:

```sh
cd ~/.config/shells
git pull
./bootstrap.sh
```

## Remove

Delete the links in the table above, then move your old files back from
`~/.local/state/shells/backup/`. Nothing else is installed.
