# 🔄 Applying changes

Some programs notice a changed file by themselves; others need a reload
command, or read their settings only when they start.

| You changed | How to apply it |
| --- | --- |
| [`~/.config/niri/config.kdl`](../../../../.config/niri/config.kdl) | Nothing: niri reloads it automatically. Use `niri validate` to check for errors |
| `~/.config/hosts/<host>/niri.kdl` (outputs) | Nothing: niri also watches its included files |
| [`~/.config/waybar/`](../../../../.config/waybar/) `config.jsonc` or `style.css` | `pkill -SIGUSR2 -x waybar` |
| [`~/.config/theme/templates/`](../../../../.config/theme/templates/) | `theme set "$(theme current)"` |
| [`~/.config/ui-font`](../../../../.config/ui-font), or `UI_FONT_SIZE` in `hosts/<host>/wayland` | `ui-font apply` for Waybar and dunst; menus and fuzzel use it next time they open |
| `~/.config/dunst/dunstrc` | `dunstctl reload` |
| [`~/.config/qutebrowser/config.py`](../../../../.config/qutebrowser/config.py) | `:config-source` in qutebrowser |
| [`~/.config/fuzzel/fuzzel.ini`](../../../../.config/fuzzel/fuzzel.ini) | Nothing: read each time fuzzel opens |
| `~/.config/foot/foot.ini` | Restart the foot server, which closes its windows: `pkill -f 'foot --server'; niri msg action spawn -- foot --server`. The theme's background needs no restart: `terminal` passes it to each new window |
| [`~/bin/startw`](../../../../bin/startw), or other variables in `hosts/<host>/wayland` | Restart the session: `Mod+Ctrl+Q`, then `startw` |

> [!TIP]
> If niri doesn't apply an edit, the config probably has an error. niri then
> keeps running with the last config that worked. Run `niri validate` to see
> the error.

See the guides for each piece: [niri](sessions/niri.md),
[bar](desktop/bar.md),
[themes](desktop/themes.md), [fonts](desktop/fonts.md), and
[hosts](setup/hosts.md).
