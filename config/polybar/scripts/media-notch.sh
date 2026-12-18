#!/usr/bin/env bash
# Zero-polling event-driven Caelestia media notch for Polybar (0% idle CPU).

set -u

command -v playerctl >/dev/null 2>&1 || exit 0

format_line() {
    local status="$1" title="$2" artist="$3"
    if [[ "$status" != "Playing" && "$status" != "Paused" ]] || [[ -z "$title" ]]; then
        echo ""
        return
    fi

    local text="$title"
    [[ -n "$artist" ]] && text="${title} · ${artist}"
    if (( ${#text} > 34 )); then
        text="${text:0:33}…"
    fi

    if [[ "$status" == "Playing" ]]; then
        printf '  %s\n' "$text"
    else
        printf '  %s\n' "$text"
    fi
}

if [[ "${1:-}" == "--follow" ]]; then
    # Initial state
    format_line \
        "$(playerctl status 2>/dev/null || true)" \
        "$(playerctl metadata title 2>/dev/null || true)" \
        "$(playerctl metadata artist 2>/dev/null || true)"

    # Block silently on MPRIS D-Bus events (zero polling!)
    playerctl --follow metadata --format '{{status}}|||{{title}}|||{{artist}}' 2>/dev/null | \
    while IFS= read -r line; do
        status="${line%%|||*}"
        rest="${line#*|||}"
        title="${rest%%|||*}"
        artist="${rest#*|||}"
        format_line "$status" "$title" "$artist"
    done
else
    format_line \
        "$(playerctl status 2>/dev/null || true)" \
        "$(playerctl metadata title 2>/dev/null || true)" \
        "$(playerctl metadata artist 2>/dev/null || true)"
fi
