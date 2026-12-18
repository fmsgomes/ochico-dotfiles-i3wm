#!/usr/bin/env bash
# Caelestia Visual Wallpaper Manager (Rofi thumbnail grid + dynamic Material 3 theme sync)
# Usage:
#   wallpaper.sh              -> opens visual thumbnail gallery
#   wallpaper.sh --random     -> picks a random wallpaper from ~/Pictures/Wallpapers
#   wallpaper.sh <file_path>  -> applies specific wallpaper + syncs Caelestia Material 3 theme

set -u

WALL_DIR="$HOME/Pictures/Wallpapers"
THUMB_DIR="$HOME/.cache/caelestia/wall-thumbs"
STATE_DIR="$HOME/.local/state/caelestia"
STATE_FILE="$STATE_DIR/current-wallpaper"
THEME="$HOME/.config/rofi/caelestia/wallpaper.rasi"

mkdir -p "$WALL_DIR" "$THUMB_DIR" "$STATE_DIR"

# Generate thumbnails only for new/updated wallpapers (fast startup)
sync_thumbs() {
    python3 - "$WALL_DIR" "$THUMB_DIR" <<'PY' 2>/dev/null || true
import sys
from pathlib import Path
from PIL import Image, ImageOps

wall_dir = Path(sys.argv[1])
thumb_dir = Path(sys.argv[2])
exts = {".jpg", ".jpeg", ".png", ".webp"}

for p in wall_dir.iterdir():
    if not p.is_file() or p.suffix.lower() not in exts:
        continue
    thumb = thumb_dir / f"{p.stem}.png"
    if thumb.exists() and thumb.stat().st_mtime >= p.stat().st_mtime:
        continue
    try:
        with Image.open(p) as im:
            out = ImageOps.fit(im.convert("RGB"), (320, 180), Image.Resampling.LANCZOS)
            out.save(thumb, "PNG")
    except Exception:
        pass
PY
}

apply_wallpaper() {
    local selected="$1"
    [[ -f "$selected" ]] || exit 1

    # Convert .webp if needed for feh compatibility
    local target="$selected"
    if [[ "${selected,,}" == *.webp ]]; then
        local cache_png="$HOME/.local/share/backgrounds/i3-current-wallpaper.png"
        python3 - "$selected" "$cache_png" <<'PY' 2>/dev/null || true
import sys
from PIL import Image
Image.open(sys.argv[1]).save(sys.argv[2], "PNG")
PY
        [[ -f "$cache_png" ]] && target="$cache_png"
    fi

    # Save selection so reboots/reloads preserve it
    printf '%s\n' "$selected" > "$STATE_FILE"

    # Apply across both monitors
    if command -v feh >/dev/null 2>&1; then
        feh --bg-fill "$target"
    fi

    # Dynamically regenerate Material 3 Caelestia palette from the new wallpaper
    local mode_msg=""
    if [[ -x "$HOME/.config/i3/scripts/caelestia-theme.py" ]]; then
        mode_msg="$(python3 "$HOME/.config/i3/scripts/caelestia-theme.py" "$target" 2>/dev/null || true)"
    fi

    # Reload live i3, Polybar, and Dunst with the new dynamic colors
    i3-msg reload >/dev/null 2>&1 || true
    i3-msg "exec --no-startup-id ~/.config/polybar/launch.sh" >/dev/null 2>&1 || true
    i3-msg "exec --no-startup-id bash -c 'pkill -x dunst 2>/dev/null && sleep 0.2 && dunst || dunst'" >/dev/null 2>&1 || true

    # Reload live Kitty windows so terminal colors morph immediately
    pkill -USR1 -x kitty >/dev/null 2>&1 || true

    # Toast notification with thumbnail
    local base name thumb
    base="$(basename "$selected")"
    name="${base%.*}"
    thumb="$THUMB_DIR/${name}.png"
    sleep 0.4
    if command -v dunstify >/dev/null 2>&1; then
        if [[ -f "$thumb" ]]; then
            dunstify -a "Caelestia" -i "$thumb" -u low -r 9995 "Wallpaper aplicado" "${name}\n${mode_msg#Caelestia palette generated: }"
        else
            dunstify -a "Caelestia" -u low -r 9995 "Wallpaper aplicado" "${name}"
        fi
    fi
}

sync_thumbs

# Direct file argument
if [[ -n "${1:-}" && "${1:-}" != "--random" && -f "${1:-}" ]]; then
    apply_wallpaper "$1"
    exit 0
fi

# Collect wallpapers sorted cleanly
mapfile -t FILES < <(find "$WALL_DIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) | sort)

if (( ${#FILES[@]} == 0 )); then
    command -v dunstify >/dev/null 2>&1 && dunstify -a "Caelestia" -u normal "Sem wallpapers" "Adicione imagens em ~/Pictures/Wallpapers"
    exit 0
fi

# Random mode
if [[ "${1:-}" == "--random" ]]; then
    CURRENT=""
    [[ -f "$STATE_FILE" ]] && CURRENT="$(cat "$STATE_FILE")"
    PICK="${FILES[$((RANDOM % ${#FILES[@]}))]}"
    if (( ${#FILES[@]} > 1 )) && [[ "$PICK" == "$CURRENT" ]]; then
        PICK="${FILES[$(( (RANDOM % (${#FILES[@]} - 1) + 1) % ${#FILES[@]} ))]}"
    fi
    apply_wallpaper "$PICK"
    exit 0
fi

# Build Rofi icon menu entries
MENU=""
declare -A NAME_TO_PATH
for f in "${FILES[@]}"; do
    base="$(basename "$f")"
    stem="${base%.*}"
    # Clean display label (strip leading 00-, replace -/_ with spaces)
    label="$(printf '%s' "$stem" | sed -E 's/^[0-9]+-//; s/[-_]+/ /g')"
    thumb="$THUMB_DIR/${stem}.png"
    [[ ! -f "$thumb" ]] && thumb="$f"
    NAME_TO_PATH["$label"]="$f"
    MENU+="${label}\0icon\x1f${thumb}\n"
done

CHOSEN="$(printf '%b' "$MENU" | rofi -dmenu -i -show-icons -p "Wallpaper" -theme "$THEME")"
[[ -z "$CHOSEN" ]] && exit 0

TARGET_FILE="${NAME_TO_PATH[$CHOSEN]:-}"
if [[ -n "$TARGET_FILE" && -f "$TARGET_FILE" ]]; then
    apply_wallpaper "$TARGET_FILE"
fi
