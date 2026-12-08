// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    readonly property var entry: Ui.dockEntry
    readonly property real px: Ui.dockX
    readonly property bool open: Ui.dockMenu

    visible: root.open
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:dockmenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    function close() { Ui.closeDockMenu() }

    readonly property string appId:
        root.entry ? String(root.entry.id || root.entry.name || "") : ""

    readonly property var pins: Settings.get("pins", [])
    readonly property bool pinned: root.pins.indexOf(root.appId) !== -1

    function pin() {
        const l = root.pins.slice()
        if (l.indexOf(root.appId) === -1) l.push(root.appId)
        Settings.set("pins", l)
        root.close()
    }
    function unpin() {
        Settings.set("pins", root.pins.filter(x => x !== root.appId))
        root.close()
    }

    function launch() {
        if (root.entry) { try { root.entry.execute(); root.close(); return } catch (e) {} }
        if (root.appId.length) Sys.exec(root.appId.toLowerCase())
        root.close()
    }

    readonly property var extras: {
        const out = []
        const e = root.entry
        if (!e) return out
        try {
            const a = e.actions || []
            for (let i = 0; i < a.length; i++)
                out.push({ name: String(a[i].name || ""), ref: a[i] })
        } catch (err) {}
        return out
    }

    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Glass {
        id: card
        width: 232
        height: col.height + 16
        rad: 15
        solid: true

        x: Math.max(8, Math.min(root.width - card.width - 8,
                                root.px - card.width / 2))
        y: root.height - Theme.dockHeight - card.height - 16

        scale: root.open ? 1 : 0.92
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: col
            anchors.centerIn: parent
            width: parent.width - 14
            spacing: 1

            Text {
                width: col.width
                elide: Text.ElideRight
                leftPadding: 8
                bottomPadding: 4
                text: root.entry ? String(root.entry.name || "") : ""
                font.family: Theme.font
                font.pixelSize: 11
                font.bold: true
                color: Theme.txt
            }

            MenuRow {
                glyph: "▶"; label: "Ouvrir"
                onPicked: root.launch()
            }

            Repeater {
                model: root.extras

                MenuRow {
                    id: ex
                    required property var modelData
                        glyph: "›"
                    label: ex.modelData.name
                    onPicked: {
                        try { ex.modelData.ref.execute() } catch (e) {}
                        root.close()
                    }
                }
            }

            Rectangle {
                width: col.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            MenuRow {
                glyph: root.pinned ? "✕" : "⚲"
                label: root.pinned ? "Retirer du dock" : "Épingler au dock"
                onPicked: root.pinned ? root.unpin() : root.pin()
            }
        }
    }

    Item {
        focus: root.open
        Keys.onEscapePressed: root.close()
    }
}
