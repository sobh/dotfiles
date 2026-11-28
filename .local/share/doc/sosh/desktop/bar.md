# 📊 Bar

The bar is [Waybar](https://github.com/Alexays/Waybar), configured in
[`~/.config/waybar/`](../../../../../.config/waybar/). It shows niri's
workspaces and window title on the left, and on the right the dwmblocks blocks
from [`~/bin/statusbar/`](../../../../../bin/statusbar/): memory, brightness,
volume, light/dark mode, keyboard layout, date, time, and notifications, plus
the tray.

## 🧱 Blocks

Blocks behave as under dwmblocks, so the same scripts serve dwm and niri:

- A click reruns the block's script with `BLOCK_BUTTON` set (1 left,
  2 middle, 3 right, 4 and 5 scroll).
- A block refreshes on its signal, with the same numbers as in dwmblocks:

  ```sh
  pkill -RTMIN+3 -x waybar    # refresh the volume block
  ```

| Block | Script | Signal | Also refreshes |
| --- | --- | --- | --- |
| Memory | `sb-memory` | 14 | Every 10 s |
| Brightness | `sb-brightness` | 4 | Brightness keys |
| Volume | `sb-volume` | 3 | Volume keys |
| Mode | `sb-mode` | 2 | |
| Keyboard | `sb-keyboard` | 1 | Layout changes (`keyboard watch`) |
| Date | `sb-date` | 29 | Every 60 s |
| Time | `sb-time` | 30 | Every 60 s |
| Notifications | `sb-notify` | 27 | `Mod+Ctrl+N` |

## 🎨 Look

The bar's colors come from the [theme](themes.md) and its font from
[`ui-font`](fonts.md). After editing
[`config.jsonc`](../../../../../.config/waybar/config.jsonc) or
[`style.css`](../../../../../.config/waybar/style.css), reload the bar:

```sh
pkill -SIGUSR2 -x waybar
```

`Mod+B` hides and shows it.
