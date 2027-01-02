# 🔄 Startup files

Each shell reads different files when it starts, under different rules. This
configuration gives every shell the same four stages, and keeps what they share
in `shell/`.

| Stage | Runs for | Put here |
| --- | --- | --- |
| `env` | Every shell, where possible | Variables, `$PATH` |
| `login` | Login shells | What runs once per session, such as `ssh-agent` |
| `interactive` | Shells with a prompt | Aliases, functions, the prompt |
| `logout` | The end of a login shell | Cleaning up |

`bash/env`, `sh/env`, and `zsh/env` load `shell/env` first, then add their own
parts. The other stages work the same way.

## Which files load

The stages, in the order they run:

| Shell | Starts from | Stages |
| --- | --- | --- |
| `zsh`, login with a prompt | `~/.zshenv`, `~/.zshrc`, `~/.zlogin` | `env`, `interactive`, `login` |
| `zsh`, with a prompt | `~/.zshenv`, `~/.zshrc` | `env`, `interactive` |
| `zsh` script | `~/.zshenv` | `env` |
| `bash`, login with a prompt | `~/.bash_profile` | `env`, `login`, `interactive` |
| `bash`, with a prompt | `~/.bashrc` | `env`, `interactive` |
| `bash` script | `$BASH_ENV`, if set | `env`, or nothing |
| `sh`, login with a prompt | `~/.profile`, `$ENV` | `env`, `login`, `interactive` |
| `sh`, with a prompt | `$ENV`, if set | `interactive` |
| `sh` script | Nothing | None |

`sh` here means `dash`. `logout` runs when a login `zsh` or `bash` ends; `dash`
has no file for it.

> [!NOTE]
> `zsh` runs `interactive` before `login`, and `bash` after it. Do not let one
> of these two stages depend on the other.

## What scripts get

A script is a new process. It inherits the exported variables of the shell that
started it, such as `$PATH`, but never its functions or aliases.

- `shell/env` exports `BASH_ENV` and `ENV`, which tell `bash` scripts and
  interactive `sh` shells what to load.
- A login `bash` empties `BASH_ENV` once its environment is ready, so the `bash`
  scripts it starts do not build the same environment again.
- An `sh` script loads nothing. To use functions in one, see
  [Library for scripts](library.md).

Programs that do not start from your shell, such as cron jobs, get none of this.

## At login

`shell/login` runs once per session:

1. On a Linux console, it loads the color theme, if there is one.
2. It links the cache of Jest to `$DEV_CACHE_DIR/jest`, since Jest ignores the
   XDG directories.
3. It starts an `ssh-agent` if none answers, on a fixed socket, so that later
   logins find the same one.

`shell/logout` clears the screen when the outermost shell ends, and stops the
`ssh-agent` only if that shell started it.
