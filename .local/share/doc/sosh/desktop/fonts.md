# 🔤 Fonts

The UI font of menus, the launcher, the bar, and notifications is the same in
every theme, and its size belongs to the machine. [`ui-font`](../../../../../bin/ui-font)
reads both each time it runs, so a change needs no session restart.

## 📍 Where the settings live

| Setting | File |
| --- | --- |
| Family and weight, monospace family | [`~/.config/ui-font`](../../../../../.config/ui-font) |
| Size | `UI_FONT_SIZE` in `~/.config/hosts/<host>/wayland`, or `xinitrc` under X, else `hosts/default/` (see [Hosts](../setup/hosts.md)) |
| Typeface behind the family | The `systemui` alias in [`~/.config/fontconfig/fonts.conf`](../../../../../.config/fontconfig/fonts.conf) |

```sh
# ~/.config/ui-font
family=systemui
weight=Light
mono_family=monospace
```

`ui-font` reads the host files instead of sourcing them, since some of them
run commands.

## ✏️ Usage

```sh
ui-font          # systemui Light 12
ui-font fc       # systemui:style=Light:size=12
ui-font mono     # monospace:size=12
ui-font family   # systemui
ui-font weight   # Light
ui-font size     # 12
ui-font apply    # update the Waybar and dunst font files, reload them
```

## 🧩 How apps get the font

| App | How | Picks up a change |
| --- | --- | --- |
| tmenu | `menu` passes `$(ui-font mono)`: the monospace font, since tmenu is a terminal | Next menu |
| bemenu, wmenu, dmenu | `menu` passes `$(ui-font)` | Next menu |
| fuzzel | `Mod+Space` runs `fuzzel --font "$(ui-font fc)"` | Next launch |
| Waybar | `style.css` imports `~/.local/state/ui-font/waybar.css` | `ui-font apply` |
| dunst | `dunstrc.d/80-font.conf` links to `~/.local/state/ui-font/dunst.conf` | `ui-font apply` |

`startw` runs `ui-font apply` before the compositor starts, and exports
`UI_FONT=$(ui-font)` for older scripts that still read it.

## 🔍 Scaling on Wayland

Keep each output's scale a whole number (`scale 1` in the host's
`niri.kdl`). At a fractional scale, GTK 3, Chromium, and Electron draw at the
next whole number and the compositor resamples them: text turns fuzzy,
heavy pages scroll worse, and below 1 VS Code leaves parts unpainted.

Text is enlarged the way X does it with `Xft.dpi`, from the host's `DPI` in
`hosts/<host>/wayland` (120 gives 1.25):

| App | How |
| --- | --- |
| GTK 3 | `startw` exports `GDK_DPI_SCALE` = DPI / 96 |
| Chromium | [`~/bin/chromium`](../../../../../bin/chromium) adds `--force-device-scale-factor` = DPI / 96 on Wayland only |
| Qt | `QT_SCALE_FACTOR` in the host file |
| foot, Waybar, fuzzel, dunst | Their sizes come from `ui-font` |

> [!NOTE]
> GTK 4 ignores `GDK_DPI_SCALE`; it would need
> `gsettings set org.gnome.desktop.interface text-scaling-factor 1.25`.

## 🔧 Common changes

**Make the UI font bigger on this machine:** edit `UI_FONT_SIZE` in
`~/.config/hosts/<host>/wayland`, then:

```sh
ui-font apply
```

**Use another typeface everywhere:** point the `systemui` alias in
`fonts.conf` at it, or set `family=` in `~/.config/ui-font`, then run
`ui-font apply`.

> [!TIP]
> Preview a size in a menu before saving it:
>
> ```sh
> printf 'one\ntwo\n' | tmenu -fn 'systemui Light 14'
> ```
