#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Etan Gerardot
# SPDX-License-Identifier: GPL-3.0-or-later

DIR="$HOME/.config/quickshell/aura-shell"

export XDG_DATA_DIRS="$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

if [ "$1" = "--restart" ]; then
    pkill -f 'quickshell .*aura-shell' 2>/dev/null
    sleep 0.3
elif pgrep -f 'quickshell .*aura-shell' >/dev/null 2>&1; then
    exit 0
fi

if command -v cliphist >/dev/null 2>&1; then
    pgrep -f "wl-paste --type text --watch cliphist" >/dev/null 2>&1 \
        || (wl-paste --type text --watch cliphist store >/dev/null 2>&1 &)
fi

pgrep -x hypridle >/dev/null 2>&1 || (command -v hypridle >/dev/null 2>&1 && hypridle &)

if command -v swww-daemon >/dev/null 2>&1; then
    pgrep -x swww-daemon >/dev/null 2>&1 || (swww-daemon >/dev/null 2>&1 &)
    sleep 0.2
    WALL=$(grep -oP '"wallpaper"\s*:\s*"\K[^"]+' \
           "$DIR/settings.json" 2>/dev/null | head -1)
    [ -n "$WALL" ] && [ -f "$WALL" ] && swww img "$WALL" >/dev/null 2>&1 &
fi

pkill -x mako 2>/dev/null
restore_mako() {
    command -v mako >/dev/null 2>&1 && ! pgrep -x mako >/dev/null 2>&1 \
        && (mako >/dev/null 2>&1 &)
}
trap restore_mako EXIT INT TERM

LOG="$HOME/.cache/aura-shell.log"
mkdir -p "$(dirname "$LOG")"
: > "$LOG"

quickshell -p "$DIR" >>"$LOG" 2>&1
