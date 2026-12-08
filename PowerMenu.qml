// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.power
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    property int confirmIndex: -1
    onVisibleChanged: if (!visible) root.confirmIndex = -1

    readonly property var items: [
        { glyph: "", label: "Verrouiller", hint: "Super + L",  danger: false },
        { glyph: "", label: "Mise en veille", hint: "",        danger: false },
        { glyph: "", label: "Redémarrer", hint: "",            danger: true  },
        { glyph: "", label: "Éteindre", hint: "",              danger: true  },
        { glyph: "", label: "Fermer la session", hint: "",     danger: true  }
    ]

    function run(i) {
        if (i === 0) Sys.lockSession()
        else if (i === 1) Sys.suspend()
        else if (i === 2) Sys.reboot()
        else if (i === 3) Sys.shutdown()
        else if (i === 4) Sys.logout()
        Ui.power = false
    }

    function activate(i) {
        if (!root.items[i].danger) { root.run(i); return }
        if (root.confirmIndex === i) { root.run(i); return }
        root.confirmIndex = i
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.45)
        opacity: Ui.power ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        MouseArea { anchors.fill: parent; onClicked: Ui.power = false }
    }

    Glass {
        anchors.centerIn: parent
        width: Math.min(360, parent.width - 2 * Theme.margin)
        height: col.height + 32
        rad: 22
        solid: true
        scale: Ui.power ? 1 : 0.93
        opacity: Ui.power ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: col
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 5

            Text {
                text: "Alimentation"
                font.family: Theme.font
                font.pixelSize: 15
                font.bold: true
                color: Theme.txt
                bottomPadding: 6
            }

            Repeater {
                model: root.items

                Rectangle {
                    id: prow
                    required property int index
                    required property var modelData
                    readonly property bool arm: root.confirmIndex === prow.index

                    width: col.width
                    height: 42
                    radius: 12
                    color: prow.arm ? Qt.rgba(0.90, 0.33, 0.29, 0.35)
                         : pma.containsMouse ? Qt.rgba(1, 1, 1, 0.15)
                         : Qt.rgba(1, 1, 1, 0.05)
                    Behavior on color { ColorAnimation { duration: Theme.durFade } }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        spacing: 13

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: prow.modelData.glyph
                            font.family: Theme.mono
                            font.pixelSize: 15
                            color: prow.modelData.danger ? "#ff9a92" : Theme.txt
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: prow.arm ? "Confirmer ?" : prow.modelData.label
                            font.family: Theme.font
                            font.pixelSize: 12
                            color: Theme.txt
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        text: prow.modelData.hint
                        font.family: Theme.mono
                        font.pixelSize: 9
                        color: Theme.dim2
                    }

                    MouseArea {
                        id: pma
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.activate(prow.index)
                    }
                }
            }

            Item { width: 1; height: 4 }

            Text {
                width: col.width
                horizontalAlignment: Text.AlignHCenter
                text: "Échap pour annuler"
                font.family: Theme.font
                font.pixelSize: 9
                color: Theme.dim2
            }
        }
    }

    Item {
        focus: Ui.power
        Keys.onEscapePressed: Ui.power = false
    }
}
