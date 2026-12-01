#!/bin/bash
restore="$HOME/.config/hypr/scripts/RestoreWallpaper.sh"

[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] || exit 1
SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
[ -S "$SOCKET" ] || exit 1

exec python3 - "$SOCKET" "$restore" <<'PY'
import socket, subprocess, sys, time

socket_path, restore = sys.argv[1], sys.argv[2]
last = 0

sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
sock.connect(socket_path)
with sock.makefile("r") as f:
    for line in f:
        if not line.startswith("monitoradded>>"):
            continue
        if time.monotonic() - last < 2:
            continue
        last = time.monotonic()
        time.sleep(1)
        subprocess.run([restore], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        time.sleep(4)
        subprocess.run([restore], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
PY
