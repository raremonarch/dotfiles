#!/bin/sh
# Start PipeWire only when the login path does not.
#
# NixOS activates pipewire, pipewire-pulse, and wireplumber as systemd user
# services, so this exits and leaves that stack alone. Artix with lemurs has
# no user session to socket-activate them, so the compositor must start them.
# wireplumber exits if it comes up before the pipewire socket exists.

if [ "$(ps -o comm= -p 1 2>/dev/null)" = "systemd" ]; then
    exit 0
fi

pipewire &
pipewire-pulse &
(
    i=0
    while [ "$i" -lt 50 ]; do
        [ -S "$XDG_RUNTIME_DIR/pipewire-0" ] && break
        sleep 0.1
        i=$((i + 1))
    done
    exec wireplumber
) &
