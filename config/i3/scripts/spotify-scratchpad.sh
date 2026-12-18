#!/usr/bin/env bash
# Spotify Ghost Screen (i3 Scratchpad) smart toggle
# - NEVER lets Spotify tile side-by-side
# - Keeps Spotify running in the scratchpad ("tela fantasma") in the background
# - Press Super+M to show centered floating window; press Super+M again to hide back to ghost screen

set -u

WIN_W=1240
WIN_H=760
BG_ONLY=false
[[ "${1:-}" == "--background" ]] && BG_ONLY=true

find_spotify_bin() {
    for candidate in /usr/bin/spotify /snap/bin/spotify "$(command -v spotify 2>/dev/null || true)"; do
        if [[ -n "$candidate" && -x "$candidate" ]]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

# Inspect i3 tree: prints "<state> <con_id>" where state is:
#   none | scratchpad | current | other
inspect_spotify() {
    python3 - <<'PY'
import json, subprocess

tree = json.loads(subprocess.check_output(["i3-msg", "-t", "get_tree"], text=True))

def find_focused_ws(node, ws=None):
    if node.get("type") == "workspace":
        ws = node.get("name")
    if node.get("focused"):
        return ws
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        res = find_focused_ws(child, ws)
        if res is not None:
            return res
    return None

focused_ws = find_focused_ws(tree)

def is_spotify(node):
    wp = node.get("window_properties") or {}
    cls = (wp.get("class") or "").lower()
    inst = (wp.get("instance") or "").lower()
    title = (wp.get("title") or "").lower()
    marks = node.get("marks") or []
    return (
        "spotify" in cls
        or "spotify" in inst
        or "spotify_scratch" in marks
        or (node.get("window") and title.startswith("spotify"))
    )

def walk(node, ws=None, in_scratch=False):
    if node.get("type") == "workspace":
        ws = node.get("name")
        if ws == "__i3_scratch":
            in_scratch = True
    if node.get("window") and is_spotify(node):
        if in_scratch:
            return ("scratchpad", node["id"])
        if ws == focused_ws:
            return ("current", node["id"])
        return ("other", node["id"])
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        res = walk(child, ws, in_scratch)
        if res is not None:
            return res
    return None

res = walk(tree)
if res is None:
    print("none 0")
else:
    print(res[0], res[1])
PY
}

read -r STATE CON_ID <<<"$(inspect_spotify)"

if [[ "$STATE" == "scratchpad" ]]; then
    if [[ "$BG_ONLY" == false ]]; then
        i3-msg "[con_id=${CON_ID}] floating enable, resize set ${WIN_W} ${WIN_H}, scratchpad show, move position center, focus" >/dev/null
    fi
    exit 0
elif [[ "$STATE" == "current" ]]; then
    i3-msg "[con_id=${CON_ID}] floating enable, move scratchpad" >/dev/null
    exit 0
elif [[ "$STATE" == "other" ]]; then
    if [[ "$BG_ONLY" == true ]]; then
        i3-msg "[con_id=${CON_ID}] floating enable, move scratchpad" >/dev/null
    else
        i3-msg "[con_id=${CON_ID}] floating enable, move scratchpad, scratchpad show, resize set ${WIN_W} ${WIN_H}, move position center, focus" >/dev/null
    fi
    exit 0
fi

# Not running yet -> locate binary
SPOTIFY_BIN="$(find_spotify_bin || true)"
if [[ -z "$SPOTIFY_BIN" ]]; then
    if command -v dunstify >/dev/null 2>&1; then
        dunstify -a "Spotify" -u normal "Spotify não instalado" "Execute: $HOME/workspace/pessoal/rice_i3wm/install-spotify.sh"
    fi
    exit 1
fi

# Launch Spotify detached
nohup "$SPOTIFY_BIN" >/dev/null 2>&1 </dev/null &

# Wait up to 12s for Spotify window (handles delayed WM_CLASS cleanly)
for _ in $(seq 1 48); do
    sleep 0.25
    read -r STATE CON_ID <<<"$(inspect_spotify)"
    if [[ "$STATE" != "none" && "$CON_ID" != "0" ]]; then
        i3-msg "[con_id=${CON_ID}] mark spotify_scratch, floating enable, resize set ${WIN_W} ${WIN_H}, move position center, move scratchpad" >/dev/null
        if [[ "$BG_ONLY" == false ]]; then
            i3-msg "[con_id=${CON_ID}] scratchpad show, resize set ${WIN_W} ${WIN_H}, move position center, focus" >/dev/null
        fi
        exit 0
    fi
done
