#!/usr/bin/env bash
# Ensures dark theme across GTK2/3/4, Qt5 (gtk3 platformtheme), GNOME gsettings, XSETTINGS, and xdg-desktop-portal in i3.

set -u

export GTK_THEME="Yaru-dark"
export QT_QPA_PLATFORMTHEME="gtk3"

if command -v dbus-update-activation-environment >/dev/null 2>&1; then
    dbus-update-activation-environment --systemd GTK_THEME QT_QPA_PLATFORMTHEME 2>/dev/null || true
fi

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' 2>/dev/null || true
fi

# Start GNOME XSETTINGS daemon so X11/GTK3/Electron apps (Orca, VS Code, Chrome, etc.)
# receive live dark-theme XSETTINGS automatically in i3.
if [[ -x /usr/libexec/gsd-xsettings ]] && ! pgrep -u "$UID" -x gsd-xsettings >/dev/null 2>&1; then
    nohup /usr/libexec/gsd-xsettings >/dev/null 2>&1 &
fi
