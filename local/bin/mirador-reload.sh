#!/usr/bin/env bash
# Noctalia post-hook: tell a running mirador to reload its config/theme.
# Mirador has no IPC; writing 'r' to its controlling terminal is the same as
# pressing r in the app. Does nothing when mirador is not running.
pid=$(pgrep -x mirador | head -1)
[ -n "$pid" ] || exit 0
tty=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
[ -n "$tty" ] && [ "$tty" != "??" ] || exit 0
printf 'r' > "/dev/$tty" 2>/dev/null || true
