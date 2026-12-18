#!/usr/bin/env bash
# Fixes DAMX (DivAcerManagerMax) cooling/fan control on kernel 7.0.0-44-generic
# AND registers linuwu_sense in DKMS so it auto-rebuilds on every future Ubuntu kernel update!

set -euo pipefail

SRC_BASE="$HOME/Downloads/DAMX-1.0.2/Linuwu-Sense"
PKG_NAME="linuwu_sense"
PKG_VER="1.0.2"
DKMS_SRC="/usr/src/${PKG_NAME}-${PKG_VER}"

if [[ ! -f "${SRC_BASE}/src/linuwu_sense.c" ]]; then
    echo "ERRO: Código-fonte não encontrado em ${SRC_BASE}/src/linuwu_sense.c" >&2
    exit 1
fi

echo "==> 1/5 Instalando DKMS (se necessário)..."
if ! command -v dkms >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y dkms
fi

echo "==> 2/5 Preparando código-fonte limpo em ${DKMS_SRC}..."
sudo dkms remove -m "${PKG_NAME}" -v "${PKG_VER}" --all 2>/dev/null || true
sudo rm -rf "${DKMS_SRC}"
sudo install -d -m 0755 "${DKMS_SRC}/src"
sudo cp "${SRC_BASE}/Makefile" "${DKMS_SRC}/Makefile"
sudo cp "${SRC_BASE}/src/linuwu_sense.c" "${DKMS_SRC}/src/linuwu_sense.c"

sudo tee "${DKMS_SRC}/dkms.conf" >/dev/null <<'EOF'
PACKAGE_NAME="linuwu_sense"
PACKAGE_VERSION="1.0.2"
BUILT_MODULE_NAME[0]="linuwu_sense"
BUILT_MODULE_LOCATION[0]="src"
DEST_MODULE_LOCATION[0]="/updates/dkms"
AUTOINSTALL="yes"
MAKE[0]="make -C ${kernel_source_dir} M=${dkms_tree}/${PACKAGE_NAME}/${PACKAGE_VERSION}/build modules"
CLEAN="make -C ${kernel_source_dir} M=${dkms_tree}/${PACKAGE_NAME}/${PACKAGE_VERSION}/build clean"
EOF

echo "==> 3/5 Compilando e instalando linuwu_sense via DKMS para o kernel $(uname -r)..."
sudo dkms add -m "${PKG_NAME}" -v "${PKG_VER}"
sudo dkms build -m "${PKG_NAME}" -v "${PKG_VER}"
sudo dkms install -m "${PKG_NAME}" -v "${PKG_VER}" --force
sudo depmod -a

echo "==> 4/5 Carregando módulo linuwu_sense e aplicando permissões..."
sudo rmmod acer_wmi 2>/dev/null || true
sudo rmmod linuwu_sense 2>/dev/null || true
sudo modprobe linuwu_sense

if [[ -f /etc/tmpfiles.d/linuwu_sense.conf ]]; then
    sudo systemd-tmpfiles --create /etc/tmpfiles.d/linuwu_sense.conf || true
fi

echo "==> 5/5 Reiniciando damx-daemon.service..."
sudo systemctl restart damx-daemon.service
sleep 1.5

echo ""
echo "=== VERIFICAÇÃO ==="
echo "DKMS:"
dkms status "${PKG_NAME}"
echo ""
echo "Módulo carregado:"
lsmod | grep -i linuwu_sense || true
echo ""
echo "Sysfs nitro_sense:"
ls -la /sys/module/linuwu_sense/drivers/platform:acer-wmi/acer-wmi/nitro_sense/ 2>/dev/null || true
echo ""
echo "Últimos logs do DAMX-Daemon:"
journalctl -u damx-daemon.service -n 12 --no-pager

echo ""
echo "================================================================"
echo " DAMX corrigido! Agora o driver linuwu_sense está no DKMS"
echo " e será recompilado automaticamente em futuras atualizações do kernel."
echo "================================================================"
