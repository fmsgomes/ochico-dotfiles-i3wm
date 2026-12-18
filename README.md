<p align="right">
  <strong>🇺🇸 English</strong> | <a href="README.pt-BR.md">🇧🇷 Português</a>
</p>

# ochico-dotfiles-i3wm

Complete **i3wm + Caelestia Material 3** dotfiles for **Ubuntu 24.04 LTS** (laptop with stacked dual monitors `HDMI` on top / `eDP` on bottom, ABNT2 `br` keyboard, and AMD + NVIDIA hybrid GPU).

## Preview

### Desktop + Caelestia Polybar
![Desktop](screenshots/01-desktop.jpg)

### Frosted Glass Launcher (`Super + Z`)
![Caelestia Launcher](screenshots/02-launcher.png)

### Visual Wallpaper Gallery + Dynamic Theme (`Super + Shift + W`)
![Wallpaper Gallery](screenshots/03-wallpapers.png)

### Tiling + Frosted Glass Kitty + Rounded GLSL Borders + Dunst
![Terminal and Notifications](screenshots/04-terminal-dashboard.png)

## Key Features

- **Wallpaper-driven Material 3 dynamic palette (`config/i3/scripts/caelestia-theme.py`)**: automatically extracts a matching color scheme (Celestial Monochrome or Material 3 Dark Tonal Spot) and syncs **i3, Polybar, Rofi, Dunst, Kitty, and Firefox**.
- **Visual Wallpaper Gallery (`Super + Shift + W`)**: 4×2 Rofi thumbnail grid with cached previews and live theme morphing (`Super + Alt + W` for random).
- **Floating Pill Polybar across dual monitors**: pill-styled workspaces, event-driven media notch (`playerctl --follow`, 0% idle CPU), Wi-Fi, battery, perceptual volume, and system tray.
- **Picom frosted glass & rounded GLSL borders**: `dual_kawase` blur, custom GLSL closed rounded-corner borders, and translucent blur exclusively on Firefox's Home / New Tab screen (keeping websites and fullscreen videos 100% opaque).
- **Perceptual linear-dB volume control (`0%–100%`)**: smooth, gradual attenuation across the entire range with 100% mapped to full hardware/PipeWire gain.
- **Spotify Ghost Screen (`Super + M`)**: floating centered window in the i3 `scratchpad` (never tiles side-by-side, keeps playing quietly in the background).
- **Tech-styled & optimized Firefox (`firefox/`)**: rounded vertical tabs with glowing active indicator, minimalist dot-grid New Tab dashboard, X11 EGL WebRender, lightweight CSS mode for WhatsApp Web, and telemetry/Glean disabled.
- **Caelestia SDDM login theme (`sddm-caelestia/`)**: preserves both `i3` and `Ubuntu GNOME` sessions.
- **System helper scripts (`scripts/`)**: APT packages, fonts, curated 4K wallpapers, native Spotify APT installer, Acer DAMX (`linuwu_sense`) DKMS fix, and kernel/zram/daemon performance tuning.

## Repository Structure

```text
.
├── install.sh                 # Main installer (configs, Firefox, fonts, autotiling)
├── config/                    # ~/.config/{i3,polybar,picom,rofi,dunst,kitty,caelestia,gtk-3.0,gtk-4.0,ranger,cava}
├── home/                      # ~/.gtkrc-2.0
├── firefox/                   # user.js + chrome/{userChrome.css,userContent.css,caelestia-colors.css}
├── sddm-caelestia/            # Caelestia QML theme for SDDM
├── wallpapers/                # Default monochrome cloud wallpaper
└── scripts/
    ├── install-packages.sh    # Installs required APT packages on Ubuntu 24.04
    ├── install-fonts.sh       # Installs JetBrainsMono NF, Hack NF, Rubik, and feather
    ├── download-wallpapers.sh # Downloads the 13 curated 4K wallpapers
    ├── install-spotify.sh     # Installs official native Spotify APT client
    ├── install-sddm-caelestia.sh
    ├── fix-damx.sh            # Fixes Acer Nitro/Predator DAMX (linuwu_sense) via DKMS
    └── optimize-system.sh     # Kernel VM tuning, zram, irqbalance, and unused daemons
```

## Quick Install (Ubuntu 24.04)

```bash
git clone https://github.com/fmsgomes/ochico-dotfiles-i3wm.git
cd ochico-dotfiles-i3wm

# 1. Install dotfiles, Firefox theme, fonts, and autotiling (with automatic backup)
./install.sh

# 2. Install system APT packages (requires sudo)
./scripts/install-packages.sh

# 3. Optional extras
./scripts/download-wallpapers.sh
./scripts/install-spotify.sh
sudo ./scripts/install-sddm-caelestia.sh
./scripts/optimize-system.sh
# ./scripts/fix-damx.sh  # Only for Acer Nitro/Predator laptops using DAMX
```

## Main Keybindings (`Super` = Windows key)

| Shortcut | Action |
| --- | --- |
| `Super + Enter` / `Super + T` | Open terminal (Kitty) |
| `Super + W` | Open Firefox |
| `Super + M` | Show / hide **Spotify** (ghost screen / scratchpad) |
| `Super + Z` | App launcher (Rofi Caelestia) |
| `Super + N` / `Super + Shift + D` | Caelestia Control Center / Dashboard |
| `Super + Shift + W` | Visual Wallpaper Gallery + dynamic theme |
| `Super + Alt + W` | Random wallpaper + dynamic theme |
| `Super + Q` / `Super + Shift + Q` | Close focused window |
| `Super + 1..0` | Switch workspace (`Super + Shift + 1..0` moves window) |
| `Super + Ctrl + ↑ / ↓` | Move workspace between monitors (`HDMI` / `eDP`) |
| `Super + Alt + M` | Re-apply monitor layout + wallpaper + Polybar |
| `Super + Shift + S` / `Print` | Region screenshot / screenshot menu |
| `Super + Delete` / `Ctrl + Alt + Del` | Session / power menu |
| `Super + F1` / `Super + ?` | Open interactive keybindings cheatsheet |
