#!/usr/bin/env bash
# Applies the active wallpaper:
#   1. If user chose one via the Caelestia Wallpaper Manager (~/.local/state/caelestia/current-wallpaper), uses it.
#   2. Otherwise preserves the exact Ubuntu/GNOME wallpaper (converting .webp for feh if needed).
# Also syncs the Caelestia Material 3 palette to match.

set -u

DEFAULT_WP="$HOME/.local/share/backgrounds/2026-10-08-11-07-56-nuvem.webp"
CACHE_PNG="$HOME/.local/share/backgrounds/i3-current-wallpaper.png"
STATE_FILE="$HOME/.local/state/caelestia/current-wallpaper"

WP_PATH=""

# 1. Check Caelestia Wallpaper Manager saved choice
if [[ -f "$STATE_FILE" ]]; then
    SAVED="$(head -n1 "$STATE_FILE" 2>/dev/null || true)"
    if [[ -n "$SAVED" && -f "$SAVED" ]]; then
        WP_PATH="$SAVED"
    fi
fi

# 2. Fallback to current GNOME wallpaper
if [[ -z "$WP_PATH" ]] && command -v gsettings >/dev/null 2>&1; then
    WP_URI="$(gsettings get org.gnome.desktop.background picture-uri-dark 2>/dev/null | tr -d "'" || true)"
    if [[ -z "$WP_URI" ]]; then
        WP_URI="$(gsettings get org.gnome.desktop.background picture-uri 2>/dev/null | tr -d "'" || true)"
    fi
    if [[ "$WP_URI" == file://* ]]; then
        WP_PATH="$(python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1][7:]))' "$WP_URI" 2>/dev/null || true)"
    fi
fi

if [[ -z "$WP_PATH" || ! -f "$WP_PATH" ]]; then
    WP_PATH="$DEFAULT_WP"
fi

TARGET="$WP_PATH"
if [[ "${WP_PATH,,}" == *.webp ]]; then
    if [[ ! -f "$CACHE_PNG" || "$WP_PATH" -nt "$CACHE_PNG" ]]; then
        python3 - "$WP_PATH" "$CACHE_PNG" <<'PY' 2>/dev/null || true
import sys
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
Image.open(src).save(dst, "PNG")
PY
    fi
    if [[ -f "$CACHE_PNG" ]]; then
        TARGET="$CACHE_PNG"
    fi
fi

if command -v feh >/dev/null 2>&1 && [[ -f "$TARGET" ]]; then
    feh --bg-fill "$TARGET"
fi

# Sync Caelestia Material 3 palette with the wallpaper
if [[ -x "$HOME/.config/i3/scripts/caelestia-theme.py" && -f "$TARGET" ]]; then
    python3 "$HOME/.config/i3/scripts/caelestia-theme.py" "$TARGET" >/dev/null 2>&1 || true
fi
