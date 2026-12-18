#!/usr/bin/env bash
# System-level smoothness & responsiveness optimizer for Ubuntu 24.04 desktop/laptop (15GB RAM / 16 threads)
# Safe & reversible: tunes kernel VM/IO, enables zram compressed RAM swap + irqbalance,
# and disables unused background daemons (ModemManager, cups-browsed).
# Optional flag: --disable-waydroid  (stops Waydroid/LXC/dnsmasq from auto-starting at boot)

set -euo pipefail

DISABLE_WAYDROID=false
[[ "${1:-}" == "--disable-waydroid" ]] && DISABLE_WAYDROID=true

echo "==> 1/4 Aplicando ajustes de kernel (VM / memória / responsividade)..."
sudo tee /etc/sysctl.d/99-desktop-smoothness.conf >/dev/null <<'EOF'
# Prefer keeping active apps & filesystem metadata in RAM (15 GB)
vm.swappiness = 10
vm.vfs_cache_pressure = 50
# Avoid micro-stutters from large dirty writeback flushes on NVMe
vm.dirty_background_ratio = 5
vm.dirty_ratio = 10
# Optimal for zram / SSD
vm.page-cluster = 0
EOF
sudo sysctl --system >/dev/null

echo "==> 2/4 Instalando zram-tools (swap comprimido em RAM) e irqbalance..."
sudo apt-get update
sudo apt-get install -y zram-tools irqbalance

sudo tee /etc/default/zramswap >/dev/null <<'EOF'
ALGO=zstd
PERCENT=25
PRIORITY=100
EOF
sudo systemctl enable --now zramswap.service
sudo systemctl enable --now irqbalance.service

echo "==> 3/4 Desativando daemons de fundo não utilizados (ModemManager e cups-browsed)..."
for svc in ModemManager.service cups-browsed.service; do
    if systemctl is-enabled "$svc" >/dev/null 2>&1 || systemctl is-active "$svc" >/dev/null 2>&1; then
        sudo systemctl disable --now "$svc" || true
    fi
done

if [[ "$DISABLE_WAYDROID" == true ]]; then
    echo "==> 3b/4 Desativando autostart do Waydroid/LXC (você ainda pode iniciar manualmente quando precisar)..."
    for svc in waydroid-container.service lxc-monitord.service lxcfs.service lxc-net.service; do
        if systemctl list-unit-files "$svc" >/dev/null 2>&1; then
            sudo systemctl disable --now "$svc" 2>/dev/null || true
        fi
    done
fi

echo "==> 4/4 Verificando resultado..."
sysctl vm.swappiness vm.vfs_cache_pressure vm.dirty_ratio
swapon --show
systemctl is-active irqbalance.service zramswap.service

echo ""
echo "================================================================"
echo " Otimizações de sistema aplicadas com sucesso!"
echo " Dica: se não usa Waydroid em todo boot, rode também:"
echo "   $HOME/workspace/pessoal/rice_i3wm/optimize-system.sh --disable-waydroid"
echo "================================================================"
