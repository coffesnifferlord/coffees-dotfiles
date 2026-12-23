#!/usr/bin/env python3
"""Turn Noctalia's rendered palette into a Chromium MV3 theme for Helium.

Reads the JSON rendered by the Noctalia template (hex strings) and writes
manifest.json into Helium's unpacked theme extension directory.
"""
import hashlib
import json
from pathlib import Path

COLORS = Path("/home/water/.local/state/noctalia/helium-colors.json")
EXT = Path("/home/water/.local/share/helium/themes/noctalia")


def rgb(hex_color):
    h = hex_color.lstrip("#")
    return [int(h[i : i + 2], 16) for i in (0, 2, 4)]


def main():
    p = json.loads(COLORS.read_text())

    def c(key):
        return rgb(p[key])

    theme = {
        "manifest_version": 3,
        "name": "Noctalia",
        "version": "1.0.0",
        "description": "Helium theme generated from the active Noctalia palette.",
        "theme": {
            "colors": {
                "frame": c("surface"),
                "frame_inactive": c("surface"),
                "toolbar": c("surface"),
                "background_tab": c("surface_container_low"),
                "background_tab_inactive": c("surface"),
                "tab_text": c("on_surface"),
                "tab_background_text": c("on_surface_variant"),
                "toolbar_text": c("on_surface"),
                "toolbar_button_icon": c("on_surface"),
                "bookmark_text": c("on_surface"),
                "button_background": c("surface_container_high"),
                "omnibox_background": c("surface_container_low"),
                "omnibox_text": c("on_surface"),
                "ntp_background": c("surface"),
                "ntp_text": c("on_surface"),
                "ntp_link": c("primary"),
                "ntp_header": c("surface_container_low"),
            },
            "tints": {
                "buttons": [-1.0, -1.0, -1.0],
                "frame": [-1.0, -1.0, -1.0],
                "frame_inactive": [-1.0, -1.0, -1.0],
                "background_tab": [-1.0, -1.0, -1.0],
            },
            "properties": {
                "ntp_background_alignment": "center",
                "ntp_background_repeat": "no-repeat",
                "ntp_logo_alternate": 1,
            },
        },
    }

    EXT.mkdir(parents=True, exist_ok=True)
    (EXT / "manifest.json").write_text(json.dumps(theme, indent=2) + "\n")

    # Chromium derives an unpacked extension's ID from its absolute path.
    digest = hashlib.sha256(str(EXT).encode()).digest()[:16]
    ext_id = "".join(chr(97 + (b >> 4)) + chr(97 + (b & 15)) for b in digest)
    print(f" helium theme: {EXT}/manifest.json (id {ext_id})")


if __name__ == "__main__":
    main()
