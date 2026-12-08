// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "."

Singleton {
    id: root

    property color a1: "#5e9eff"
    property color a2: "#a78bfa"

    readonly property var accents: [
        { name: "Bleu",     a: "#5e9eff", b: "#a78bfa" },
        { name: "Émeraude", a: "#34d399", b: "#22d3ee" },
        { name: "Ambre",    a: "#fbbf24", b: "#fb7185" },
        { name: "Rose",     a: "#f472b6", b: "#a78bfa" },
        { name: "Ardoise",  a: "#94a3b8", b: "#cbd5e1" }
    ]
    property int accentIndex: 0

    function setAccent(i) {
        if (i < 0 || i >= accents.length) return
        accentIndex = i
        a1 = accents[i].a
        a2 = accents[i].b
    }

    function applyAccent(i) {
        setAccent(i)
        Settings.set("accent", i)
    }

    Connections {
        target: Settings
        function onApplied() {
            root.setAccent(Settings.get("accent", 0))
            root.dockScale = Settings.get("dockScale", 1)
            root.light = Settings.get("light", false)
        }
    }

    readonly property bool flat: GameMode.active

    property int cores: 0
    readonly property bool weak: Theme.cores > 0 && Theme.cores <= 4
    property string litePref: Settings.get("lite", "auto")
    readonly property bool lite: Theme.litePref === "on" ? true
                               : Theme.litePref === "off" ? false
                               : Theme.weak

    function setLite(mode) { Settings.set("lite", mode); Theme.litePref = mode }

    Process {
        id: coreProc
        running: true
        command: ["sh", "-c", "nproc 2>/dev/null || echo 4"]
        stdout: StdioCollector {
            id: coreOut
            onStreamFinished: {
                const v = parseInt(coreOut.text.trim())
                Theme.cores = isNaN(v) ? 4 : v
            }
        }
    }

    readonly property bool wantSpecular: !Theme.flat && !Theme.lite

    readonly property bool effects: !Theme.flat && !Theme.lite

    property real  glassOpacity: flat ? 0.92 : 0.13
    property color glass:  Qt.rgba(1, 1, 1, glassOpacity)
    property color border: Qt.rgba(1, 1, 1, flat ? 0.10 : 0.20)

    property real  rimTop:    flat ? 0.00 : 0.55
    property real  rimBottom: flat ? 0.00 : 0.10

    property real  specular:  flat ? 0.00 : 0.16

    property real  grain:     (flat || lite) ? 0.00 : 0.035

    property real  shade:     flat ? 0.20 : 0.42

    property color winBg: Qt.rgba(0.102, 0.114, 0.149, flat ? 0.96 : 0.58)

    readonly property color txt:  light ? Qt.rgba(0, 0, 0, 0.90) : Qt.rgba(1, 1, 1, 0.95)
    readonly property color dim:  light ? Qt.rgba(0, 0, 0, 0.55) : Qt.rgba(1, 1, 1, 0.56)
    readonly property color dim2: light ? Qt.rgba(0, 0, 0, 0.30) : Qt.rgba(1, 1, 1, 0.32)

    property int radius:    20
    property int radiusSm:  13
    property int barHeight: 38

    readonly property var dockSizes: [
        { cell: 28, icon: 21, h: 40 },
        { cell: 32, icon: 25, h: 46 },
        { cell: 40, icon: 32, h: 56 }
    ]
    property int dockScale: 1

    readonly property int dockCell:   dockSizes[dockScale].cell
    readonly property int dockIcon:   dockSizes[dockScale].icon
    readonly property int dockHeight: dockSizes[dockScale].h

    property bool light: false

    readonly property color bgDark:  "#0b0e14"
    readonly property color bgLight: "#f3f5f9"

    function setLight(on) {
        light = on
        Settings.set("light", on)
    }

    function setDockScale(i) {
        if (i < 0 || i >= dockSizes.length) return
        dockScale = i
        Settings.set("dockScale", i)
    }
    property int margin:    9

    property real springPop:   3.4
    property real dampPop:     0.26

    property real springGlide: 4.2
    property real dampPop2:    0.42
    property real dampGlide:   0.42

    property int  durFade: flat ? 0 : (lite ? 110 : 170)
    property int  durMove: flat ? 0 : (lite ? 190 : 320)

    property int  stagger: flat ? 0 : (lite ? 0 : 26)

    property string font: "Inter"
    property string mono: "JetBrainsMono Nerd Font"
}
