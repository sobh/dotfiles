# 🐚 sosh

**sosh** (Sobh shell) is the configuration system kept in these dotfiles: a
keyboard-driven desktop and shell environment held together by small POSIX
`sh` scripts. It runs on Arch, Void, and OpenBSD, needs no systemd or desktop
environment, and starts from a plain console, as an X session (dwm or i3) or
a Wayland one (niri or sway).

These guides are installed with the dotfiles at `~/.local/share/doc/sosh/`,
so every bootstrapped machine has them:

```sh
less ~/.local/share/doc/sosh/index.md
```

Every script prints its usage with `-h`, for example `theme -h`.

## 🧱 Layers

The system is built in layers. Each one only relies on the layers above it:

1. **Setup:** the repository is linked into `$HOME`, and per-machine settings
   are chosen by host and OS.
2. **Shell environment:** variables, `PATH`, and aliases shared by `sh`, zsh,
   and bash, for login and interactive shells.
3. **Sessions:** a launcher starts an X or Wayland session from the console.
4. **Desktop:** pieces shared by the sessions: bar, menus, themes, fonts,
   notifications, keyboard.
5. **Applications and services:** editors, terminals, and background jobs.

## 📖 Guides

Changed a file? [Applying changes](reload.md) says how each one takes
effect.

### ⚙️ Setup

| Guide | Covers |
| --- | --- |
| [Hosts](setup/hosts.md) | `~/.config/hosts/<host>/`: per-machine settings and display layouts |

Installing the dotfiles with `bootstrap.sh` is described in the repository's
[README](../../../../README.md).

### 🪟 Sessions

| Guide | Covers |
| --- | --- |
| [niri](sessions/niri.md) | `startw`, key bindings, window widths, scripts, pointer, monitors |

### 🖥️ Desktop

| Guide | Covers |
| --- | --- |
| [Bar](desktop/bar.md) | Waybar with the dwmblocks scripts, block signals |
| [Menus and pickers](desktop/menus.md) | `menu`, tmenu, fuzzel, window and workspace pickers |
| [Themes](desktop/themes.md) | `theme`: Omarchy themes, templates, wallpapers |
| [Fonts](desktop/fonts.md) | `ui-font`: the UI font, theme-independent and sized per host |

### 🧰 Applications

| Guide | Covers |
| --- | --- |
| [Browser](apps/browser.md) | Chromium by default; qutebrowser set up as an alternative |

## 🗺️ Where everything lives

Areas without a guide yet are listed with their configuration, which is the
best reference for now.

| Layer | Area | Configuration |
| --- | --- | --- |
| Setup | Bootstrap | [`bootstrap.sh`](../../../../bootstrap.sh) |
| Setup | Packages per OS | [`~/.config/packages.tsv`](../../../../.config/packages.tsv) |
| Setup | Hosts | [`~/.config/hosts/`](../../../../.config/hosts/) |
| Setup | OS and form factor | [`~/.config/os/`](../../../../.config/os/), [`~/.config/formfactor/`](../../../../.config/formfactor/) |
| Shell | Shared environment | [`~/.config/shell/`](../../../../.config/shell/), [`~/.config/sh/`](../../../../.config/sh/) |
| Shell | zsh, bash | [`~/.config/zsh/`](../../../../.config/zsh/), [`~/.config/bash/`](../../../../.config/bash/) |
| Shell | Scripts | [`~/bin/`](../../../../bin/), [`~/lib/`](../../../../lib/), [`~/scripts/`](../../../../scripts/) |
| Sessions | X: sx, dwm, i3 | [`~/.config/sx/sxrc`](../../../../.config/sx/sxrc), [`~/.config/i3/`](../../../../.config/i3/) |
| Sessions | Wayland: niri | [`~/bin/startw`](../../../../bin/startw), [`~/.config/niri/`](../../../../.config/niri/) |
| Sessions | Wayland: sway | [`~/.config/sway/`](../../../../.config/sway/) |
| Desktop | Bar | [`~/.config/waybar/`](../../../../.config/waybar/), [`~/bin/statusbar/`](../../../../bin/statusbar/) |
| Desktop | Menus | [`~/bin/menu`](../../../../bin/menu), [`~/bin/tmenu`](../../../../bin/tmenu), [`~/.config/fuzzel/`](../../../../.config/fuzzel/) |
| Desktop | Themes | [`~/bin/theme`](../../../../bin/theme), [`~/.config/theme/`](../../../../.config/theme/) |
| Desktop | Colors | [`~/.config/colors/`](../../../../.config/colors/) |
| Desktop | Fonts | [`~/bin/ui-font`](../../../../bin/ui-font), [`~/.config/ui-font`](../../../../.config/ui-font), [`~/.config/fontconfig/`](../../../../.config/fontconfig/) |
| Desktop | Notifications | [`~/.config/dunst/`](../../../../.config/dunst/), [`~/bin/notifyctl`](../../../../bin/notifyctl) |
| Desktop | Keyboard | [`~/bin/keyboard`](../../../../bin/keyboard), [`~/.config/kanata/`](../../../../.config/kanata/) |
| Desktop | Light and dark | [`~/bin/mode`](../../../../bin/mode) |
| Apps | Browser | [`~/.config/qutebrowser/config.py`](../../../../.config/qutebrowser/config.py) |
| Apps | Editors | [`~/.config/nvim/`](../../../../.config/nvim/), [`~/.config/helix/`](../../../../.config/helix/) |
| Apps | Terminals | [`~/.config/foot/`](../../../../.config/foot/), [`~/.config/alacritty/`](../../../../.config/alacritty/) |
| Services | Scheduled jobs | [`~/.config/cron/crontab`](../../../../.config/cron/crontab) |
| Services | AI assistants | [`~/.config/ai/`](../../../../.config/ai/) |

> [!NOTE]
> Links are relative to this file in the repository, so they work on GitHub
> and in a checkout. In the installed copy they resolve the same way, because
> `~/.local` links to `~/dotfiles/.local`.
