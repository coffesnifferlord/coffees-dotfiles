#!/usr/bin/env python3
import os, re, subprocess, sys

LUCIOLE = os.path.expanduser("~/.config/luciole/colors.toml")
SPICETIFY = os.path.expanduser("~/.local/bin/spicetify")
CONFIG = os.path.expanduser("~/.config/spicetify/config-xpui.ini")

def hex6(v):
    v = v.strip().strip('"').lstrip('#')
    return v[:6].upper()

def load_colors():
    try:
        import tomllib
        with open(LUCIOLE, 'rb') as f:
            d = tomllib.load(f)
        c = d.get('colors') or d.get('dark') or {}
    except Exception:
        return None
    if not c:
        return None
    c = {k: hex6(str(v)) for k, v in c.items()}
    # Noctalia's "pure black dark" re-anchors only the base surface ramp to
    # true black. The sync reads Matugen's raw file, so mirror that override.
    if pure_black_active():
        for k in ('surface', 'surface_dim', 'surface_container_lowest'):
            c[k] = '000000'
    return c

def pure_black_active():
    try:
        raw = subprocess.check_output(
            ['noctalia', 'msg', 'config-get', 'theme.pure_black_dark'],
            text=True, stderr=subprocess.DEVNULL, timeout=2).strip().strip('\'"').lower()
        mode = subprocess.check_output(
            ['noctalia', 'msg', 'theme-mode-get'],
            text=True, stderr=subprocess.DEVNULL, timeout=2).strip().strip('\'"').lower()
        return raw == 'true' and mode == 'dark'
    except Exception:
        return False

def get(c, *keys, default='888888'):
    for k in keys:
        if k in c and c[k]:
            return c[k]
    return default

def read_config():
    theme = 'Sleek'
    try:
        t = open(CONFIG).read()
        m = re.search(r'^current_theme\s*=\s*(.+)$', t, re.M)
        if m: theme = m.group(1).strip()
    except Exception:
        pass
    return theme

def build_section(c, theme):
    primary = get(c,'primary')
    on_primary = get(c,'on_primary', default='000000')
    surface = get(c,'surface')
    surface2 = get(c,'surface_container')
    surface3 = get(c,'surface_container_high')
    surface_low = get(c,'surface_container_low','surface')
    text = get(c,'on_surface')
    subtext = get(c,'on_surface_variant')
    shadow = get(c,'shadow','000000')
    error = get(c,'error')
    pcont = get(c,'primary_container','surface_container_high')
    on_pcont = get(c,'on_primary_container', default='FFFFFF')

    if theme.lower() in ('sleek', 'compact'):
        lines = [
            '[Noctalia]',
            f'text               = {subtext.lower()}',
            f'subtext            = {subtext.lower()}',
            f'nav-active-text    = {on_pcont.lower()}',
            f'main               = {surface.lower()}',
            f'sidebar            = {surface.lower()}',
            f'player             = {surface2.lower()}',
            f'card               = {surface2.lower()}',
            f'shadow             = {shadow.lower()}',
            f'main-secondary     = {surface_low.lower()}',
            f'button             = {pcont.lower()}',
            f'button-secondary   = {subtext.lower()}',
            f'button-active      = {pcont.lower()}',
            f'button-disabled    = {surface3.lower()}',
            f'nav-active         = {pcont.lower()}',
            f'play-button        = {pcont.lower()}',
            f'tab-active         = {surface_low.lower()}',
            f'notification       = {surface2.lower()}',
            f'notification-error = {surface2.lower()}',
            f'playback-bar       = {primary.lower()}',
            f'misc               = {text.lower()}',
            '',
        ]
    else:
        # text theme fallback
        lines = [
            '[Noctalia]',
            f'accent             = {primary.lower()}',
            f'accent-active      = {primary.lower()}',
            f'accent-inactive    = {surface.lower()}',
            f'banner             = {primary.lower()}',
            f'border-active      = {primary.lower()}',
            f'border-inactive    = {get(c,"outline_variant").lower()}',
            f'header             = {subtext.lower()}',
            f'highlight          = {surface3.lower()}',
            f'main               = {surface.lower()}',
            f'notification       = {primary.lower()}',
            f'notification-error = {error.lower()}',
            f'subtext            = {subtext.lower()}',
            f'text               = {text}',
            '',
        ]
    return '\n'.join(lines)

