#!/usr/bin/env bash
# Caelestia Quick Dashboard / Control Center for i3wm

set -u

THEME="$HOME/.config/rofi/caelestia/dashboard.rasi"

UPTIME="$(uptime -p | sed 's/^up //')"
BAT_CAP="$(cat /sys/class/power_supply/BAT1/capacity 2>/dev/null || echo 'N/A')"
BAT_ST="$(cat /sys/class/power_supply/BAT1/status 2>/dev/null || echo '')"
VOL="$(~/.config/i3/scripts/volume.sh percent 2>/dev/null || echo 'N/A')"
BRI="$(brightnessctl -m 2>/dev/null | awk -F, '{print $4}' || echo 'N/A')"
WIFI="$(nmcli -t -f active,ssid dev wifi 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}')"
[[ -z "$WIFI" ]] && WIFI="Desconectado"
TRACK="$(playerctl metadata --format '{{title}} - {{artist}}' 2>/dev/null | cut -c1-36 || true)"
[[ -z "$TRACK" ]] && TRACK="Nenhuma mídia tocando"

HEADER="✦  Caelestia Control Center
Uptime: ${UPTIME}
Wi-Fi: ${WIFI}   ·   Bat: ${BAT_CAP}% (${BAT_ST})
Vol: ${VOL}   ·   Brilho: ${BRI}
Mídia: ${TRACK}"

OPT_SPOT="   Abrir / Esconder Spotify (Tela fantasma)"
OPT_DAMX="   Refrigeração / Fans (DAMX)"
OPT_WALL="   Galeria de Wallpapers (Caelestia)"
OPT_RAND="   Wallpaper Aleatório + Tema Dinâmico"
OPT_PLAY="   Play / Pausar mídia"
OPT_NEXT="   Próxima faixa"
OPT_MUTE="   Silenciar / Ativar som"
OPT_WIFI="   Configurar Wi-Fi"
OPT_BT="   Gerenciar Bluetooth"
OPT_MON="   Reaplicar Monitores (HDMI + Notebook)"
OPT_SHOT="   Capturar Tela"

CHOSEN="$(printf '%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n' \
    "$OPT_SPOT" "$OPT_DAMX" "$OPT_WALL" "$OPT_RAND" "$OPT_PLAY" "$OPT_NEXT" "$OPT_MUTE" "$OPT_WIFI" "$OPT_BT" "$OPT_MON" "$OPT_SHOT" | \
    rofi -dmenu -mesg "$HEADER" -theme "$THEME")"

case "$CHOSEN" in
    "$OPT_SPOT")  ~/.config/i3/scripts/spotify-scratchpad.sh & ;;
    "$OPT_DAMX")  /opt/damx/gui/DivAcerManagerMax & ;;
    "$OPT_WALL")  ~/.config/rofi/caelestia/wallpaper.sh & ;;
    "$OPT_RAND")  ~/.config/rofi/caelestia/wallpaper.sh --random & ;;
    "$OPT_PLAY")  playerctl play-pause ;;
    "$OPT_NEXT")  playerctl next ;;
    "$OPT_MUTE")  ~/.config/i3/scripts/volume.sh mute ;;
    "$OPT_WIFI")  nm-connection-editor & ;;
    "$OPT_BT")    blueman-manager & ;;
    "$OPT_MON")   ~/.config/i3/scripts/setup-monitors.sh && ~/.config/i3/scripts/set-wallpaper.sh && ~/.config/polybar/launch.sh ;;
    "$OPT_SHOT")  ~/.config/rofi/applets/bin/screenshot.sh ;;
esac
