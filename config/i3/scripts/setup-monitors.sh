#!/usr/bin/env bash
# Configures monitors in X11/i3 matching the existing GNOME layout:
# External monitor (HDMI*/DP*) ABOVE (0x0), laptop screen (eDP*) BELOW (0x<ext_h>) as primary.

set -u

XRANDR_OUT="$(xrandr --query 2>/dev/null || true)"
[[ -z "$XRANDR_OUT" ]] && exit 0

INTERNAL="$(printf '%s\n' "$XRANDR_OUT" | awk '/ connected/{print $1}' | grep -E '^eDP' | head -n1 || true)"
EXTERNAL="$(printf '%s\n' "$XRANDR_OUT" | awk '/ connected/{print $1}' | grep -E '^(HDMI|DP|DisplayPort)' | head -n1 || true)"
DISCONNECTED="$(printf '%s\n' "$XRANDR_OUT" | awk '/ disconnected/{print $1}' || true)"

# Build --off args for disconnected outputs
OFF_ARGS=()
for out in $DISCONNECTED; do
    OFF_ARGS+=(--output "$out" --off)
done

# Helper: find preferred mode (WxH) and highest refresh rate for an output
get_best_mode() {
    local output="$1"
    printf '%s\n' "$XRANDR_OUT" | awk -v out="$output" '
        $1 == out && $2 == "connected" { in_out = 1; next }
        in_out && /^[^ ]/ { exit }
        in_out && /^ +[0-9]+x[0-9]+/ {
            mode = $1
            max_r = 0
            for (i = 2; i <= NF; i++) {
                r = $i
                gsub(/[*+]/, "", r)
                if (r + 0 > max_r) max_r = r + 0
            }
            if (best_mode == "") {
                best_mode = mode
                best_rate = max_r
            }
            if (index($0, "+") > 0) {
                best_mode = mode
                best_rate = max_r
                exit
            }
        }
        END {
            if (best_mode != "") printf "%s %.2f\n", best_mode, best_rate
        }
    '
}

if [[ -n "$INTERNAL" && -n "$EXTERNAL" ]]; then
    read -r EXT_MODE EXT_RATE <<<"$(get_best_mode "$EXTERNAL")"
    read -r INT_MODE INT_RATE <<<"$(get_best_mode "$INTERNAL")"

    EXT_H="${EXT_MODE#*x}"
    [[ ! "$EXT_H" =~ ^[0-9]+$ ]] && EXT_H=1080

    CMD=(xrandr)
    if [[ -n "${EXT_MODE:-}" && -n "${EXT_RATE:-}" ]]; then
        CMD+=(--output "$EXTERNAL" --mode "$EXT_MODE" --rate "$EXT_RATE" --pos 0x0)
    else
        CMD+=(--output "$EXTERNAL" --auto --pos 0x0)
    fi

    if [[ -n "${INT_MODE:-}" && -n "${INT_RATE:-}" ]]; then
        CMD+=(--output "$INTERNAL" --primary --mode "$INT_MODE" --rate "$INT_RATE" --pos "0x${EXT_H}")
    else
        CMD+=(--output "$INTERNAL" --primary --auto --pos "0x${EXT_H}")
    fi

    CMD+=("${OFF_ARGS[@]}")
    "${CMD[@]}" || xrandr --output "$EXTERNAL" --auto --pos 0x0 --output "$INTERNAL" --primary --auto --below "$EXTERNAL" "${OFF_ARGS[@]}"
elif [[ -n "$INTERNAL" ]]; then
    read -r INT_MODE INT_RATE <<<"$(get_best_mode "$INTERNAL")"
    if [[ -n "${INT_MODE:-}" && -n "${INT_RATE:-}" ]]; then
        xrandr --output "$INTERNAL" --primary --mode "$INT_MODE" --rate "$INT_RATE" --pos 0x0 "${OFF_ARGS[@]}" \
            || xrandr --output "$INTERNAL" --primary --auto --pos 0x0 "${OFF_ARGS[@]}"
    else
        xrandr --output "$INTERNAL" --primary --auto --pos 0x0 "${OFF_ARGS[@]}"
    fi
elif [[ -n "$EXTERNAL" ]]; then
    xrandr --output "$EXTERNAL" --primary --auto --pos 0x0 "${OFF_ARGS[@]}"
fi
