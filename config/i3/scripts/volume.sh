#!/usr/bin/env bash
# Perceptual linear-dB volume control (0%–100% UI mapped to 0%–150% PipeWire / -24dB..+10.57dB)
# Guarantees:
#   - 100% UI = maximum loudness (150% PipeWire / +10.57 dB, matching GNOME Over-Amplification)
#   - Smooth ~1.8 dB gradual decrease per 5% step all the way down to 5% (50% = -7.5 dB, clearly audible!)
#   - 0% UI = completely silent
#   - Never exceeds 100% UI

set -u

# Exact perceptual linear-dB lookup table: index i (0..20) = UI percentage (i * 5)% -> PipeWire %
PA_TABLE=(0 40 43 46 49 53 56 61 65 70 75 80 86 92 99 106 113 122 130 140 150)

get_pa_pct() {
    local v
    v="$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -oE '[0-9]+%' | head -n1 | tr -d '%')"
    [[ ! "${v:-}" =~ ^[0-9]+$ ]] && v=0
    echo "$v"
}

is_muted() {
    [[ "$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')" == "yes" ]]
}

# Find nearest table index (0..20) for a given PipeWire %
pa_to_idx() {
    local pa="$1"
    (( pa <= 0 )) && { echo 0; return; }
    (( pa >= 150 )) && { echo 20; return; }

    local best_i=1 best_diff=9999 i diff
    for i in $(seq 1 20); do
        diff=$(( pa - PA_TABLE[i] ))
        (( diff < 0 )) && diff=$(( -diff ))
        if (( diff < best_diff )); then
            best_diff=$diff
            best_i=$i
        fi
    done
    echo "$best_i"
}

set_idx() {
    local idx="$1"
    (( idx < 0 )) && idx=0
    (( idx > 20 )) && idx=20
    local pa="${PA_TABLE[$idx]}"
    pactl set-sink-volume @DEFAULT_SINK@ "${pa}%"
}

get_ui_pct() {
    local pa idx
    pa="$(get_pa_pct)"
    idx="$(pa_to_idx "$pa")"
    echo $(( idx * 5 ))
}

read_theme_color() {
    local key="$1" fallback="$2" val=""
    if [[ -f "$HOME/.config/caelestia/colors.ini" ]]; then
        val="$(awk -F'=' -v k="$key" '$1 ~ "^[[:space:]]*"k"[[:space:]]*$" {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$HOME/.config/caelestia/colors.ini" 2>/dev/null || true)"
    fi
    echo "${val:-$fallback}"
}

print_polybar_line() {
    local c_primary c_text c_error c_muted
    c_primary="$(read_theme_color primary '#DCE0F0')"
    c_text="$(read_theme_color on-surface '#ECEEF5')"
    c_error="$(read_theme_color error '#F2B8B5')"
    c_muted="$(read_theme_color outline '#6E7285')"

    if is_muted; then
        echo "%{F${c_error}}%{T2}%{T-} %{F${c_muted}}mute%{F-}"
        return
    fi
    local ui icon
    ui="$(get_ui_pct)"
    if (( ui == 0 )); then
        icon=""
    elif (( ui <= 45 )); then
        icon=""
    else
        icon=""
    fi
    echo "%{F${c_primary}}%{T2}${icon}%{T-} %{F${c_text}}${ui}%%{F-}"
}

case "${1:-}" in
    percent)
        if is_muted; then
            echo "Mudo"
        else
            echo "$(get_ui_pct)%"
        fi
        exit 0
        ;;
    polybar-tail)
        print_polybar_line
        pactl subscribe 2>/dev/null | while IFS= read -r line; do
            if [[ "$line" == *"on sink"* || "$line" == *"on server"* ]]; then
                print_polybar_line
            fi
        done
        exit 0
        ;;
    up)
        pactl set-sink-mute @DEFAULT_SINK@ 0
        CUR_IDX="$(pa_to_idx "$(get_pa_pct)")"
        NEXT_IDX=$(( CUR_IDX + 1 ))
        (( NEXT_IDX > 20 )) && NEXT_IDX=20
        set_idx "$NEXT_IDX"
        ;;
    down)
        CUR_IDX="$(pa_to_idx "$(get_pa_pct)")"
        NEXT_IDX=$(( CUR_IDX - 1 ))
        (( NEXT_IDX < 0 )) && NEXT_IDX=0
        set_idx "$NEXT_IDX"
        ;;
    mute)
        pactl set-sink-mute @DEFAULT_SINK@ toggle
        ;;
    mic)
        pactl set-source-mute @DEFAULT_SOURCE@ toggle
        exit 0
        ;;
esac

if command -v dunstify >/dev/null 2>&1; then
    if is_muted; then
        dunstify -a "volume" -u low -r 9993 -h int:value:0 "Volume" "Silenciado"
    else
        UI="$(get_ui_pct)"
        dunstify -a "volume" -u low -r 9993 -h int:value:"$UI" "Volume" "${UI}%"
    fi
fi
