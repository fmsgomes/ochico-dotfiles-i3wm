#!/usr/bin/env bash
# Installs SDDM with the custom Caelestia Material 3 dark login theme on Ubuntu 24.04.
# Preserves both i3wm and Ubuntu GNOME sessions; takes effect on next reboot/logout
# (does NOT kill your current desktop session).

set -euo pipefail

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "Execute com sudo: sudo $0"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_THEME="${SCRIPT_DIR}/../sddm-caelestia"
DST_THEME="/usr/share/sddm/themes/caelestia"
REAL_USER="${SUDO_USER:-$(logname 2>/dev/null || echo "$USER")}"
REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"

if [[ ! -d "$SRC_THEME" ]]; then
    echo "Erro: pasta do tema nao encontrada em $SRC_THEME"
    exit 1
fi

echo "==> 1/5 Instalando SDDM e modulos Qt5 QML (sem puxar KDE/Plasma)..."
echo "sddm shared/default-x-display-manager select sddm" | debconf-set-selections
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    sddm \
    qml-module-qtquick2 \
    qml-module-qtquick-window2 \
    qml-module-qtquick-controls2 \
    qml-module-qtquick-layouts \
    qml-module-qtquick-templates2 \
    qml-module-qtgraphicaleffects

echo "==> 2/5 Instalando tema Caelestia em ${DST_THEME}..."
rm -rf "$DST_THEME"
mkdir -p "$DST_THEME"
cp -a "${SRC_THEME}/." "${DST_THEME}/"

# Sync latest Caelestia palette from user's home if available
PALETTE_JSON="${REAL_HOME}/.config/caelestia/palette.json"
if [[ -f "$PALETTE_JSON" ]] && command -v python3 >/dev/null 2>&1; then
    python3 - "$PALETTE_JSON" "${DST_THEME}/theme.conf" <<'PY'
import json, sys
p = json.load(open(sys.argv[1]))
conf = f"""[General]
Background=background.png
Surface={p.get('surface', '#111214')}
SurfaceContainer={p.get('surface_container', '#202226')}
SurfaceHigh={p.get('surface_high', '#2A2E33')}
OutlineVariant={p.get('outline_variant', '#40454C')}
OnSurface={p.get('on_surface', '#E1E7EF')}
OnSurfaceVariant={p.get('on_surface_variant', '#A5ACB7')}
Primary={p.get('primary', '#9EC0EF')}
OnPrimary={p.get('on_primary', '#15191E')}
Tertiary={p.get('tertiary', '#BF9DDB')}
Error={p.get('error', '#F2B8B5')}
Warning={p.get('warning', '#EFE0B0')}
"""
open(sys.argv[2], "w").write(conf)
PY
fi

chown -R root:root "$DST_THEME"
find "$DST_THEME" -type d -exec chmod 755 {} +
find "$DST_THEME" -type f -exec chmod 644 {} +

echo "==> 3/5 Configurando SDDM (/etc/sddm.conf.d/10-caelestia.conf)..."
mkdir -p /etc/sddm.conf.d
cat <<'EOF' > /etc/sddm.conf.d/10-caelestia.conf
[Theme]
Current=caelestia
CursorTheme=Adwaita
CursorSize=24

[General]
Numlock=on
InputMethod=

[X11]
ServerArguments=-nolisten tcp
DisplayCommand=/usr/share/sddm/scripts/Xsetup
EOF
chmod 644 /etc/sddm.conf.d/10-caelestia.conf

echo "==> 4/5 Configurando teclado PT-BR ABNT2 e monitores na tela de login..."
mkdir -p /usr/share/sddm/scripts
if [[ -f /usr/share/sddm/scripts/Xsetup && ! -f /usr/share/sddm/scripts/Xsetup.bak ]]; then
    cp /usr/share/sddm/scripts/Xsetup /usr/share/sddm/scripts/Xsetup.bak
fi
cat <<'EOF' > /usr/share/sddm/scripts/Xsetup
#!/bin/sh
# Caelestia SDDM Xsetup: PT-BR ABNT2 keyboard + dual-monitor layout (HDMI above eDP)

if command -v setxkbmap >/dev/null 2>&1; then
    setxkbmap -model pc105 -layout br
fi

if command -v xrandr >/dev/null 2>&1; then
    INTERNAL="$(xrandr --query 2>/dev/null | awk '/ connected/{print $1}' | grep -E '^eDP' | head -n1)"
    EXTERNAL="$(xrandr --query 2>/dev/null | awk '/ connected/{print $1}' | grep -E '^(HDMI|DP|DisplayPort)' | head -n1)"
    if [ -n "$INTERNAL" ] && [ -n "$EXTERNAL" ]; then
        xrandr --output "$EXTERNAL" --auto --pos 0x0 --output "$INTERNAL" --primary --auto --below "$EXTERNAL" 2>/dev/null || true
    elif [ -n "$INTERNAL" ]; then
        xrandr --output "$INTERNAL" --primary --auto 2>/dev/null || true
    fi
fi
EOF
chmod 755 /usr/share/sddm/scripts/Xsetup

echo "==> 5/5 Ativando SDDM para o proximo boot (sem encerrar a sessao atual)..."
echo "/usr/bin/sddm" > /etc/X11/default-display-manager
systemctl disable gdm3 2>/dev/null || true
systemctl enable --force sddm

echo ""
echo "====================================================================="
echo " SDDM Caelestia instalado com sucesso!"
echo ""
echo " Para PRE-VISUALIZAR a tela de login agora (sem deslogar):"
echo "   sddm-greeter --test-mode --theme /usr/share/sddm/themes/caelestia"
echo ""
echo " A nova tela de login entra em vigor no proximo boot/reinicializacao."
echo " (Suas sessoes 'i3' e 'Ubuntu' continuam disponiveis no canto inferior esquerdo.)"
echo ""
echo " Para voltar ao GDM3 padrao do Ubuntu a qualquer momento:"
echo "   sudo systemctl disable sddm && sudo systemctl enable --force gdm3 && echo /usr/sbin/gdm3 | sudo tee /etc/X11/default-display-manager"
echo "====================================================================="
