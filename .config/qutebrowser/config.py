# qutebrowser config (sosh)
#
# Settings changed with :set are not kept between sessions: edit this file,
# then run :config-source. Colors come from the theme (theme(1)) and the font
# from ui-font(1), so qutebrowser matches the rest of the desktop.
# Reference: qute://help/settings.html

# c and config are provided by qutebrowser when it loads this file.
# pyright: reportUndefinedVariable=false
# pylint: disable=undefined-variable
import os
import subprocess

config.load_autoconfig(False)


# ==== Font ===================================================================
# The UI font, sized per host; falls back to Qt's default when ui-font is
# missing.
def ui_font(field):
    try:
        return subprocess.run(["ui-font", field], capture_output=True,
                              text=True, check=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return ""


font_family = ui_font("family")
font_size = ui_font("size")
if font_family:
    c.fonts.default_family = font_family
if font_size:
    c.fonts.default_size = f"{font_size}pt"


# ==== Colors =================================================================
# Written by "theme set" to the state directory; qutebrowser reloads it when
# the theme changes. Web pages keep their own colors.
theme_file = os.path.expanduser("~/.local/state/theme/qutebrowser.py")
if os.path.exists(theme_file):
    config.source(theme_file)


# ==== General ================================================================
c.downloads.location.directory = "~/downloads"
# terminal(1) opens it through the foot server (footclient) when one runs,
# with the theme's colors; footclient waits until the window closes, which
# is when qutebrowser reads the edited text back.
c.editor.command = ["terminal", "nvim", "{file}",
                    "-c", "normal {line}G{column0}l"]

# Ad blocking: Brave's engine (python-adblock) with these lists, plus the
# hosts lists for requests it does not cover. Update with :adblock-update.
c.content.blocking.method = "both"
c.content.blocking.adblock.lists = [
    "https://easylist.to/easylist/easylist.txt",
    "https://easylist.to/easylist/easyprivacy.txt",
]

# Passkeys: qutebrowser has no prompt for them. Microsoft's sign-in would
# hang, so greasemonkey/microsoft-no-webauthn.js hides the API there only;
# hiding it everywhere can make Google refuse its sign-in as insecure.

# Search engines: the first word of an address picks one, e.g. "aw niri"
c.url.searchengines = {
    "DEFAULT": "https://duckduckgo.com/?q={}",
    "aw": "https://wiki.archlinux.org/index.php?search={}",
    "gh": "https://github.com/search?q={}",
    "w": "https://en.wikipedia.org/w/index.php?search={}",
}


# ==== Passwords ==============================================================
# Fill logins from pass(1) with the qute-pass userscript, choosing between
# matches with the menu script (tmenu). Entries are matched by the site's
# domain; the username is the entry's file name.
QUTE_PASS = "spawn --userscript qute-pass --dmenu-invocation 'menu -p pass'"
config.bind(",p", QUTE_PASS)
config.bind(",P", QUTE_PASS + " --password-only")
config.bind(",u", QUTE_PASS + " --username-only")
config.bind(",o", QUTE_PASS + " --otp-only")
