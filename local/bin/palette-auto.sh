#!/usr/bin/env bash
# Pick the palette source automatically from the wallpaper:
#   near-grayscale wallpaper -> Noctalia's Monochrome palette
#   colored wallpaper        -> wallust extraction
set -eu

STATE="$HOME/.local/state/noctalia/settings.toml"
wall="${1:-${NOCTALIA_WALLPAPER_PATH:-}}"
if [ -z "$wall" ] && [ -f "$STATE" ]; then
  wall=$(python3 - "$STATE" <<'PY'
import sys, tomllib
with open(sys.argv[1], 'rb') as f:
    d = tomllib.load(f)
wp = d.get('wallpaper', {})
for m, vv in (wp.get('monitors') or {}).items():
    if isinstance(vv, dict) and vv.get('path'):
        print(vv['path']); raise SystemExit
for k in ('last', 'default'):
    p = (wp.get(k) or {}).get('path')
    if p:
        print(p); raise SystemExit
PY
) || true
fi

[ -f "$wall" ] || { echo "palette-auto: wallpaper not found: $wall" >&2; exit 0; }

sat=$(python3 - "$wall" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('HSV').resize((160, 90))
s = [p[1] for p in im.get_flattened_data()]
print(f"{sum(s) / len(s) / 255:.4f}")
PY
) || { echo "palette-auto: saturation check failed" >&2; exit 0; }

if awk -v s="$sat" 'BEGIN { exit !(s < 0.12) }'; then
  noctalia msg color-scheme-set custom Monochrome >/dev/null 2>&1 || true
  echo "palette-auto: grayscale ($sat) -> Monochrome"
else
  "$HOME/.local/bin/wallust-sync.sh" "$wall"
  echo "palette-auto: colored ($sat) -> wallust"
fi
