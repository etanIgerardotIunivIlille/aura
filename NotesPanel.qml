// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import "."

PanelWindow {
    id: root

    visible: Ui.notes
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:notes"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    onVisibleChanged: {
        if (visible) {
            area.text = Settings.get("notes", "")
            area.forceActiveFocus()
        } else {
            Settings.set("notes", area.text)
        }
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.notes = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(620, parent.width - 2 * Theme.margin)
        height: Math.min(440, parent.height - 130)
        rad: 22
        solid: true
        scale: Ui.notes ? 1 : 0.95
        opacity: Ui.notes ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 11

            Row {
                width: parent.width
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notes"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: 10; height: 1 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: area.text.length + " caractères"
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Theme.dim2
                }
                Item { width: Math.max(0, parent.width - 260); height: 1 }
                WinBtn {
                    glyph: ""
                    onClicked: Sys.exec("printf '%s' "
                        + JSON.stringify(area.text) + " | wl-copy")
                }
                Item { width: 5; height: 1 }
                WinBtn {
                    glyph: "×"
                    hot: "#e5534b"
                    onClicked: { Settings.set("notes", area.text); Ui.notes = false }
                }
            }

            Rectangle {
                width: parent.width
                height: parent.height - 46
                radius: 14
                color: Qt.rgba(1, 1, 1, 0.05)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.09)

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 10
                    clip: true

                    TextArea {
                        id: area
                        wrapMode: TextArea.Wrap
                        selectByMouse: true
                        placeholderText: "Écris ici. Tout se garde automatiquement."
                        font.family: Theme.font
                        font.pixelSize: 12
                        color: Theme.txt
                        placeholderTextColor: Theme.dim2
                        background: null
                        onTextChanged: saveTick.restart()
                    }
                }
            }
        }
    }

    Timer {
        id: saveTick
        interval: 900
        onTriggered: Settings.set("notes", area.text)
    }

    Item {
        focus: Ui.notes
        Keys.onEscapePressed: { Settings.set("notes", area.text); Ui.notes = false }
    }
}
