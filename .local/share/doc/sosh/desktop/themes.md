# 🎨 Themes

[`theme`](../../../../../bin/theme) switches the colors of the whole desktop and
its wallpaper at once. It follows [Omarchy](https://github.com/omacom/omarchy)'s
design and uses its themes directly: a theme is a palette, and each app gets
its colors from a small generated file it includes.

## ✏️ Usage

```sh
theme list               # available themes
theme current            # the theme in use
theme set tokyo-night    # switch
theme pick               # choose with menu, also Mod+Ctrl+Shift+Space
```

## 🧩 How it works

A theme is a directory with a `colors.toml`:

```toml
mode = "dark"

accent = "#7aa2f7"
selection = "#292e42"
muted = "#414868"
background = "#1a1b26"
foreground = "#a9b1d6"
red = "#f7768e"
```

`theme set <name>`:

1. Finds the theme in the first theme directory that has it.
2. Fills in every template in
   [`~/.config/theme/templates/`](../../../../../.config/theme/templates/) and
   writes the results to `~/.local/state/theme/`. If any placeholder is left
   unresolved, it stops before changing anything.
3. Points `~/.local/state/theme/background` at the wallpaper last chosen for
   the theme, else its first one, and restarts swaybg on it.
4. Reloads Waybar and dunst. niri reloads by itself.

The theme does not change the system's light or dark mode, which GTK and
Neovim follow: that stays with [`mode`](../../../../../bin/mode)
(`mode set dark`, `mode toggle`). A theme's own `mode` only picks foot's
light or dark palette.

### Templates

Templates use Omarchy's placeholders:

| Placeholder          | Becomes                                            |
| -------------------- | -------------------------------------------------- |
| `{{ accent }}`       | `#7aa2f7`                                          |
| `{{ accent_strip }}` | `7aa2f7`, for configs that take colors without `#` |
| `{{ theme_name }}`   | `tokyo-night`                                      |

Any key in `colors.toml` works. Values that are not plain colors or words,
such as Omarchy's `rgba()` border lists, are skipped.

| Template         | Included by                                        | Themes                                             |
| ---------------- | -------------------------------------------------- | -------------------------------------------------- |
| `niri.kdl.tpl`   | `include optional=true` at the end of `config.kdl` | Window borders, Overview backdrop                  |
| `waybar.css.tpl` | `@import` in `style.css`                           | `@define-color t_*` used by the bar                |
| `foot.ini.tpl`   | `include=` after `themes/chakra.ini`               | Only the background, and the light or dark palette |
| `fuzzel.ini.tpl` | `include=` at the end of `fuzzel.ini`              | All launcher colors                                |
| `dunst.conf.tpl` | `dunstrc.d/90-theme.conf`                          | Notification colors and frames                     |

To theme another app, add a template and include the generated file from the
app's config. `theme` renders every `*.tpl` it finds.

> [!NOTE]
> In foot only the background follows the theme. The 16-color palette stays
> in `~/.config/foot/themes/chakra.ini`, switched to its light variant for
> light themes. tmenu's fzf uses the terminal's colors, so it follows foot.

### When changes appear

| Right away                                           | On the next launch       |
| ---------------------------------------------------- | ------------------------ |
| niri, Waybar, dunst | fuzzel, new foot windows |

## 📁 Where themes and wallpapers come from

| Kind       | Searched in order                                                                        | Override         |
| ---------- | ---------------------------------------------------------------------------------------- | ---------------- |
| Themes     | `~/.config/theme/themes/`, then `~/repos/all/omarchy/themes/`                            | `THEME_DIRS`     |
| Wallpapers | `~/pictures/wallpapers/<theme>/`, then `~/repos/all/omarchy-themes-backgrounds/<theme>/` | `WALLPAPER_DIRS` |

Both variables are colon-separated lists, like `PATH`.

The Omarchy themes and wallpapers come from checkouts of
[omacom/omarchy](https://github.com/omacom/omarchy) and
[omacom/omarchy-themes-backgrounds](https://github.com/omacom/omarchy-themes-backgrounds):

```sh
git clone https://github.com/omacom/omarchy ~/repos/all/omarchy
git clone https://github.com/omacom/omarchy-themes-backgrounds \
	~/repos/all/omarchy-themes-backgrounds
```

### Your own themes

Make a directory in `~/.config/theme/themes/` with a `colors.toml` holding at
least `mode`, `background`, `foreground`, `accent`, `muted`, `selection`, and
`red`. A theme there with the same name as an Omarchy theme replaces it.

### Wallpapers

swaybg draws the wallpaper cropped to fill each monitor, and niri shows it
behind the Overview too. A theme's wallpapers are the images in its folders,
sorted by path; it starts on the first one. Put your own images in
`~/pictures/wallpapers/<theme>/`, outside the repository: most wallpapers are
not yours to publish.

| Command | Key | Does |
| --- | --- | --- |
| `theme bg next`, `theme bg prev` | `Mod+Ctrl+B` (next) | Switch to the theme's next or previous wallpaper, wrapping around |
| `theme bg pick` | `Mod+Ctrl+Shift+B` | Choose one of the theme's wallpapers by file name |
| `theme bg set <file>` | | Use any image |
| `theme bg list`, `theme bg current` | | Print the theme's wallpapers, or the one in use |

The choice is remembered per theme, as links in
`~/.local/state/theme/backgrounds/`, so setting the theme again brings it
back; if the file is gone, the theme starts on its first wallpaper again.
Under Wayland, [`setbg`](../../../../../bin/setbg) (a file, or a random image
from a folder) and `randbg` (a random photo from the internet) go through
`theme bg set` too.

> [!NOTE]
> The Omarchy wallpapers are all landscape, so a portrait monitor shows a
> crop of each.
