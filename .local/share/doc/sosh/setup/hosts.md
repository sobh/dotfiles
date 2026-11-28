# 🖥️ Hosts

Settings that belong to a machine, not to the desktop as a whole, live in
[`~/.config/hosts/`](../../../../../.config/hosts/), one directory per host:

```text
~/.config/hosts/
├── default/          # fallback for any host
│   ├── niri.kdl
│   ├── wayland
│   └── xinitrc
├── allinone/
│   ├── niri.kdl      # niri outputs (display layout)
│   ├── wayland       # Wayland session environment
│   ├── xinitrc       # X session environment
│   ├── xrandr        # X display layout
│   └── ddcci
├── t430 -> allinone  # another name for the same settings
└── thinkpad-t420/
```

The directory is picked by host name: `$HOST`, or `uname -n` when it is
unset. A symlink gives one set of settings several names.

## 📄 Files

### `wayland` and `xinitrc`

Shell files of `export` lines for the Wayland and X sessions:

```sh
export DPI=120
export UI_FONT_SIZE=12
export QT_SCALE_FACTOR=1.4
```

| Variable | Used for |
| --- | --- |
| `UI_FONT_SIZE` | UI font size, read by [`ui-font`](../desktop/fonts.md) |
| `DPI` | X resources (`Xft.dpi`, through `loadxresources`) and HiDPI choices |
| `QT_SCALE_FACTOR` | Qt application scaling |
| `SWAY_I3_STATUS_CMD` | Status command for the sway and i3 bars |

`default/` is loaded first and the host's file second, so a host only lists
what differs.

| Reader | Loads |
| --- | --- |
| [`startw`](../../../../../bin/startw) | `default/wayland`, the OS file in `~/.config/os/`, then `<host>/wayland` |
| [`sxrc`](../../../../../.config/sx/sxrc) | `default/xinitrc`, the OS file in `~/.config/os/`, then `<host>/xinitrc` |
| [`ui-font`](../../../../../bin/ui-font) | Only the `UI_FONT_SIZE` line, without running the file |

> [!WARNING]
> The session launchers source these files, so a host file may run commands:
> `thinkpad-t420/xinitrc` sets up the OpenBSD touchpad with `xinput`. Keep
> anything that must not run under Wayland in `xinitrc`.

### Display layout

`xrandr` is an executable script that arranges the monitors under X. `sxrc`
runs it two seconds after start, once the driver has listed the modes.

Under niri, `niri.kdl` holds the host's `output` blocks, translated from its
`xrandr` script. niri cannot use the host name in an include path, so
`startw` links the host's file, or `default/niri.kdl` when there is none,
to `~/.local/state/hosts/niri.kdl`, which
[`config.kdl`](../../../../../.config/niri/config.kdl) includes:

```kdl
output "Samsung Electric Company U28E590 HTPH900025" {
    mode "3840x2160"
    scale 1.25
    position x=1296 y=0
}
```

Match outputs by the "make model serial" name from their EDID, as printed by
`displays` or `niri msg outputs`, rather than by connector (`DP-1`): the name
follows the monitor to any port, while a connector name belongs to the port
and another machine's built-in screen is also `eDP-1`.

`default/niri.kdl` configures nothing, so on an unknown host niri picks each
output's mode, scale, and position by itself. See the Monitors section of
[niri session](../sessions/niri.md) for translating an xrandr layout.

### `ddcci`

Names the DDC/CI device of an external monitor (`ddcci8` on `allinone`). No
script in the repository reads it at the moment.

## ➕ Adding a host

1. Find the host name:

   ```sh
   uname -n
   ```

2. List its displays, with the names niri uses, from any console or session:

   ```sh
   displays
   ```

3. Create its directory with only the values that differ from `default/`,
   or link it to an existing host:

   ```sh
   mkdir ~/.config/hosts/newhost
   printf 'export UI_FONT_SIZE=14\n' > ~/.config/hosts/newhost/wayland
   # or
   ln -s allinone ~/.config/hosts/newhost
   ```

4. Start a new session, or run `ui-font apply` if only the font size changed.
