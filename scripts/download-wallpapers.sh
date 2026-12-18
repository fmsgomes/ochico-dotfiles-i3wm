#!/usr/bin/env bash
# Downloads the curated 4K dark/atmospheric wallpapers into ~/Pictures/Wallpapers/.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WALL_DIR="$HOME/Pictures/Wallpapers"
mkdir -p "$WALL_DIR"

# Copy bundled monochrome cloud wallpaper
if [[ -f "$SCRIPT_DIR/../wallpapers/00-nuvem-atual.png" ]]; then
    cp -f "$SCRIPT_DIR/../wallpapers/00-nuvem-atual.png" "$WALL_DIR/00-nuvem-atual.png"
fi

URLS=(
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/peak-in-the-clouds.jpg"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/midnight-reflections-moonlit-sea.jpg"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/northern-night.jpg"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/Space-Nebula.png"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/blackhole.jpg"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/Nocturne-of-Steel-and-Glass.png"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/Solitary-Glow.png"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/abstract-dark.png"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/chromatic-waves.png"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/city-rain.png"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/solitary-peaks.jpg"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/moonlight.jpg"
  "https://raw.githubusercontent.com/mylinuxforwork/wallpaper/main/dark-waves.jpg"
)

echo "==> Downloading curated wallpapers into $WALL_DIR..."
printf '%s\n' "${URLS[@]}" | xargs -P 6 -I {} bash -c '
  url="$1"
  dest="'"$WALL_DIR"'/$(basename "$url")"
  if [[ ! -f "$dest" ]]; then
    curl -fsSL "$url" -o "$dest" || rm -f "$dest"
  fi
' _ {}

echo "Wallpapers ready: $(ls -1 "$WALL_DIR" | wc -l) files."
