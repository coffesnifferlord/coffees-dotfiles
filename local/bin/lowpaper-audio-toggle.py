#!/usr/bin/env python3
"""Toggle audio on the lowpaper video wallpaper (Super+Shift+N).

lowpaper runs mpv with --aid=no by default, so playback is silent. This
switches the audio track between 'no' and 'auto' over mpv's IPC socket(s)
without restarting the wallpaper.
"""
import glob
import json
import os
import socket
from pathlib import Path

RUN = Path(os.environ.get("XDG_RUNTIME_DIR", "/run/user/1000")) / f"lowpaper-{os.getuid()}"
STATE = RUN / "state"


def sockets():
    found = []
    if STATE.exists():
        for line in STATE.read_text(errors="replace").splitlines():
            parts = line.split()
            if len(parts) >= 4 and parts[3].endswith(".sock"):
                found.append(parts[3])
    found += sorted(glob.glob(str(RUN / "*.sock")))
    return list(dict.fromkeys(p for p in found if Path(p).exists()))


class Mpv:
    def __init__(self, path):
        self.sock = socket.socket(socket.AF_UNIX)
        self.sock.settimeout(2)
        self.sock.connect(path)
        self.file = self.sock.makefile("rwb")
        self.n = 0

    def command(self, *args):
        self.n += 1
        rid = self.n
        self.file.write((json.dumps({"command": list(args), "request_id": rid}) + "\n").encode())
        self.file.flush()
        while True:
            line = self.file.readline()
            if not line:
                return None
            try:
                msg = json.loads(line)
            except ValueError:
                continue
            if msg.get("request_id") == rid:
                return msg

    def close(self):
        try:
            self.file.close()
        finally:
            self.sock.close()


clients = []
for path in sockets():
    try:
        clients.append(Mpv(path))
    except OSError:
        pass

if not clients:
    raise SystemExit("lowpaper: no running wallpaper socket found")

aid = clients[0].command("get_property", "aid")
current = aid.get("data") if isinstance(aid, dict) else None
sound_on = current is not None and current is not False and current != "no"

for c in clients:
    if sound_on:
        c.command("set_property", "aid", "no")
    else:
        c.command("set_property", "aid", "auto")
        c.command("set_property", "mute", False)
    c.close()

print(f"video wallpaper sound: {'off' if sound_on else 'on'}")
