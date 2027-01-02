# 🐚 sosh: Sobh's dotfiles

**sosh** (Sobh shell) is the configuration system kept here: a
keyboard-driven desktop and shell environment held together by small POSIX
`sh` scripts, for Arch, Void, and OpenBSD.

This is still under heavy development. Heavily inspired by Luke's Smith
[LARBS](https://github.com/LukeSmithxyz/LARBS), and
[voidrice](https://github.com/LukeSmithxyz/voidrice)

## 📖 Documentation

The guides start at
[`.local/share/doc/sosh/index.md`](.local/share/doc/sosh/index.md). They are
installed with the dotfiles, so on a bootstrapped machine they are also at
`~/.local/share/doc/sosh/`.

## 🗂️ How it works

The repository is a normal git repository in `~/src/dotfiles`. Its tree
mirrors `$HOME`, and [`bootstrap.sh`](bootstrap.sh) links each file into place,
so `~/.config/nvim/init.lua` is a symlink to
`~/src/dotfiles/.config/nvim/init.lua`. Only git and a POSIX shell are needed.

## 🚀 Install on a new machine

```sh
git clone git@github.com:sobh/dotfiles "$HOME/src/dotfiles"
"$HOME/src/dotfiles/bootstrap.sh"
```

The script:

1. Moves existing files that would be replaced into
   `~/dotfiles_backup/<timestamp>/`.
2. Creates the repository's directory structure under `$HOME`.
3. Copies symlinks stored in the repository as symlinks.
4. Symlinks every other file into `$HOME`.
5. Clones the [shells](https://github.com/sobh/shells) into `~/.config/shells`,
   and runs their own bootstrap, which links files such as `~/.zshrc`.
6. Saves the repository path in `~/.config/repo_dir`.

If `~/.config` is itself a link into the repository, only step 5 runs.

> [!WARNING]
> The script only links top-level entries whose names start with `.`, and it
> skips every path containing `/.git`, including `.config/git/`. Link `bin`,
> `lib`, `scripts`, and the skipped paths by hand until the script is fixed.

## ✏️ Daily use

Edit files in place: the symlinks point into the repository. Commit from
`~/src/dotfiles`:

```sh
cd ~/src/dotfiles
git status
git add .config/nvim/init.lua
git commit
git push
```

To track a new file, move it into the same path under `~/src/dotfiles`, then
run `bootstrap.sh` again or link it by hand:

```sh
mv ~/.config/foo/config ~/src/dotfiles/.config/foo/config
ln -s ~/src/dotfiles/.config/foo/config ~/.config/foo/config
```

### The shells

They are a repository of their own, which Git ignores here. Commit, push, and
pull in `~/.config/shells`.

## 🔧 Manual steps after bootstrap

Some settings take effect only after a command, since `bootstrap.sh` just
links files:

```sh
chmod 700 ~/.gnupg                  # gpg rejects a group/world-readable home
gpgconf --reload gpg-agent          # apply .gnupg/gpg-agent.conf
crontab ~/.config/cron/crontab      # install the user crontab
```

> [!NOTE]
> `crontab` copies the file into the cron spool, so rerun it after editing
> [`.config/cron/crontab`](.config/cron/crontab). Its `PATH` line is absolute:
> cron does not expand `$HOME` there.
