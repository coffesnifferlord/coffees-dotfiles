# qutebrowser config — load the Noctalia-generated color theme.
# Generated colors live in noctalia/colors.py (written by the Noctalia
# qutebrowser template). Keep config.load_autoconfig at the bottom so runtime
# settings (autoconfig.yml) win over these hardcoded values after a reload.

config.source('noctalia/colors.py')

# Avoid stealing window focus when Noctalia sends :config-source via IPC.
c.new_instance_open_target = 'tab-silent'
c.auto_save.session = True
c.tabs.last_close = 'startpage'


# Google rejects qutebrowser's default UA on its sign-in pages
# ("This browser or app may not be secure"). Use a normal Firefox UA
# only for accounts.google.com so YouTube login works here.
config.set(
    'content.headers.user_agent',
    'Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0',
    'https://accounts.google.com/*',
)

config.load_autoconfig(True)

# Minimal startpage, themed by Noctalia via startpage/noctalia.css
c.url.start_pages = ["~/.config/qutebrowser/startpage/index.html"]
c.url.default_page = "~/.config/qutebrowser/startpage/index.html"
c.colors.webpage.bg = "transparent"

# --- Subtle webpage rounding (toggle with ,r) --------------------------------
# A global 3px corner radius for web content, matching the Hyprland aesthetic.
# Kept after load_autoconfig so autoconfig.yml cannot silently override it.
from qutebrowser.api import cmdutils

_rounding_css = str(config.configdir) + "/rounding.css"


def _rounding_sheets():
    return [str(sheet) for sheet in c.content.user_stylesheets]


def _set_rounding(on):
    sheets = [s for s in _rounding_sheets() if not s.endswith("rounding.css")]
    if on:
        sheets.append(_rounding_css)
    c.content.user_stylesheets = sheets


_set_rounding(True)


@cmdutils.register()
def toggle_rounding():
    """Toggle the 3px webpage rounding stylesheet."""
    _set_rounding(not any(s.endswith("rounding.css") for s in _rounding_sheets()))


config.bind(",r", "toggle-rounding")

