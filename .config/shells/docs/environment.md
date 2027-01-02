# 🌍 Environment

Everything here is in [`shell/env`](../shell/env), which every stage builds on.

## Variables

| Variable | Value |
| --- | --- |
| `XDG_CONFIG_HOME` | `~/.config` |
| `XDG_CACHE_HOME` | `~/.cache` |
| `XDG_DATA_HOME` | `~/.local/share` |
| `XDG_STATE_HOME` | `~/.local/state` |
| `XDG_LOCAL_HOME` | `~/.local`; not part of the XDG standard |
| `LIBSH` | The directory of the [library for scripts](library.md) |
| `ENV`, `BASH_ENV` | What `sh` and `bash` load; see [Startup files](startup.md) |
| `HOST`, `HOSTNAME` | The name of the machine |
| `EDITOR`, `VISUAL` | `zvim` |
| `BROWSER` | `chromium` |
| `PAGER` | `less -r` |
| `INPUTRC` | `~/.config/inputrc` |
| `DEV_CACHE_DIR` | Where pnpm and Jest keep their caches: `~/.cache`, unless set before |
| `FJ_FALLBACK_HOST` | The host `fj` uses outside a repository |
| `PIPENV_VENV_IN_PROJECT` | `1`: Pipenv puts the virtualenv in the project |
| `NAME` | The author's name: change it |

To change one on a single machine, use `shell/local.env`; see
[Installation](install.md#settings-for-one-machine). It loads after the editor
and the other defaults, so it can replace them, and before `$PATH`.

> [!CAUTION]
> Keep passwords and tokens out of these files. Every program you start can read
> an exported variable.

## `$PATH`

From first to last:

1. `~/bin`, `~/bin/jira`, `~/bin/statusbar`
2. `~/.local/bin`
3. What the system had set
4. `~/.cargo/bin`, and the `GOBIN` of Go, if `go` is installed

The current directory is removed if something added it, so a program there runs
only as `./program`. `~/lib` is first in `LD_LIBRARY_PATH`, and `~/include` in
`CPATH`.

## Editing a list

[`shell/env_functions`](../shell/env_functions) has the functions that build
these lists. They work on any variable with `:` between its entries, and use
`PATH` when you name none:

```sh
pathprepend "$HOME/tools/bin"        # First in $PATH
pathappend /opt/lib LD_LIBRARY_PATH  # Last in another list
pathremove "$HOME/tools/bin"         # Gone, wherever it was
```

A directory that is already in the list moves, so it is never there twice. They
do not check that it exists.

`ssource FILE` loads a file if it is there, and succeeds either way. The
configuration uses it for everything optional.

These functions are there at a prompt and in the startup files. An `sh` script
does not get them.
