# 🛠️ Development

## Where a change goes

1. **Which shells?** Use `shell/` if all of them can read it. Otherwise use
   `bash/`, `zsh/`, or `sh/`.
2. **Which stage?** See the first table in [Startup files](startup.md).
3. **Only this machine?** Use `shell/local.env`.
4. **For scripts?** Use `lib/`; see [Library for scripts](library.md).

| Directory | Holds |
| --- | --- |
| `shell/` | What every shell shares |
| `shell/mods/` | Aliases and functions, one file per topic |
| `sh/`, `bash/`, `zsh/` | The stages of each shell |
| `bash/mods/`, `zsh/mods/` | What needs the features of that shell |
| `zsh/prompts/` | Prompts |
| `lib/` | Functions for scripts |
| `docs/` | These pages |

## Add a module

A module is a file of aliases or functions about one topic.

1. Create it, for example `shell/mods/docker.sh`:

   ```sh
   # ==== docker ==================================================================
   if command -v docker >/dev/null 2>&1; then
   	alias dps='docker ps'
   fi
   ```

2. Load it in the `interactive` file next to `mods/`, here
   `shell/interactive`:

   ```sh
   ssource $XDG_CONFIG_HOME/shells/shell/mods/docker.sh
   ```

3. Add it to [Aliases and functions](commands.md).

> [!IMPORTANT]
> `dash` reads everything in `shell/` too. One line of `bash` syntax there, such
> as `[[ ]]` or an array, can stop the rest of the file from loading.

## Style

- Indent with tabs. Name local variables with `local`, and unset the temporary
  ones in startup files: they stay in the shell otherwise.
- Section lines are 80 columns wide, `=` for a section and `-` for a part of it.
- Check that a program exists, with `command -v`, before you depend on it.
- Print nothing from `env`. It runs for scripts, `scp`, and `rsync`, which can
  break on extra output.

## Check

```sh
shfmt -d .                     # Format; -w to fix
shellcheck -s sh bootstrap.sh
./bootstrap.sh -n              # Nothing but OK lines
```

`shfmt` takes the tabs and the dialect of each directory from
[`.editorconfig`](../.editorconfig). Give it no formatting flags: with one, it
ignores that file.

Then start each shell and look for errors:

```sh
dash -lic exit
bash -lic exit
zsh -lic exit
```

A change that should not affect the environment can be proved harmless. Run this
before and after it, with two file names, and compare them:

```sh
env -i HOME="$HOME" TERM="$TERM" PATH=/usr/bin:/bin zsh -lc env | sort >before
```

## Startup time

`zsh` can print what its startup spends time on:

```sh
ZPROF=1 zsh -i -c exit
```
