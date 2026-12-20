#!/bin/sh
# Start teams-for-linux minimized.
#
# Current builds renamed the flag to --window.minimized and still accept
# --minimized as a deprecated alias. Older Artix packages only have
# --minimized. Prefer the new spelling when this install's help mentions it.
# Extra arguments are passed through (Mango adds --ozone-platform=wayland).

flag=--minimized
if teams-for-linux --help 2>&1 | grep -q 'window\.minimized'; then
    flag=--window.minimized
fi

exec teams-for-linux "$flag" "$@"
