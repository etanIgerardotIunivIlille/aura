// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root
    property bool calendar: false
    property real calendarX: 0
    property bool about: false
    property bool shortcuts: false
    property bool overview: false
    property bool network: false
    property int  networkTab: 0
    property bool clipboard: false
    property bool clock24: true

    property bool power: false
    property bool notes: false
    property bool procs: false
    property bool emoji: false
    property bool weather: false
    property bool notifs: false
    property bool audio: false
    property bool welcome: false
    property bool settings: false

    property var  dockEntry: null
    property real dockX: 0
    readonly property bool dockMenu: dockEntry !== null

    function openDockMenu(entry, x) { dockEntry = entry; dockX = x }
    function closeDockMenu() { dockEntry = null }

    function closeAll() {
        calendar = false; about = false; shortcuts = false
        overview = false; network = false; clipboard = false
        power = false; notes = false; procs = false
        emoji = false; weather = false; notifs = false
        audio = false; welcome = false; settings = false
        dockEntry = null
    }

    function toggleClockFormat() {
        clock24 = !clock24
        Settings.set("clock24", clock24)
    }

    Connections {
        target: Settings
        function onApplied() { root.clock24 = Settings.get("clock24", true) }
    }
}
