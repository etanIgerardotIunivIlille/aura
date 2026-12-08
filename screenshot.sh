#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Etan Gerardot
# SPDX-License-Identifier: GPL-3.0-or-later

DIR="$HOME/Images/Captures"
mkdir -p "$DIR"
FILE="$DIR/capture-$(date +%Y-%m-%d_%H-%M-%S).png"

note() {
    command -v notify-send >/dev/null 2>&1 && notify-send -t 2500 "$1" "$2"
}

case "$1" in
    --full)
        grim "$FILE" || exit 1
        ;;
    --window)
        GEO=$(hyprctl -j activewindow 2>/dev/null | python3 -c '
import json, sys
try:
    w = json.load(sys.stdin)
    x, y = w["at"]; cx, cy = w["size"]
    print(f"{x},{y} {cx}x{cy}")
except Exception:
    pass' 2>/dev/null)
        if [ -n "$GEO" ]; then
            grim -g "$GEO" "$FILE" || exit 1
        else
            grim "$FILE" || exit 1
        fi
        ;;
    *)
        GEO=$(slurp) || exit 0
        grim -g "$GEO" "$FILE" || exit 1
        ;;
esac

wl-copy < "$FILE" 2>/dev/null
note "Capture enregistrée" "${FILE/#$HOME/~}"
