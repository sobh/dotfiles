# 🐚 Unix Shell Configuration

One configuration for `sh`, `bash`, and `zsh`, with the common parts written
once. Inspired by the _Shell Startup Scripts_ of [flowblok][flowblok].

## 🚀 Install

```sh
./bootstrap.sh -n # Show what it would do
./bootstrap.sh    # Link everything; stops if a file is in the way
./bootstrap.sh -b # Back up what is in the way, then link
```

It links this directory to `~/.config/shells`, and the startup files, such as
`~/.zshrc`, into it. Backups go to `~/.local/state/shells/backup/`.

## 🗂️ Layout

| Directory | Holds |
| --- | --- |
| [`shell/`](shell/) | What every shell shares: environment, aliases, and modules |
| [`sh/`](sh/) | `sh`, and `~/.profile` |
| [`bash/`](bash/) | `bash`: prompt, modules, `~/.bashrc`, and `~/.bash_profile` |
| [`zsh/`](zsh/) | `zsh`: prompts, completions, and modules |
| `fish/`, `nushell/` | Only on machines that use them; see below |

`sh`, `bash`, and `zsh` have the same four files, and each loads the one in
`shell/` first.

| File | Runs for |
| --- | --- |
| `env` | Every shell, scripts included |
| `login` | Login shells |
| `interactive` | Shells with a prompt |
| `logout` | The end of a login shell |

## ✏️ Changes

- Put something in `shell/` when every shell can use it, otherwise in the
  directory of its shell.
- A new module in a `mods/` directory needs a `ssource` line in the
  `interactive` file beside it.
- Programs write most of what is in `fish/` and `nushell/`, so Git ignores both.
  Where they exist, `bootstrap.sh` links them to `~/.config`.
- Format with `shfmt -w .`, which reads the tabs and each shell's dialect from
  [`.editorconfig`](.editorconfig).
- Settings for one machine go in `shell/local.env`, which Git ignores.

### Zsh completions

Programs generate their own, so Git ignores them. To add or update one, with
`jira` as the example:

```sh
mkdir -p ~/.config/shells/zsh/completions
jira completion zsh >~/.config/shells/zsh/completions/_jira
rm -f ~/.cache/zcompdump
```

## ⚖️ License

Copyright (C) 2014-2027 Mohamed Sobh

SPDX-License-Identifier: GPL-3.0-or-later

This is free software: you can redistribute it and modify it under the terms of
the [GNU General Public License](LICENSE), version 3 or, at your option, any
later version. It comes without any warranty.

Files that name another author or license keep theirs, such as
[`zsh/prompts/common.zsh`](zsh/prompts/common.zsh) (MIT).

## 📚 References

- [Shell Startup Scripts][flowblok]
- [shell-startup](https://heptapod.host/flowblok/shell-startup), the original
  implementation

[flowblok]: https://blog.flowblok.id.au/2013-02/shell-startup-scripts.html
