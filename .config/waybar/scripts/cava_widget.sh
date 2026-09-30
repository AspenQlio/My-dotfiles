#!/usr/bin/env bash
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
CONF="$HOME/.config/cava/cava_waybar.conf"

ICONS=(▁ ▁ ▂ ▂ ▃ ▃ ▄ ▄ ▅ ▅ ▆ ▆ ▇ ▇ █ █)
MAX=${#ICONS[@]}

exec cava -p "$CONF" | stdbuf -oL tr '\0' ' ' | while read -ra vals; do
    [ ${#vals[@]} -eq 0 ] && continue
    out=""
    for v in "${vals[@]}"; do
        idx=$(( ${v%.*} * MAX / 1001 ))
        [ "$idx" -ge "$MAX" ] && idx=$((MAX-1))
        [ "$idx" -lt 0 ] && idx=0
        out+="${ICONS[$idx]}"
    done
    jq -nc --arg t "$out" '{text:$t, tooltip:"Audio visualizer - cava", class:"cava"}'
done
