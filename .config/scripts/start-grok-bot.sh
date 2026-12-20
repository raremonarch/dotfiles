#!/bin/sh
# Start Grok Bot at login without showing a window.
#
# On packaged Linux builds, --opened-at-login means "the session started
# me" (the stand-in for macOS wasOpenedAtLogin). The main window is created
# with show:false when the flag is present. A second process does not open
# its own window; it asks the running instance to focus, which is what put
# the window on screen.
#
# NixOS runs an enabled ~/.config/autostart/grok-bot.desktop from the
# systemd user session, and that entry already passes the flag. Starting
# another copy here would focus the hidden window, so this script exits.
# Artix with lemurs never runs xdg autostart, and a Hidden desktop entry
# does not either, so the compositor starts the one copy from here.
# Older builds that do not contain the flag are started with no arguments.

if ! command -v grok-bot >/dev/null 2>&1; then
    exit 0
fi

autostart_will_run() {
    file=${XDG_CONFIG_HOME:-$HOME/.config}/autostart/grok-bot.desktop
    [ -f "$file" ] || return 1
    grep -q '^Hidden=true[[:space:]]*$' "$file" && return 1
    grep -q '^X-GNOME-Autostart-enabled=false[[:space:]]*$' "$file" && return 1
    return 0
}

if [ "$(ps -o comm= -p 1 2>/dev/null)" = "systemd" ] && autostart_will_run; then
    exit 0
fi

bin=$(readlink -f "$(command -v grok-bot)" 2>/dev/null) || exit 0
dir=$(dirname "$bin")

knows_flag=0
if grep -a -q -F -- '--opened-at-login' "$bin" 2>/dev/null; then
    knows_flag=1
else
    for asar in \
        "$dir/resources/app.asar" \
        "$dir/../share/grok-bot/resources/app.asar" \
        "$dir/../lib/grok-bot/resources/app.asar"
    do
        if [ -f "$asar" ] && grep -a -q -F -- '--opened-at-login' "$asar"; then
            knows_flag=1
            break
        fi
    done
fi

if [ "$knows_flag" -eq 1 ]; then
    exec grok-bot --opened-at-login
fi
exec grok-bot
