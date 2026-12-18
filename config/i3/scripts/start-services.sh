#!/usr/bin/env bash
# Starts/restarts compositor (picom), autotiling, notifications (dunst), and GTK/Qt dark theme.

set -u

# Picom (frosted blur + rounded corners)
pkill -x picom 2>/dev/null || true
sleep 0.2
picom -b --config "$HOME/.config/picom/picom.conf" >/dev/null 2>&1

# Autotiling
pkill -x autotiling 2>/dev/null || true
nohup "$HOME/.local/bin/autotiling" >/dev/null 2>&1 </dev/null &

# Dunst (Caelestia Material 3 toasts)
pkill -x dunst 2>/dev/null || true
sleep 0.2
nohup dunst >/dev/null 2>&1 </dev/null &

# GTK / Qt / Electron dark theme
if [[ -x "$HOME/.config/i3/scripts/setup-theme.sh" ]]; then
    "$HOME/.config/i3/scripts/setup-theme.sh" >/dev/null 2>&1 || true
fi
