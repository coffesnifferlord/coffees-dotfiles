# coffee's dotfiles

Personal Wayland desktop config: Noctalia shell, Umbriel compositor, Kitty/Alacritty,
GTK/Qt, Vesktop, Spicetify, and small helper scripts.

## Contents

- `config/` — copy into `~/.config/`
- `local/` — copy into `~/.local/`
- `systemd/user/` — copy into `~/.config/systemd/user/`
- `system/` — reference copies of `/etc` files (do not copy blindly)
- `pkglist.txt` / `flatpak-list.txt` — installed packages for restoring a machine

## Install

```sh
cp -a config/. "$HOME/.config/"
cp -a local/. "$HOME/.local/"
cp -a systemd/user/. "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
```

Secrets, browser profiles, vault data, SSH keys and authentication files are intentionally excluded.
