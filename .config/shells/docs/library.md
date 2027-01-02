# 📦 Library for scripts

Functions for your own scripts, in [`lib/`](../lib/). They work in `sh`, `bash`,
and `zsh`, and loading them prints nothing.

## Start here

```sh
#!/bin/sh
. include.sh
include log color

status_info 'Starting'
log_error 'No such file'
```

The first line loads `include`, and the second loads the files you name. A
script cannot inherit functions from your shell, so it always needs both.

`bootstrap.sh` links `include.sh` into `~/.local/bin`, and `.` searches `$PATH`.
Where `$PATH` lacks that directory, as in many cron jobs, write the whole path:

```sh
. "$HOME/.config/shells/lib/include.sh"
```

At a prompt, `include` is already there.

| File | Gives |
| --- | --- |
| [`include.sh`](#include) | `include` |
| [`log.sh`](#log) | Messages with a level |
| [`escape.sh`](#escape) | Styles and the 16 colors, as variables |
| [`color.sh`](#color) | The 256 colors and RGB, as functions |
| [`config.sh`](#config) | Reading and changing settings files |
| `demo.sh` | A script, not for loading: shows every style, color, and message |

```sh
~/.config/shells/lib/demo.sh
```

## include

`include NAME...` loads `NAME.sh` for each name. If one is missing, it prints an
error and returns 1, so a script with `set -e` stops there.

It loads from `$LIBSH`, or from `~/.config/shells/lib` when that is not set. Set
`LIBSH` to use a copy of the library somewhere else.

To add a file of your own, put `NAME.sh` in `lib/`, and `include NAME` finds it.

## log

Two families, each with the same five levels:

| Level | To stdout | To stderr, with its origin |
| --- | --- | --- |
| `INFO` | `status_info` | `log_info` |
| `WARNING` | `status_warning` | `log_warning` |
| `ERROR` | `status_error` | `log_error` |
| `SUCCESS` | `status_success` | `log_success` |
| `FAILURE` | `status_failure` | `log_failure` |

Use `status_` to talk to the person running the script, and `log_` for what you
will read later, or when stdout carries data. They print:

```text
INFO     | Starting
2027-01-02 14:05:09+0200 | ERROR    | backup.sh:12 | No such file
```

The level has a color on a terminal, and none in a file or a pipe.

For a level of your own, there are `status LEVEL MESSAGE...` and
`log SCRIPT LINE LEVEL MESSAGE...`:

```sh
status DRY-RUN 'Would copy 3 files'
log "$0" "$LINENO" DEBUG 'Cache is empty'
```

> [!NOTE]
> The `log_` names are aliases, because only an alias sees the line it is on. So
> put `include log` on a line of its own, before the first use. Inside a
> function, only `bash` gives the line in the file: `dash` and `zsh` count from
> the function, and `zsh` shows its name instead of the script's.

## escape

Variables with the ANSI sequences:

```sh
include escape
printf '%s\n' "${BOLD}${FG_BRI_RED}Stop${RESET} and read this"
```

- **Styles:** `BOLD`, `DIM`, `ITALIC`, `UNDERLINE`, `DOUBLE_UNDERLINE`, `BLINK`,
  `BLINK_RAPID`, `INVERSE`, `HIDE`, `STRIKE`. `RESET` ends everything.
  `RESET_BOLD` and the like end one style; `DOUBLE_UNDERLINE` ends with
  `RESET_UNDERLINE`.
- **Colors:** `FG_` for the text or `BG_` for the background, then `NOR_` or
  `BRI_` for normal or bright, then `BLACK`, `RED`, `GREEN`, `YELLOW`, `BLUE`,
  `MAGENTA`, `CYAN`, or `WHITE`. `FG_DEFAULT` and `BG_DEFAULT` go back.
- **Building your own:** `ESC` is the escape character, and `CSI` is that and
  `[`. Write `${ESC}[1m` with the braces: `zsh` reads `$ESC[1m` as an array.

If these names clash with yours, ask for an `E_` before each, except `ESC` and
`CSI`:

```sh
ESCAPE_PREFIX=true
include escape
printf '%s\n' "${E_BOLD}Title${E_RESET}"
```

Unlike `log`, these always print the sequences, even into a file. Check with
`[ -t 1 ]` first if that matters.

## color

| Function | Sets |
| --- | --- |
| `color_fg_256 NUMBER`, `color_bg_256 NUMBER` | A color of the palette, 0 to 255 |
| `color_fg_rgb RED GREEN BLUE`, `color_bg_rgb RED GREEN BLUE` | An exact color, each part 0 to 255 |
| `color_fg_reset`, `color_bg_reset` | The terminal's own color |
| `color_reset` | No color and no style |

With one number, the `rgb` functions give a gray.

```sh
include color
color_bg_rgb 0 90 160
color_fg_rgb 255
printf ' Ready '
color_reset
printf '\n'
```

## config

Reads and changes one setting in a file:

| Function | For lines such as |
| --- | --- |
| `cfg_get_key KEY [FILE]` | `key=value` |
| `cfg_set_key KEY VALUE [FILE]` | `key=value` |
| `cfg_get_def NAME [FILE]` | `#define NAME value` |
| `cfg_set_def NAME VALUE [FILE]` | `#define NAME value` |

```sh
include config
cfg_get_key gtk-theme-name ~/.config/gtk-3.0/settings.ini
cfg_set_key gtk-theme-name Adwaita ~/.config/gtk-3.0/settings.ini
```

- Setting a key that is not there adds it at the end of the file.
- With no `FILE`, they read stdin, and the `set` functions print the result.
- A missing file is an error: they print it, and return 1.
- Keys and values are plain text, not patterns.
- The file keeps its permissions, and a link stays a link.

> [!WARNING]
> They do not know sections such as `[Settings]`. A key that is in two sections
> is read from both and changed in both, and a new key goes in the last one.

## In another project

Each file works alone. To use one where this repository is not installed, copy
it there and load it by its path:

```sh
. ./lib/log.sh
```

The [license](../LICENSE), GPL-3.0-or-later, goes with it.

`local` is the one thing here that is not POSIX. `dash`, `bash`, `zsh`, and the
OpenBSD `sh` have it.
