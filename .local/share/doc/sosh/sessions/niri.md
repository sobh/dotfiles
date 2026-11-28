# 🪟 niri session

sosh runs on [niri](https://github.com/niri-wm/niri), a scrollable-tiling
Wayland compositor. Windows open as columns on an endless horizontal strip, so
opening one never squeezes the others. The setup is ported from dwm: the same
`Mod` keys where they still make sense, the same dwmblocks scripts in the bar.

## 🚀 Starting the session

Log in on a console and run:

```sh
startw niri
```

niri is the default, so plain `startw` works too.
[`startw`](../../../../../bin/startw) is the Wayland counterpart of `sx` with
`~/.config/sx/sxrc`. It refuses to run inside a graphical session, then:

1. Sets `WM=niri`, `XDG_SESSION_TYPE=wayland`, `XDG_CURRENT_DESKTOP=niri`,
   `TERMINAL=foot`, `MENU=tmenu`, and `UI_ICON`.
2. Loads `~/.config/hosts/default/wayland`, `~/.config/os/$(uname -s)/wayland`,
   then `~/.config/hosts/<host>/wayland`, later files winning: `DPI`,
   `UI_FONT_SIZE`, `QT_SCALE_FACTOR` (see [Hosts](../setup/hosts.md)).
3. Sets `GDK_DPI_SCALE` to `DPI / 96`, so GTK 3 text is sized as under X (see
   [Scaling on Wayland](../desktop/fonts.md#-scaling-on-wayland)).
4. Exports `UI_FONT` and runs `ui-font apply`, so the bar and notifications
   find their font files.
5. Links the host's `niri.kdl` to `~/.local/state/hosts/niri.kdl`, which
   [`config.kdl`](../../../../../.config/niri/config.kdl) includes: niri can't
   use the host name in an include path.
6. Replaces itself with `niri`; quitting niri returns to the console.

To keep niri's log for debugging:

```sh
startw niri 2> ~/.cache/niri.log
```

niri then starts Waybar, dunst, `nm-applet --indicator`, a foot server, the
wallpaper (swaybg), a watcher that refreshes the bar's keyboard block on
layout changes, and `solo` (see [Window widths](#-window-widths)). X11 apps
run through xwayland-satellite, which niri starts on demand.

Terminals share one foot process: `Mod+Return` runs `terminal`, which opens
windows with `footclient` while the server runs, passing the theme's
background along, and falls back to a standalone `foot` otherwise.

> [!TIP]
> niri reloads [`config.kdl`](../../../../../.config/niri/config.kdl) and its
> includes as soon as they change. Check an edit with `niri validate`.

## ⌨️ Key bindings

`Mod` is the Super key. `Mod+Shift+/` shows all bindings in niri's overlay.

The bindings are in the `binds` block of
[`config.kdl`](../../../../../.config/niri/config.kdl); niri applies an edit
as soon as it is saved. sway has the same keys in its own config. Update
these tables by hand when the bindings change.

### General

| Key | Action |
| --- | --- |
| `Mod+Shift+/` | Show all key bindings |
| `Mod+Return` | Open a Terminal |
| `Mod+Space` | Launch an Application |
| `Mod+Ctrl+Space` | Run a Program |
| `Mod+Ctrl+Shift+Space` | Pick a Theme |
| `Mod+Ctrl+B` | Next Background |
| `Mod+Ctrl+Shift+B` | Pick a Background |
| `Mod+G` | Insert a Glyph |
| `Mod+/` | Find a Window |
| `Mod+Ctrl+/` | Find a Workspace |
| `Mod+B` | Toggle the Bar |
| `Mod+Q` | Close the window |
| `Mod+Ctrl+Q` | Quit (asks first) |
| `Mod+Escape` | Let an app grab the shortcuts, or take them back |
| `Mod+Shift+P` | Turn the monitors off until the next input |

### Layout

| Key | Action |
| --- | --- |
| `Mod+M` | Maximize the column (dwm's monocle) |
| `Mod+Shift+F` | Fullscreen |
| `Mod+Ctrl+F` | Float or tile the window |
| `Mod+F` | Switch focus between floating and tiled windows |
| `Mod+W` | Show the column's windows as tabs |
| `Mod+C` | Center the column |
| `Mod+R` | Cycle column widths |
| `Mod+Shift+R` | Cycle column widths backwards |
| `Mod+Ctrl+R` | Reset the window height |

### Focus

| Key | Action |
| --- | --- |
| `Mod+H`, `Mod+Left` | Focus the column to the left |
| `Mod+J`, `Mod+Down` | Focus the window below |
| `Mod+K`, `Mod+Up` | Focus the window above |
| `Mod+L`, `Mod+Right` | Focus the column to the right |
| `Mod+Home` | Focus the first column |
| `Mod+End` | Focus the last column |
| `Mod+I`, `Mod+,` | Focus the monitor on the left |
| `Mod+O`, `Mod+.` | Focus the monitor on the right |
| `Mod+Tab` | Go to the previous workspace |
| `Mod+0` | Overview of all workspaces |

### Shifting

| Key | Action |
| --- | --- |
| `Mod+Shift+H`, `Mod+Shift+Left` | Move the column left |
| `Mod+Shift+J`, `Mod+Shift+Down` | Move the window down |
| `Mod+Shift+K`, `Mod+Shift+Up` | Move the window up |
| `Mod+Shift+L`, `Mod+Shift+Right` | Move the column right |
| `Mod+Shift+I`, `Mod+Shift+,` | Move the column to the monitor on the left |
| `Mod+Shift+O`, `Mod+Shift+.` | Move the column to the monitor on the right |
| `Mod+[` | Pull the window into the column on the left, or push it out |
| `Mod+]` | Pull the window into the column on the right, or push it out |

### Resize

| Key | Action |
| --- | --- |
| `Mod+-` | Change the column width by -10% |
| `Mod+=` | Change the column width by +10% |
| `Mod+Shift+-` | Change the window height by -10% |
| `Mod+Shift+=` | Change the window height by +10% |

### Workspaces

| Key | Action |
| --- | --- |
| `Mod+1`–`Mod+9` | Go to workspace N |
| `Mod+Shift+1`–`Mod+Shift+9` | Move the column to workspace N |
| `Mod+Page_Down`, `Mod+WheelScrollDown` | Go to the workspace below |
| `Mod+Page_Up`, `Mod+WheelScrollUp` | Go to the workspace above |
| `Mod+Shift+Page_Down` | Move the column to the workspace below |
| `Mod+Shift+Page_Up` | Move the column to the workspace above |

### Volume

| Key | Action |
| --- | --- |
| `XF86AudioLowerVolume` | Volume down |
| `XF86AudioRaiseVolume` | Volume up |
| `XF86AudioMute` | Mute or unmute |

### Brightness

| Key | Action |
| --- | --- |
| `XF86MonBrightnessUp` | Brightness up |
| `XF86MonBrightnessDown` | Brightness down |

### Screenshots

| Key | Action |
| --- | --- |
| `Print` | Screenshot of the monitor |
| `Mod+Print` | Screenshot of the window |
| `Ctrl+Print` | Screenshot of a region |

### Notifications

| Key | Action |
| --- | --- |
| `Mod+N` | Close all notifications |
| `Mod+Ctrl+N` | Toggle do-not-disturb |


niri's workspaces are dynamic and per monitor: there is always one empty
workspace at the bottom, and `Mod+N` goes to the Nth one on the focused
monitor. Screenshots are copied to the clipboard and saved to
`~/screenshots/`.

## 🪟 Window widths

New windows open at half the screen width, except a window that is alone
among the tiled windows on its workspace: it opens at full width.
[`scripts/solo`](../../../../../.config/niri/scripts/solo), started with the
session, watches
niri's events and widens it, so it may show at half width for a moment first.
When a second tiled window opens beside it, it shrinks back to half width, so
both fit on screen. Other windows keep their width; `Mod+R` cycles the widths.
The half width in `solo` matches `default-column-width` in `config.kdl`:
change both together.

## 🧰 niri scripts

Scripts that talk to niri live in
[`~/.config/niri/scripts/`](../../../../../.config/niri/scripts/), and
`config.kdl` runs them by path:

| Script | Does |
| --- | --- |
| `pick window` (`Mod+/`) | Pick an open window in tmenu and focus it |
| `pick workspace` (`Mod+Ctrl+/`) | Pick a workspace on any monitor and focus it |
| `solo` | Started with the session: full width for a window alone on its workspace (see [Window widths](#-window-widths)) |

## 🖱️ Pointer

- Focus follows the mouse, but only onto windows already fully on screen, so
  the view does not scroll under a passing pointer.
- Focusing a window from the keyboard moves the pointer onto it.
- The pointer hides while typing and after 5 seconds without movement.

## 🧩 Shared desktop pieces

The session uses the desktop pieces documented on their own:

- [Bar](../desktop/bar.md): Waybar with the dwmblocks scripts
- [Menus and pickers](../desktop/menus.md): `menu`, tmenu, and fuzzel
- [Themes](../desktop/themes.md) and [fonts](../desktop/fonts.md)

## 🖥️ Monitors

Outputs are configured per host in `~/.config/hosts/<host>/niri.kdl`, ported
from the host's [xrandr script](../setup/hosts.md#display-layout); hosts
without one get niri's automatic layout. Two rules to keep in mind when
porting:

- niri's `scale` is the inverse of `xrandr --scale`: xrandr enlarges the
  desktop, niri shrinks it. `xrandr --scale 1.2` becomes `scale 0.83333`.
- niri's `transform` turns counter-clockwise: `"270"` is xrandr's
  `--rotate right`.

List the connected outputs and their logical sizes with `niri msg outputs`.
