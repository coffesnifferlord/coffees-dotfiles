#!/usr/bin/env python3
"""Push Noctalia's live palette into Spotify without restarting it."""
import json
import subprocess
import tomllib
import urllib.request
from pathlib import Path

src = Path("/home/water/.config/umbriel/noctalia.toml")
dst = Path("/home/water/.config/spicetify/Themes/noctalia/color.ini")
if subprocess.run(["pgrep", "-x", "spotify"], capture_output=True).returncode != 0:
    raise SystemExit(0)

# Noctalia writes the generated palette just after the hook starts; wait for it.
import time
time.sleep(1.5)

c = tomllib.loads(src.read_text())["colors"]
def hx(key): return c[key].lstrip("#")[:6].lower()
def b(key): return c["border"][key].lstrip("#")[:6].lower()
def t(key): return c["tab_bar"][key].lstrip("#")[:6].lower()
keys = [
    ("text", hx("text_primary")), ("subtext", hx("text_muted")),
    ("main", b("outer")), ("main-elevated", hx("background")),
    ("highlight", hx("background")), ("highlight-elevated", hx("backdrop")),
    ("sidebar", b("outer")), ("player", b("outer")), ("card", hx("background")),
    ("shadow", "000000"), ("selected-row", hx("backdrop")), ("button", hx("backdrop")),
    ("button-active", t("active_text")), ("button-disabled", b("unfocused")),
    ("tab-active", hx("background")), ("notification", hx("backdrop")),
    ("notification-error", hx("error")), ("misc", b("unfocused")),
]
dst.write_text("[noctalia]\n" + "\n".join(f"{k:19} = {v}" for k, v in keys) + "\n")
try:
    import websocket
    targets = json.load(urllib.request.urlopen("http://127.0.0.1:9222/json", timeout=3))
    pages = [t for t in targets if t.get("type") == "page"]
    values = {k: "#" + v for k, v in keys}
    js = "(()=>{const v=" + json.dumps(values) + ";for(const[k,val]of Object.entries(v)){" \
         "document.documentElement.style.setProperty('--spice-'+k,val);" \
         "const r=parseInt(val.slice(1,3),16),g=parseInt(val.slice(3,5),16),b=parseInt(val.slice(5,7),16);" \
         "document.documentElement.style.setProperty('--spice-rgb-'+k,`${r},${g},${b}`);}})()"
    for t in pages:
        ws = websocket.create_connection(t["webSocketDebuggerUrl"], timeout=5)
        ws.send(json.dumps({"id": 1, "method": "Runtime.evaluate", "params": {"expression": js}}))
        ws.close()
    print(f"live colors pushed to {len(pages)} page(s)")
except Exception as e:
    print(f"colors written; live push unavailable: {e}")
