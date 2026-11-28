# 🌐 Browser

The default browser is Chromium. [qutebrowser](https://qutebrowser.org/) is
set up as an alternative: keyboard driven with vim-like keys, built on
QtWebEngine (Chromium). Its configuration is
[`~/.config/qutebrowser/config.py`](../../../../../.config/qutebrowser/config.py).

> [!NOTE]
> qutebrowser felt slower than Chromium, so Chromium is the default again.
> Likely causes: `QT_SCALE_FACTOR` scaling on top of niri's output scale, an
> older engine (QtWebEngine 6.140 is Chromium 140), and Python in the
> interface and request paths. To make qutebrowser the default again, use
> `org.qutebrowser.qutebrowser.desktop` for the web handlers in
> `~/.config/mimeapps.list` and set `BROWSER=qutebrowser`.

## 🧩 Integration

| Piece | How |
| --- | --- |
| Colors | A [theme](../desktop/themes.md) template, `qutebrowser.py.tpl`, colors the tabs, status bar, completion, hints, prompts, and messages. `theme set` reloads a running qutebrowser |
| Font | `config.py` asks [`ui-font`](../desktop/fonts.md) for the family and size. `ui-font apply` reloads a running qutebrowser |
| Passwords | The qute-pass userscript fills logins from `pass`, picking between matches with `menu` (tmenu) |
| Ad blocking | Brave's engine (python-adblock) with EasyList and EasyPrivacy, plus host lists |
| Default browser | Not currently: `BROWSER=chromium` in `~/.config/shell/env`, and Chromium handles the web types in `~/.config/mimeapps.list`, with qutebrowser second |

Web pages keep their own colors; only qutebrowser's interface follows the
theme. Sites that support it still follow their own dark mode.

## ⌨️ Keys

qutebrowser's default keys apply ([cheat sheet](https://qutebrowser.org/img/cheatsheet-big.png)),
plus these:

| Key | Action |
| --- | --- |
| `,p` | Fill username and password from `pass` |
| `,P` | Fill the password only |
| `,u` | Fill the username only |
| `,o` | Fill the one-time code only (needs pass-otp) |
| `wi` | Developer tools (default key); `:devtools window` opens them in a window |

qute-pass finds entries by the site's domain anywhere in the password store,
and takes the username from the entry's file name, as in
`sites/github.com/sobh`.

## 🔑 Passkeys

qutebrowser cannot do passkeys or security keys (WebAuthn): QtWebEngine
leaves the prompt to the browser, and qutebrowser has none. Sites that try one
wait forever, as Microsoft's sign-in does at "Your device will open a security
window".

So a userscript,
[`greasemonkey/microsoft-no-webauthn.js`](../../../../../.config/qutebrowser/greasemonkey/microsoft-no-webauthn.js),
hides WebAuthn on Microsoft's sign-in pages only, and Microsoft falls back to a
password, an app approval, or a one-time code. Hiding it everywhere (with
`qt.args`) is not an option: a browser without WebAuthn can look insecure to
Google, which then refuses its sign-in. For a site that only accepts a
passkey, open it in Chromium.

## 🔍 Search engines

The first word of an address picks the engine; anything else goes to
DuckDuckGo:

| Prefix | Searches |
| --- | --- |
| `aw` | Arch Wiki |
| `gh` | GitHub |
| `w` | Wikipedia |

## 🔧 Changing settings

Settings changed with `:set` last only for the session, because `config.py`
ignores `autoconfig.yml`. Edit `config.py`, then run `:config-source` in
qutebrowser. Run `:adblock-update` after changing the ad-block lists.

Downloads go to `~/downloads`, and `Ctrl+E` in a text field edits it in Neovim
in a foot window.

> [!NOTE]
> Bookmarks, quickmarks, and `autoconfig.yml` are gitignored: they live next
> to `config.py` but are personal.
