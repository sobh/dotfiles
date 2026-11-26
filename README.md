# Sobh's dotfiles
This is still under heavy development. For use-ready I recommend using Luke's
Smith [LARBS](https://github.com/LukeSmithxyz/LARBS), and
[voidrice](https://github.com/LukeSmithxyz/voidrice)
## Principles
KISS

## 🔧 Manual steps after bootstrap

Some files take effect only after a command, since `bootstrap.sh` just links
them:

```sh
chmod 700 ~/.gnupg                  # gpg rejects a group/world-readable home
gpgconf --reload gpg-agent          # apply .gnupg/gpg-agent.conf
crontab ~/.config/cron/crontab      # install the user crontab
```

> [!NOTE]
> `crontab` copies the file into the cron spool, so rerun it after editing
> [`.config/cron/crontab`](.config/cron/crontab). Its `PATH` line is absolute:
> cron does not expand `$HOME` there.
