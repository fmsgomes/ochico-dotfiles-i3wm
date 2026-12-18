#!/usr/bin/env bash
# Exibe o bloco atual + timer regressivo (ou próximo bloco) na Polybar.
# Lê o estado pré-calculado pelo focus_daemon.py sem overhead.

set -u

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/cronograma-ferias/state.json"

if [[ -r "$STATE_FILE" ]]; then
    python3 -c '
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        d = json.load(f)
    print(d.get("polybar_text", " Férias 2027"))
except Exception:
    print(" Férias 2027")
' "$STATE_FILE"
else
    echo " Férias 2027"
fi
