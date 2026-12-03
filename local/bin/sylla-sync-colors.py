#!/usr/bin/env python3
"""Keep sylla-lyrics colors in sync with Noctalia's live palette."""
from pathlib import Path
import tomllib

src = Path("/home/water/.config/umbriel/noctalia.toml")
dst = Path("/home/water/.config/sylla/config.toml")

colors = tomllib.loads(src.read_text())["colors"]
def hexcolor(key):
    return "#" + colors[key].rstrip("FRGBBA").lstrip("#").lower()

dst.write_text(f'''# Colors follow Noctalia's live palette (synced by sylla-sync-colors.py).
letters = 14
wide = 1.5
line = true
offset = 0.0

[colors]
word = "{hexcolor('accent_primary')}"
line = "{hexcolor('text_muted')}"
current = "{hexcolor('text_primary')}"
status = "{hexcolor('text_muted')}"
''')
print("sylla colors synced")
