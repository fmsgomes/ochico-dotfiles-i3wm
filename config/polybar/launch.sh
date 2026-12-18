#!/usr/bin/env bash
# Launches Caelestia Polybar on all connected monitors (fully detached via setsid).

set -u

polybar-msg cmd quit >/dev/null 2>&1 || true
pkill -x polybar 2>/dev/null || true

for _ in 1 2 3 4 5; do
    pgrep -u "$UID" -x polybar >/dev/null || break
    sleep 0.2
done

if command -v xrandr >/dev/null 2>&1; then
    PRIMARY="$(xrandr --query | awk '/ connected primary/{print $1; exit}')"
    CONNECTED="$(xrandr --query | awk '/ connected/{print $1}')"

    if [[ -z "$PRIMARY" ]]; then
        PRIMARY="$(printf '%s\n' "$CONNECTED" | head -n1)"
    fi

    for m in $CONNECTED; do
        if [[ "$m" == "$PRIMARY" ]]; then
            MONITOR="$m" setsid -f polybar --reload -q top -c "$HOME/.config/polybar/config" >/dev/null 2>&1 </dev/null
        else
            MONITOR="$m" setsid -f polybar --reload -q secondary -c "$HOME/.config/polybar/config" >/dev/null 2>&1 </dev/null
        fi
    done
else
    setsid -f polybar --reload -q top -c "$HOME/.config/polybar/config" >/dev/null 2>&1 </dev/null
fi
