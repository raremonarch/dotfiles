#!/usr/bin/env bash
# Hibernate via logind, with the checks each init system actually needs.
#
# NixOS (systemd) records the resume image in the HibernateLocation EFI
# variable at hibernate time, so a resume= kernel parameter and a fixed
# /swapfile path are not required. Suitability is left to systemd.
# Artix (lemurs, not systemd) hibernates through a /swapfile registered in
# fstab and a resume= parameter in GRUB. Report those gaps instead of
# hibernating into a setup that cannot resume.

_is_systemd() { [ "$(ps -o comm= -p 1 2>/dev/null)" = "systemd" ]; }

if _is_systemd; then
    if ! err=$(systemctl hibernate 2>&1); then
        notify-send -u critical "Hibernate failed" "${err:-systemctl hibernate failed}"
        exit 1
    fi
    exit 0
fi

SWAPFILE="/swapfile"
errors=()

if [ ! -f "$SWAPFILE" ]; then
    errors+=("No swapfile found at $SWAPFILE")
fi

if ! grep -q "^$SWAPFILE " /etc/fstab 2>/dev/null; then
    errors+=("Swapfile not registered in /etc/fstab")
fi

if ! grep -q 'resume=' /etc/default/grub 2>/dev/null; then
    errors+=("No resume= kernel parameter in /etc/default/grub")
fi

if [ ${#errors[@]} -gt 0 ]; then
    msg="Hibernate is not configured:\n"
    for e in "${errors[@]}"; do
        msg+="• $e\n"
    done
    notify-send -u critical "Hibernate Unavailable" "$msg"
    exit 1
fi

if ! err=$(loginctl hibernate 2>&1); then
    notify-send -u critical "Hibernate failed" "${err:-loginctl hibernate failed}"
    exit 1
fi
