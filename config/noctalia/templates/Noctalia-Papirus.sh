#!/usr/bin/env bash
PRIMARY="{{colors.primary.default.hex}}"
SECONDARY="{{colors.secondary.default.hex}}"
COLOR="${PRIMARY:1}"
COLOR2="${SECONDARY:1}"
THEME_NAME="Noctalia-Papirus"
THEME_DIR="$HOME/.local/share/icons/$THEME_NAME"
BRANCH="color-${COLOR}-${COLOR2}"

CONTAINER="{{colors.primary_container.default.hex}}"
COLOR_DARK="${CONTAINER:1}"
CONT="${CONTAINER:1}"

# recover from a hook killed mid-recolor (partial sed): reset working tree on the color branch
git -C "$THEME_DIR" checkout -q "$BRANCH" 2>/dev/null || true
git -C "$THEME_DIR" reset -q --hard 2>/dev/null || true

if git -C "$THEME_DIR" show-ref --quiet "refs/heads/$BRANCH"; then
    git -C "$THEME_DIR" checkout -q "$BRANCH"
else
    git -C "$THEME_DIR" checkout -q "original"
    git -C "$THEME_DIR" checkout -q -b "$BRANCH"

    # fast in-place recolor (single pass, no per-file process spawn)
    python3 - "$THEME_DIR" "$COLOR" "$COLOR_DARK" "$COLOR2" <<'PY'
import sys
import os
theme_dir, color, color_dark, color2 = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
pairs = [
    ("fill:#5294e2", f"fill:#{color}"),
    ("fill:#4877b1", f"fill:#{color_dark}"),
    ("fill:#1d344f", f"fill:#{color_dark}"),
    ("fill:#c9a554", f"fill:#{color2}"),
    ("fill:#e4e4e4", f"fill:#{color2}"),
    ("fill:#ffffff", f"fill:#{color2}"),
]
lowered = [(a.lower(), b) for a, b in pairs]
changed = 0
for root, _, files in os.walk(theme_dir):
    if "/places" not in root:
        continue
    for name in files:
        if not name.endswith(".svg"):
            continue
        path = os.path.join(root, name)
        with open(path, "rb") as f:
            data = f.read()
        text = data.decode("utf-8", errors="ignore")
        low = text.lower()
        new = text
        for a, b in lowered:
            if a in low:
                # case-insensitive replace for the fill value
                out = []
                i = 0
                while True:
                    j = low.find(a, i)
                    if j == -1:
                        out.append(new[i:])
                        break
                    out.append(new[i:j] + b)
                    i = j + len(a)
                new = "".join(out)
                low = new.lower()
        if new != text:
            with open(path, "wb") as f:
                f.write(new.encode("utf-8"))
            changed += 1
print(f"recoloured {changed} files")
PY
    git -C "$THEME_DIR" commit -q -am "color $BRANCH"
fi

# App identity overrides: TLauncher wears the Minecraft icon, limusic wears
# the YouTube Music icon. The git reset above wipes these each color change,
# so re-apply them here on every run (launcher + tray lookups).
for d in "$THEME_DIR"/*/apps; do
    [ -f "$d/minecraft.svg" ] && cp -f "$d/minecraft.svg" "$d/tlauncher.svg"
    if [ -f "$d/youtube-music.svg" ]; then
        cp -f "$d/youtube-music.svg" "$d/limusic-app.svg"
        cp -f "$d/youtube-music.svg" "$d/limusic.svg"
    fi
    if [ -f "$d/minecraft.svg" ] && command -v rsvg-convert >/dev/null 2>&1; then
        size=$(basename "$(dirname "$d")")
        case "$size" in *@2x) size="${size%@2x}";; esac
        rsvg-convert -w "${size%x*}" -h "${size%x*}" "$d/minecraft.svg" -o "$d/tlauncher.png" 2>/dev/null
    fi
done
for d in "$THEME_DIR"/*/panel; do
    if [ -f "$d/youtube-music-tray.svg" ]; then
        cp -f "$d/youtube-music-tray.svg" "$d/limusic-app-tray.svg"
        cp -f "$d/youtube-music-tray.svg" "$d/limusic-tray.svg"
        cp -f "$d/youtube-music-tray.svg" "$d/tlauncher-tray.svg"
    fi
done

gtk-update-icon-cache -f -t "$THEME_DIR" 2>/dev/null

# always re-pin: bounce off hicolor to force consumers to re-read, end on THEME_NAME
gsettings set org.gnome.desktop.interface icon-theme "hicolor" 2>/dev/null
sleep 0.3
gsettings set org.gnome.desktop.interface icon-theme "$THEME_NAME" 2>/dev/null
