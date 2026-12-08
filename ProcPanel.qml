// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.procs
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:procs"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    onVisibleChanged: if (visible) Sys.loadProcs()

    Timer {
        running: Ui.procs
        interval: 2500
        repeat: true
        onTriggered: Sys.loadProcs()
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.procs = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(520, parent.width - 2 * Theme.margin)
        height: Math.min(430, parent.height - 130)
        rad: 22
        solid: true
        scale: Ui.procs ? 1 : 0.95
        opacity: Ui.procs ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            Row {
                width: parent.width
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Processus"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: 10; height: 1 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Processeur " + Sys.cpu + " %  ·  Mémoire " + Sys.ramText
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Theme.dim2
                }
                Item { width: Math.max(0, parent.width - 330); height: 1 }
                WinBtn { glyph: ""; onClicked: Sys.loadProcs() }
                Item { width: 5; height: 1 }
                WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.procs = false }
            }

            Row {
                width: parent.width
                spacing: 0
                Text {
                    width: parent.width - 170
                    text: "Programme"
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Theme.dim2
                }
                Text {
                    width: 60
                    horizontalAlignment: Text.AlignRight
                    text: "UC"
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Theme.dim2
                }
                Text {
                    width: 60
                    horizontalAlignment: Text.AlignRight
                    text: "RAM"
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Theme.dim2
                }
                Item { width: 50; height: 1 }
            }

            Column {
                width: parent.width
                spacing: 3

                Repeater {
                    model: Sys.procs

                    Rectangle {
                        id: prow
                        required property var modelData
                        width: parent.width
                        height: 34
                        radius: 10
                        color: pma.containsMouse ? Qt.rgba(1, 1, 1, 0.12)
                                                 : Qt.rgba(1, 1, 1, 0.05)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: parent.width * Math.min(1, prow.modelData.cpu / 100)
                            radius: 10
                            color: Qt.rgba(0.36, 0.64, 1, 0.22)
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 10
                            spacing: 0

                            Text {
                                width: parent.width - 170
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: prow.modelData.name
                                font.family: Theme.font
                                font.pixelSize: 11
                                color: Theme.txt
                            }
                            Text {
                                width: 60
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignRight
                                text: prow.modelData.cpu.toFixed(1) + " %"
                                font.family: Theme.mono
                                font.pixelSize: 10
                                color: prow.modelData.cpu >= 50 ? "#ff9a92" : Theme.dim
                            }
                            Text {
                                width: 60
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignRight
                                text: prow.modelData.mem.toFixed(1) + " %"
                                font.family: Theme.mono
                                font.pixelSize: 10
                                color: Theme.dim
                            }
                            Item { width: 8; height: 1 }
                            WinBtn {
                                anchors.verticalCenter: parent.verticalCenter
                                glyph: "×"
                                hot: "#e5534b"
                                onClicked: Sys.kill(prow.modelData.pid)
                            }
                        }

                        MouseArea {
                            id: pma
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.NoButton
                        }
                    }
                }
            }
        }
    }
}
