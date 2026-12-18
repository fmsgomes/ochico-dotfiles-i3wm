#!/usr/bin/env bash
# Installs required UI & icon fonts into ~/.local/share/fonts/i3-rice/ (no sudo needed).

set -euo pipefail

FONT_DIR="$HOME/.local/share/fonts/i3-rice"
mkdir -p "$FONT_DIR/JetBrainsMono" "$FONT_DIR/Hack" "$FONT_DIR/Rubik"

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "==> Installing JetBrainsMono Nerd Font..."
curl -fL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" -o "$TMPDIR/JetBrainsMono.tar.xz"
tar -xf "$TMPDIR/JetBrainsMono.tar.xz" -C "$FONT_DIR/JetBrainsMono"

echo "==> Installing Hack Nerd Font..."
curl -fL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.tar.xz" -o "$TMPDIR/Hack.tar.xz"
tar -xf "$TMPDIR/Hack.tar.xz" -C "$FONT_DIR/Hack"

echo "==> Installing Rubik UI Font..."
curl -fL "https://raw.githubusercontent.com/google/fonts/main/ofl/rubik/Rubik%5Bwght%5D.ttf" -o "$FONT_DIR/Rubik/Rubik.ttf"
curl -fL "https://raw.githubusercontent.com/google/fonts/main/ofl/rubik/Rubik-Italic%5Bwght%5D.ttf" -o "$FONT_DIR/Rubik/Rubik-Italic.ttf"

echo "==> Installing feather.ttf (Rofi powermenu icons)..."
curl -fL "https://raw.githubusercontent.com/adi1090x/polybar-themes/master/fonts/feather.ttf" -o "$FONT_DIR/feather.ttf"

echo "==> Refreshing font cache..."
fc-cache -f "$HOME/.local/share/fonts"
echo "Fonts installed successfully."
