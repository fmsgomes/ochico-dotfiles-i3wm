<p align="right">
  <strong>🇧🇷 Português</strong> | <a href="README.en.md">🇺🇸 English</a>
</p>

# ochico-dotfiles-i3wm

Dotfiles completos de **i3wm + estética Caelestia Material 3** para **Ubuntu 24.04 LTS** (notebook com 2 monitores empilhados `HDMI` em cima / `eDP` embaixo, teclado ABNT2 `br` e GPU híbrida AMD + NVIDIA).

## Preview

### Desktop + Polybar Caelestia
![Desktop](screenshots/01-desktop.jpg)

### Launcher Frosted Glass (`Super + Z`)
![Launcher Caelestia](screenshots/02-launcher.png)

### Galeria Visual de Wallpapers + Tema Dinâmico (`Super + Shift + W`)
![Galeria de Wallpapers](screenshots/03-wallpapers.png)

### Tiling + Kitty Frosted Glass + Bordas GLSL Arredondadas + Dunst
![Terminal e Notificações](screenshots/04-terminal-dashboard.png)

## Principais Recursos

- **Paleta dinâmica Material 3 baseada no wallpaper (`config/i3/scripts/caelestia-theme.py`)**: extrai automaticamente o esquema de cores (Celestial Monochrome ou Material 3 Dark Tonal Spot) e sincroniza **i3, Polybar, Rofi, Dunst, Kitty e Firefox**.
- **Galeria visual de Wallpapers (`Super + Shift + W`)**: grade 4×2 no Rofi com miniaturas em cache + troca dinâmica de tema (`Super + Alt + W` para aleatório).
- **Polybar flutuante em pílula nos 2 monitores**: workspaces em pílulas, notch de mídia orientado a eventos (`playerctl --follow`, 0% CPU ocioso), Wi-Fi, bateria, volume perceptual e bandeja do sistema.
- **Picom com vidro fosco e bordas GLSL arredondadas**: blur `dual_kawase`, shaders de bordas arredondadas fechadas e transparência exclusiva na tela inicial do Firefox (mantendo sites e vídeos 100% opacos).
- **Controle de volume perceptual linear em dB (`0%–100%`)**: diminuição gradual real sem mudo prematuro nos 50% e 100% no ganho máximo.
- **Spotify na tela fantasma (`Super + M`)**: janela flutuante centralizada no `scratchpad` do i3 (nunca abre lado a lado, roda em segundo plano).
- **Firefox tecnológico otimizado (`firefox/`)**: abas verticais em pílulas com indicador luminoso, Nova Aba estilo dashboard tech, X11 EGL WebRender, modo leve para WhatsApp Web e telemetria/Glean desativados.
- **Tema de login SDDM Caelestia (`sddm-caelestia/`)**: preserva ambas as sessões (`i3` e `Ubuntu GNOME`).
- **Scripts de sistema (`scripts/`)**: pacotes APT, fontes, wallpapers 4K, Spotify nativo, correção DKMS do Acer DAMX (`linuwu_sense`) e otimização de kernel/zram/daemons.

## Estrutura do Repositório

```text
.
├── install.sh                 # Instalador principal (configs, Firefox, fontes, autotiling)
├── config/                    # ~/.config/{i3,polybar,picom,rofi,dunst,kitty,caelestia,gtk-3.0,gtk-4.0,ranger,cava}
├── home/                      # ~/.gtkrc-2.0
├── firefox/                   # user.js + chrome/{userChrome.css,userContent.css,caelestia-colors.css}
├── sddm-caelestia/            # Tema QML Caelestia para SDDM
├── wallpapers/                # Wallpaper padrão (nuvem monocromática)
└── scripts/
    ├── install-packages.sh    # Instala pacotes APT no Ubuntu 24.04
    ├── install-fonts.sh       # Instala JetBrainsMono NF, Hack NF, Rubik e feather
    ├── download-wallpapers.sh # Baixa os 13 wallpapers 4K curados
    ├── install-spotify.sh     # Instala Spotify nativo (repositório oficial APT)
    ├── install-sddm-caelestia.sh
    ├── fix-damx.sh            # Corrige driver linuwu_sense (Acer Nitro/DAMX) via DKMS
    └── optimize-system.sh     # Ajustes de kernel VM, zram, irqbalance e daemons
```

## Instalação Rápida (Ubuntu 24.04)

```bash
git clone https://github.com/fmsgomes/ochico-dotfiles-i3wm.git
cd ochico-dotfiles-i3wm

# 1. Instalar dotfiles, tema do Firefox, fontes e autotiling (com backup automático)
./install.sh

# 2. Instalar pacotes do sistema (requer sudo)
./scripts/install-packages.sh

# 3. Opcionais
./scripts/download-wallpapers.sh
./scripts/install-spotify.sh
sudo ./scripts/install-sddm-caelestia.sh
./scripts/optimize-system.sh
# ./scripts/fix-damx.sh  # Apenas notebooks Acer Nitro/Predator com DAMX
```

## Atalhos Principais (`Super` = tecla Windows)

| Atalho | Ação |
| --- | --- |
| `Super + Enter` / `Super + T` | Abrir terminal (Kitty) |
| `Super + W` | Abrir Firefox |
| `Super + M` | Abrir / esconder **Spotify** (tela fantasma / scratchpad) |
| `Super + Z` | Launcher de aplicativos (Rofi Caelestia) |
| `Super + N` / `Super + Shift + D` | Control Center / Dashboard Caelestia |
| `Super + Shift + W` | Galeria visual de Wallpapers + tema dinâmico |
| `Super + Alt + W` | Wallpaper aleatório + tema dinâmico |
| `Super + Q` / `Super + Shift + Q` | Fechar janela em foco |
| `Super + 1..0` | Trocar de workspace (`Super + Shift + 1..0` move janela) |
| `Super + Ctrl + ↑ / ↓` | Mover workspace entre monitores (`HDMI` / `eDP`) |
| `Super + Alt + M` | Reaplicar layout de monitores + wallpaper + Polybar |
| `Super + Shift + S` / `Print` | Screenshot de região / menu de screenshot |
| `Super + Delete` / `Ctrl + Alt + Del` | Menu de sessão / energia |
| `Super + F1` / `Super + ?` | Abrir cola interativa completa de atalhos |
