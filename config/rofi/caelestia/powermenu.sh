#!/usr/bin/env bash
# Caelestia Material 3 Session / Power Drawer

set -u

THEME="$HOME/.config/rofi/caelestia/powermenu.rasi"
UPTIME="$(uptime -p | sed 's/^up //')"
HOST="$(hostname)"

lock=''
suspend=''
logout=''
reboot=''
shutdown=''

chosen="$(printf '%s\n%s\n%s\n%s\n%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" | \
    rofi -dmenu -mesg "${USER}@${HOST}  ·  Uptime: ${UPTIME}" -theme "$THEME")"

case "$chosen" in
    "$lock")
        i3lock -c 0E0F13
        ;;
    "$suspend")
        playerctl pause 2>/dev/null || true
        systemctl suspend
        ;;
    "$logout")
        i3-msg exit
        ;;
    "$reboot")
        systemctl reboot
        ;;
    "$shutdown")
        systemctl poweroff
        ;;
esac
