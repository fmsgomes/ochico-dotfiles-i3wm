#!/usr/bin/env bash
# Installs user-space dotfiles (i3, Polybar, Picom, Rofi, Dunst, Kitty, Caelestia, GTK, Firefox, Fonts, Autotiling).
# Safe: backs up existing configs before replacing and never touches your GNOME session or shell rc files.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-i3-$(date +%Y%m%d-%H%M%S)"

echo "==> Backing up existing configs (if any) to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR" "$HOME/.config"

for d in caelestia cava dunst gtk-3.0 gtk-4.0 i3 kitty picom polybar ranger rofi; do
    if [[ -d "$HOME/.config/$d" ]]; then
        cp -a "$HOME/.config/$d" "$BACKUP_DIR/"
    fi
    mkdir -p "$HOME/.config/$d"
    cp -a "$REPO_DIR/config/$d/." "$HOME/.config/$d/"
done

if [[ -f "$HOME/.gtkrc-2.0" ]]; then
    cp -a "$HOME/.gtkrc-2.0" "$BACKUP_DIR/"
fi
cp -a "$REPO_DIR/home/.gtkrc-2.0" "$HOME/.gtkrc-2.0"

echo "==> Ensuring script permissions..."
find "$HOME/.config/i3/scripts" "$HOME/.config/polybar" "$HOME/.config/rofi" "$HOME/.config/dunst" \
    -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod +x {} + 2>/dev/null || true

echo "==> Installing Firefox tech theme & user.js (if Firefox profile exists)..."
for ff_root in "$HOME/snap/firefox/common/.mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [[ -d "$ff_root" ]] || continue
    for prof in "$ff_root"/*; do
        if [[ -d "$prof" && -f "$prof/prefs.js" ]]; then
            mkdir -p "$prof/chrome"
            cp -a "$REPO_DIR/firefox/user.js" "$prof/user.js"
            cp -a "$REPO_DIR/firefox/chrome/." "$prof/chrome/"
            echo "  -> Installed into Firefox profile: $prof"
        fi
    done
done

echo "==> Installing fonts..."
bash "$REPO_DIR/scripts/install-fonts.sh"

echo "==> Installing autotiling..."
if ! command -v autotiling >/dev/null 2>&1; then
    if command -v uv >/dev/null 2>&1; then
        uv tool install autotiling
    elif command -v pipx >/dev/null 2>&1; then
        pipx install autotiling
    else
        pip3 install --user autotiling || true
    fi
fi

echo "==> Setting up default wallpaper & Caelestia Material 3 palette..."
mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/.local/share/backgrounds"
if [[ -f "$REPO_DIR/wallpapers/00-nuvem-atual.png" ]]; then
    cp -f "$REPO_DIR/wallpapers/00-nuvem-atual.png" "$HOME/Pictures/Wallpapers/00-nuvem-atual.png"
    cp -f "$REPO_DIR/wallpapers/00-nuvem-atual.png" "$HOME/.local/share/backgrounds/i3-current-wallpaper.png"
fi
python3 "$HOME/.config/i3/scripts/caelestia-theme.py" || true

echo ""
echo "================================================================"
echo " Dotfiles instalados com sucesso!"
echo " Próximos passos opcionais:"
echo "   1. Pacotes APT do sistema:  ./scripts/install-packages.sh"
echo "   2. Wallpapers 4K curados:   ./scripts/download-wallpapers.sh"
echo "   3. Spotify nativo:          ./scripts/install-spotify.sh"
echo "   4. SDDM tema Caelestia:     ./scripts/install-sddm-caelestia.sh"
echo "   5. Otimização de sistema:   ./scripts/optimize-system.sh"
echo "================================================================"
