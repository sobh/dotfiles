# 🐚 Unix Shell Configuration

One configuration for `sh`, `bash`, and `zsh`, with the common parts written
once. Inspired by the _Shell Startup Scripts_ of [flowblok][flowblok].

## 🚀 Install

```sh
git clone https://github.com/sobh/shells.git
cd shells
./bootstrap.sh -n # Show what it would do
./bootstrap.sh    # Link everything; stops if a file is in the way
```

It links the clone to `~/.config/shells`, and the startup files, such as
`~/.zshrc`, into it. With `-b`, it backs up the files in the way first.

> [!WARNING]
> At a prompt, `rm` becomes `trash`, and `cp`, `cat`, and others change too. See
> [the list](docs/commands.md#changed-commands).

## 📚 Documentation

- [Installation](docs/install.md): requirements, updates, and settings for one
  machine
- [Startup files](docs/startup.md): what each shell loads, and when
- [Environment](docs/environment.md): variables and `$PATH`
- [Aliases and functions](docs/commands.md)
- [Interactive shells](docs/interactive.md): prompts, history, and completion
- [Library for scripts](docs/library.md): messages, colors, and settings files
- [Development](docs/development.md): where a change goes, and how to check it
- [Troubleshooting](docs/troubleshooting.md)

## 📦 In your scripts

```sh
#!/bin/sh
. include.sh
include log color

status_info 'Starting'
log_error 'No such file'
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
