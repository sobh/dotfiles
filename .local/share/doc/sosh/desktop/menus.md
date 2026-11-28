# 🔍 Menus and pickers

Every menu goes through [`menu`](../../../../../bin/menu), which runs `$MENU`
with the UI font. `startw` sets `MENU=tmenu`, an fzf menu in a floating
foot window, so all menus search the same way.

| Picker | Script |
| --- | --- |
| Programs on `$PATH` | `path_exec \| menu` |
| Windows and workspaces (niri) | [`scripts/pick`](../../../../../.config/niri/scripts/pick) `window` or `workspace` |
| Themes | `theme pick` |
| Wallpapers of the theme | `theme bg pick` |
| Emoji and glyphs | `utfmenu` |
| Desktop apps by name | `launcher` |
| Yes/no prompts | `menu_confirm` |
| dunst actions | `dmenu = menu -p dunst:` in dunstrc |

Applications themselves open in fuzzel (`Mod+Space`), which shows their
icons.

> [!NOTE]
> niri's `pick` passes fzf options through `menu`, so it needs `MENU=tmenu`.
> Other menus would show its hidden ID columns.
