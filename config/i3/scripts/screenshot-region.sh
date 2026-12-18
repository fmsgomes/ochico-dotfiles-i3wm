#!/usr/bin/env bash
# Caelestia-style region screenshot (Super+Shift+S): capture area -> clipboard + save PNG + Dunst notification.

set -u

PIC_DIR="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")"
OUT_DIR="${PIC_DIR}/Screenshots"
mkdir -p "$OUT_DIR"

FILE="${OUT_DIR}/Screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"

# Small delay so modifier keys don't interfere with slop pointer grab
sleep 0.15

if maim -u -s "$FILE" 2>/dev/null; then
    xclip -selection clipboard -t image/png -i "$FILE" 2>/dev/null || true
    if command -v dunstify >/dev/null 2>&1; then
        dunstify -a "screenshot" -u low -r 9995 -i "$FILE" "Captura de tela" "Região copiada e salva em $(basename "$FILE")"
    fi
else
    rm -f "$FILE"
fi
