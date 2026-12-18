#!/usr/bin/env bash
# Screen brightness control with dunst notification.

set -u

command -v brightnessctl >/dev/null 2>&1 || exit 0

case "${1:-}" in
    up)   brightnessctl set +5% >/dev/null ;;
    down) brightnessctl set 5%- >/dev/null ;;
esac

if command -v dunstify >/dev/null 2>&1; then
    PCT="$(brightnessctl -m 2>/dev/null | awk -F, '{gsub(/%/, "", $4); print $4}')"
    [[ -n "$PCT" ]] && dunstify -a "brightness" -u low -r 9994 -h int:value:"$PCT" "Brilho" "${PCT}%"
fi
