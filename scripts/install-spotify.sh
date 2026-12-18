#!/usr/bin/env bash
# Installs official native Spotify client (APT) for Ubuntu 24.04.

set -euo pipefail

echo "==> Adding official Spotify APT signing key..."
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.gpg \
    | sudo gpg --dearmor --yes -o /etc/apt/keyrings/spotify.gpg
sudo chmod a+r /etc/apt/keyrings/spotify.gpg

echo "==> Adding Spotify APT repository..."
echo "deb [signed-by=/etc/apt/keyrings/spotify.gpg] https://repository.spotify.com stable non-free" \
    | sudo tee /etc/apt/sources.list.d/spotify.list >/dev/null

echo "==> Installing spotify-client..."
sudo apt update
sudo apt install -y spotify-client

echo ""
echo "================================================================"
echo " Spotify instalado com sucesso!"
echo " Pressione Super + M para abrir/esconder o Spotify na tela fantasma."
echo "================================================================"
