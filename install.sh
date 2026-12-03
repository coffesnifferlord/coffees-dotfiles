#!/bin/sh
set -eu
root="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
cp -a "$root/config/." "$HOME/.config/"
cp -a "$root/local/." "$HOME/.local/"
cp -a "$root/systemd/user/." "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
echo "Dotfiles installed. Review system/ manually before copying anything from it."
