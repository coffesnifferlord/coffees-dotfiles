#!/usr/bin/env bash
# Generate Matugen palette from current Noctalia wallpaper.
set -eu

STATE="$HOME/.local/state/noctalia/settings.toml"

# Serialize concurrent runs (e.g. fast wallpaper changes) so the final palette
# always matches the final wallpaper.
LOCK="$HOME/.cache/noctalia/matugen-sync.lock"
mkdir -p "$(dirname "$LOCK")"
exec 9>"$LOCK"
flock -w 20 9 || exit 0

wall="${1:-${NOCTALIA_WALLPAPER_PATH:-}}"
if [ -z "$wall" ] && [ -f "$STATE" ]; then
  wall=$(python3 - "$STATE" <<'PY'
import sys, tomllib
path = sys.argv[1]
with open(path, 'rb') as f:
    d = tomllib.load(f)
wp = d.get('wallpaper', {})
for k in ('monitors',):
    v = wp.get(k, {})
    if isinstance(v, dict):
        for m in ('eDP-1',):
            p = (v.get(m) or {}).get('path')
            if p:
                print(p); raise SystemExit
        for m, vv in v.items():
            if isinstance(vv, dict) and vv.get('path'):
                print(vv['path']); raise SystemExit
for k in ('last', 'default'):
    p = (wp.get(k) or {}).get('path')
    if p:
        print(p); raise SystemExit
PY
) || true
fi

if [ -z "$wall" ] || [ ! -f "$wall" ]; then
  echo "matugen-sync: wallpaper not found: $wall" >&2
  exit 0
fi

matugen image "$wall" -t scheme-smart -m dark --source-color-index 0 -c "$HOME/.config/matugen/config.toml" >/dev/null 2>&1 || {
  echo "matugen-sync: matugen failed" >&2
  exit 0
}
echo "matugen-sync: updated from $(basename "$wall")"
