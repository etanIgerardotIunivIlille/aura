// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool active: false

    function toggle() { root.setActive(!root.active) }

    function setActive(on) {
        root.active = on
        Sys.exec("notify-send -t 2000 'Mode Jeu' "
                 + (on ? "'Flou et animations coupés'" : "'Effets rétablis'"))
        apply.command = ["sh", "-c", on ? root.cmdOn : root.cmdOff]
        apply.running = true
    }

    readonly property string cmdOn: [
        "hyprctl eval '" + root.luaOn + "' 2>/dev/null"
          + " || hyprctl --batch 'keyword decoration:blur:enabled false ;"
          + " keyword animations:enabled false ; keyword general:gaps_in 2'",
        "command -v gamemoded >/dev/null && (pgrep -x gamemoded >/dev/null || gamemoded -d) || true",
        "makoctl mode -s do-not-disturb 2>/dev/null || true"
    ].join(" ; ")

    readonly property string luaOn: "hl.config({"
        + " decoration = { rounding = 4, blur = { enabled = false }, shadow = { enabled = false } },"
        + " animations = { enabled = false },"
        + " general = { gaps_in = 2, gaps_out = 4 } })"

    readonly property string cmdOff: [
        "hyprctl reload 2>/dev/null || true",
        "makoctl mode -s default 2>/dev/null || true"
    ].join(" ; ")

    Process { id: apply }

    function ecoMode(on) {
        const lua = on
            ? "hl.config({ decoration = { blur = { size = 2, passes = 1 } } })"
            : "hl.config({ decoration = { blur = { size = 6, passes = 2 } } })"
        eco.command = ["sh", "-c", "hyprctl eval '" + lua + "' 2>/dev/null || true"]
        eco.running = true
    }
    Process { id: eco }

    property real fps: 0
    property real _last: 0
    property int  _frames: 0

    FrameAnimation {
        running: root.active
        onTriggered: {
            root._frames++
            const now = Date.now()
            if (root._last === 0) root._last = now
            if (now - root._last >= 500) {
                root.fps = Math.round(root._frames * 1000 / (now - root._last))
                root._frames = 0
                root._last = now
            }
        }
    }
}
