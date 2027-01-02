# 🩺 Troubleshooting

## `include.sh: not found`

`~/.local/bin` is not in `$PATH`, or the link is missing. Run `bootstrap.sh`
again. In a cron job, load it by its path; see
[Library for scripts](library.md#start-here).

## A change does nothing

Open a new shell: a running one has already read its files. For `env`, also
start the program that opens your terminals again, or log out and in. It passes
its old environment to each new window.

## A variable from `local.env` is missing

It needs `export`, or programs will not see it. Variables that `shell/env` sets
later, such as `FJ_FALLBACK_HOST`, replace yours.

## A command does something unexpected

It may be an alias, such as `rm` or `cp`:

```sh
type rm        # What it is
command rm -i file # The real one, this time
```

The full list is in [Aliases and functions](commands.md#changed-commands).

## `rm` fails

`rm` is an alias of `trash`. Install that, or remove the alias from
`shell/mods/core.sh`.

## A new `zsh` completion is not found

The cached list is up to a day old. Delete it, and open a new shell:

```sh
command rm -f ~/.cache/zcompdump
```

## The shell starts with an error

Find the line. This prints each one as it runs:

```sh
zsh -xic exit 2>&1 | tail -n 50
bash -xic exit 2>&1 | tail -n 50
```

To get a shell without this configuration, for repairs:

```sh
zsh -f
bash --norc --noprofile
```

## `bootstrap.sh` says a file is in the way

Something that is not its link has that name. Look at it first. Then `-b` moves
it to `~/.local/state/shells/backup/`, and links in its place.
