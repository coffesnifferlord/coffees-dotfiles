#!/usr/bin/env python3
"""Restart the active kk keyboard effect with Noctalia's new primary color.

Does nothing when kk is not running.
"""
from pathlib import Path
import os
import signal
import subprocess
import time
import tomllib

SRC = Path("/home/water/.config/luciole/colors.toml")
STATE = Path("/home/water/.local/state/kk")
LAUNCHER = "/home/water/.local/bin/keyboardrgb"

pid_file = STATE / "pid"
color_file = STATE / "color"
if not pid_file.exists():
    raise SystemExit(0)
raw = pid_file.read_text().strip()
old_pid = int(raw) if raw.isdigit() else 0

def alive(pid):
    try:
        os.kill(pid, 0)
        return True
    except (ProcessLookupError, PermissionError):
        return False

if not old_pid or not alive(old_pid):
    raise SystemExit(0)

time.sleep(1.5)
color = tomllib.loads(SRC.read_text())["colors"]["primary"].lstrip("#")[:6].lower()
if color_file.exists() and color_file.read_text().strip() == color:
    raise SystemExit(0)

try:
    os.kill(old_pid, signal.SIGTERM)
except ProcessLookupError:
    pass
for _ in range(20):
    if not alive(old_pid):
        break
    time.sleep(0.1)

proc = subprocess.Popen(
    [LAUNCHER, "audio", "--mode", "single", "--color", color, "--effect", "bars"],
    stdout=subprocess.DEVNULL,
    stderr=subprocess.DEVNULL,
    stdin=subprocess.DEVNULL,
    start_new_session=True,
)
pid_file.write_text(str(proc.pid))
color_file.write_text(color)
print(f"keyboard bars synced to #{color} (pid {proc.pid})")
