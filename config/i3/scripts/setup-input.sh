#!/usr/bin/env bash
# Ensures PT-BR ABNT2 keyboard layout (both XKB and IBus) and GNOME touchpad preferences.

set -u

apply_keyboard() {
    # Ensure IBus respects the system keyboard layout and defaults to PT-BR
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.freedesktop.ibus.general use-system-keyboard-layout true 2>/dev/null || true
        gsettings set org.freedesktop.ibus.general preload-engines "['xkb:br::por']" 2>/dev/null || true
    fi

    if command -v ibus >/dev/null 2>&1 && pgrep -u "$UID" -x ibus-daemon >/dev/null 2>&1; then
        ibus engine xkb:br::por 2>/dev/null || true
    fi

    # Keyboard layout: Portuguese (Brazil ABNT2)
    if command -v setxkbmap >/dev/null 2>&1; then
        setxkbmap -model pc105 -layout br
    fi
}

apply_keyboard

# Re-apply shortly after login in case ibus-daemon finishes starting after i3
(
    sleep 2
    apply_keyboard
) >/dev/null 2>&1 &

# Touchpad: tap-to-click + natural scrolling + disable-while-typing
if command -v xinput >/dev/null 2>&1; then
    while IFS= read -r id; do
        [[ -z "$id" ]] && continue
        xinput set-prop "$id" "libinput Tapping Enabled" 1 2>/dev/null || true
        xinput set-prop "$id" "libinput Natural Scrolling Enabled" 1 2>/dev/null || true
        xinput set-prop "$id" "libinput Disable While Typing Enabled" 1 2>/dev/null || true
    done < <(xinput list 2>/dev/null | grep -iE 'touchpad|trackpad|syna|elan' | grep -oE 'id=[0-9]+' | cut -d= -f2)
fi
