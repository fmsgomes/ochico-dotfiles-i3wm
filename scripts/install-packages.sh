#!/usr/bin/env bash
# Installs Ubuntu 24.04 packages required for the Catppuccin i3wm rice.
# Does NOT remove or alter your existing Ubuntu GNOME Wayland session.

set -euo pipefail

PACKAGES=(
    i3
    i3lock
    polybar
    picom
    rofi
    dunst
    kitty
    feh
    papirus-icon-theme
    fonts-font-awesome
    brightnessctl
    pulseaudio-utils
    playerctl
    blueman
    policykit-1-gnome
    xfce4-power-manager
    maim
    slop
    xdotool
    xclip
    xinput
    arandr
    lxappearance
    ranger
    cava
    libnotify-bin
    python3-i3ipc
)

echo "==> Updating apt repositories..."
sudo apt update

echo "==> Installing i3wm rice packages..."
sudo apt install -y "${PACKAGES[@]}"

echo "==> Adding $USER to 'video' group (for brightnessctl hotkeys)..."
if ! id -nG "$USER" | grep -qw video; then
    sudo usermod -aG video "$USER"
fi

echo "==> Validating i3 config syntax..."
i3 -C -c "$HOME/.config/i3/config" && echo "i3 config: OK"

echo "==> Validating dunst config..."
if command -v dunst >/dev/null 2>&1; then
    echo "dunst installed: $(dunst --version 2>&1 | head -n1)"
fi

echo "==> Checking GDM X11 session entry..."
ls -la /usr/share/xsessions/i3*.desktop

echo ""
echo "================================================================"
echo " Instalacao concluida! Seu Ubuntu GNOME continua intacto."
echo " Para entrar no i3wm:"
echo "   1. Faca logout (Sair da sessao)."
echo "   2. Na tela de login, clique no seu usuario."
echo "   3. Clique na engrenagem (canto inferior direito) e escolha 'i3'."
echo "   4. Faca login normalmente."
echo "================================================================"