def upsert_section(ini_text, section_text):
    pattern = r'\[Noctalia\][\s\S]*?(?=\n\[[^\n]+\]|\Z)'
    if re.search(pattern, ini_text):
        return re.sub(pattern, section_text, ini_text).rstrip() + '\n'
    return ini_text.rstrip() + '\n\n' + section_text

def rgba(hexv, a):
    h = hex6(hexv)
    return f"rgba({int(h[0:2],16)},{int(h[2:4],16)},{int(h[4:6],16)},{a})"

def build_compact_css(c):
    primary = get(c,'primary')
    on_primary = get(c,'on_primary', default='000000')
    tertiary = get(c,'tertiary')
    surface = get(c,'surface')
    sc = get(c,'surface_container')
    sch = get(c,'surface_container_high')
    schigh = get(c,'surface_container_highest','surface_container_high')
    sclow = get(c,'surface_container_low','surface')
    text = get(c,'on_surface')
    subtext = get(c,'on_surface_variant')
    pcont = get(c,'primary_container','surface_container_high')
    on_pcont = get(c,'on_primary_container', default='FFFFFF')
    scont = get(c,'secondary_container','surface_container')
    P = lambda v: f"#{v.lower()}"
    lines = [
        '/* noctalia-sync:start */',
        ':root {',
        f'  --background-base: {P(surface)} !important;',
        f'  --background-highlight: {P(sch)} !important;',
        f'  --background-press: {P(schigh)} !important;',
        f'  --background-elevated-base: {P(sc)} !important;',
        f'  --background-elevated-highlight: {P(sch)} !important;',
        f'  --background-elevated-press: {P(schigh)} !important;',
        f'  --text-base: {P(text)} !important;',
        f'  --text-subdued: {P(subtext)} !important;',
        f'  --text-bright-accent: {P(primary)} !important;',
        f'  --essential-base: {P(pcont)} !important;',
        f'  --essential-hover: {P(scont)} !important;',
        f'  --essential-press: {P(schigh)} !important;',
        f'  --decorative-base: {P(sch)} !important;',
        f'  --decorative-subdued: {P(sclow)} !important;',
        '}',
        '.acc-page {',
        f'  --acc-green: {P(primary)} !important;',
        f'  --acc-text: {P(text)} !important;',
        f'  --acc-sub: {P(subtext)} !important;',
        f'  --acc-chip: {rgba(text, 0.07)} !important;',
        f'  --acc-chip-hover: {rgba(text, 0.12)} !important;',
        '}',
        f'.lec {{ background: {P(surface)} !important; color: {P(text)} !important; }}',
        f'.lec-ctl.is-on {{ color: {P(primary)} !important; }}',
        f'.lec-bar-fill {{ background: {P(primary)} !important; }}',
        f'.lec-ctl.is-main {{ background: {P(pcont)} !important; color: {P(on_pcont)} !important; }}',
        '/* noctalia-sync:end */',
        '',
    ]
    return '\n'.join(lines)

def build_spice_css(c):
    # Mirror of the Sleek [Noctalia] scheme values as --spice-* vars,
    # for live-pushing into a running Spotify over CDP.
    primary = get(c,'primary')
    surface = get(c,'surface')
    sch = get(c,'surface_container_high')
    sc = get(c,'surface_container')
    text = get(c,'on_surface')
    subtext = get(c,'on_surface_variant')
    shadow = get(c,'shadow','000000')
    pcont = get(c,'primary_container','surface_container_high')
    on_pcont = get(c,'on_primary_container', default='FFFFFF')
    P = lambda v: f"#{v.lower()}"
    lines = [
        ':root {',
        f'  --spice-text: {P(subtext)} !important;',
        f'  --spice-subtext: {P(subtext)} !important;',
        f'  --spice-main: {P(surface)} !important;',
        f'  --spice-sidebar: {P(surface)} !important;',
        f'  --spice-player: {P(sc)} !important;',
        f'  --spice-card: {P(sc)} !important;',
        f'  --spice-shadow: {P(shadow)} !important;',
        f'  --spice-button: {P(pcont)} !important;',
        f'  --spice-button-active: {P(pcont)} !important;',
        f'  --spice-nav-active: {P(pcont)} !important;',
        f'  --spice-nav-active-text: {P(on_pcont)} !important;',
        f'  --spice-play-button: {P(pcont)} !important;',
        f'  --spice-playback-bar: {P(primary)} !important;',
        f'  --spice-button-disabled: {P(sch)} !important;',
        f'  --spice-notification: {P(sc)} !important;',
        f'  --spice-notification-error: {P(sc)} !important;',
        f'  --spice-misc: {P(text)} !important;',
        '}',
        '',
    ]
    out = []
    for ln in lines:
        out.append(ln)
        m = re.match(r'\s*--spice-([a-z-]+): #([0-9a-f]{6})', ln)
        if m:
            h = m.group(2)
            out.append(f"  --spice-rgb-{m.group(1)}: {int(h[0:2],16)},{int(h[2:4],16)},{int(h[4:6],16)} !important;")
    return '\n'.join(out)

def upsert_block(css_text, block):
    pattern = r'/\* noctalia-sync:start \*/[\s\S]*?/\* noctalia-sync:end \*/\n?'
    if re.search(pattern, css_text):
        return re.sub(pattern, block, css_text)
    if not css_text.endswith('\n'):
        css_text += '\n'
    return css_text + '\n' + block

def try_live_push(css):
    # Push the same overrides into the running Spotify over CDP (needs
    # --remote-debugging-port=9222); silently does nothing when unavailable.
    try:
        import json, urllib.request, websocket
        pages = json.loads(urllib.request.urlopen('http://127.0.0.1:9222/json', timeout=1).read())
        target = next((x for x in pages if x.get('type') == 'page' and 'xpui' in x.get('url', '')), None)
        if not target:
            return False
        ws = websocket.create_connection(target['webSocketDebuggerUrl'], timeout=3)
        js = ("(() => { let s = document.getElementById('noctalia-sync-live');"
              " if (!s) { s = document.createElement('style'); s.id = 'noctalia-sync-live'; }"
              " (document.body || document.head).appendChild(s);"
              f" s.textContent = {json.dumps(css)}; return 'ok'; }})()")
        ws.send(json.dumps({"id": 1, "method": "Runtime.evaluate",
                            "params": {"expression": js, "returnByValue": True}}))
        ws.recv()
        ws.close()
        return True
    except Exception:
        return False

def try_refresh():
    # Persist theme files in the background; the live CDP push already
    # updated the running client, so don't block the hook on this.
    try:
        if os.path.exists(SPICETIFY):
            subprocess.Popen([SPICETIFY, 'refresh', '-s'], stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL,
                             start_new_session=True)
    except Exception:
        pass

def main():
    c = load_colors()
    if not c:
        print('spicetify-sync-noctalia: no colors', file=sys.stderr)
        return 0
    theme = read_config()
    if theme.lower() == 'compact':
        user_css = os.path.expanduser("~/.config/spicetify/Themes/Compact/user.css")
        if not os.path.exists(user_css):
            print(f'spicetify-sync-noctalia: missing {user_css}', file=sys.stderr)
            return 0
        block = build_compact_css(c)
        ini_changed = False
        color_ini = os.path.expanduser("~/.config/spicetify/Themes/Compact/color.ini")
        if os.path.exists(color_ini):
            ini = open(color_ini).read()
            new_ini = upsert_section(ini, build_section(c, theme))
            if new_ini != ini:
                open(color_ini, 'w').write(new_ini)
                ini_changed = True
        css = open(user_css).read()
        new_css = upsert_block(css, block)
        changed = (new_css != css) or ini_changed
        if new_css != css:
            open(user_css, 'w').write(new_css)
            print('spicetify-sync-noctalia: updated (compact)')
        else:
            print('spicetify-sync-noctalia: no change')
        if try_live_push(block + build_spice_css(c)):
            print('spicetify-sync-noctalia: live-pushed')
        if changed:
            try_refresh()
        return 0
    color_ini = os.path.expanduser(f"~/.config/spicetify/Themes/{theme}/color.ini")
    if not os.path.exists(color_ini):
        print(f'spicetify-sync-noctalia: missing {color_ini}', file=sys.stderr)
        return 0
    ini = open(color_ini).read()
    new_ini = upsert_section(ini, build_section(c, theme))
    changed = new_ini != ini
    if changed:
        open(color_ini, 'w').write(new_ini)
        print('spicetify-sync-noctalia: updated')
    else:
        print('spicetify-sync-noctalia: no change')
    if try_live_push(build_spice_css(c)):
        print('spicetify-sync-noctalia: live-pushed')
    if changed:
        try_refresh()
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
