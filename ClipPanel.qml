// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.clipboard
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:clipboard"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    onVisibleChanged: if (visible) Sys.loadClips()

    MouseArea { anchors.fill: parent; onClicked: Ui.clipboard = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(560, parent.width - 2 * Theme.margin)
        height: Math.min(460, parent.height - 130)
        rad: 22
        solid: true
        scale: Ui.clipboard ? 1 : 0.95
        opacity: Ui.clipboard ? 1 : 0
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
                    text: "Presse-papier"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: Math.max(0, parent.width - 190); height: 1 }
                WinBtn { glyph: "⌫"; onClicked: Sys.clearClips() }
                Item { width: 5; height: 1 }
                WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.clipboard = false }
            }

            Flickable {
                id: cf
                width: parent.width
                height: parent.height - 46
                contentHeight: ccol.height
                contentWidth: width
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: ccol
                    width: cf.width
                    spacing: 3

                    Repeater {
                        model: Sys.clips

                        Rectangle {
                            id: crow
                            required property var modelData
                            width: ccol.width
                            height: 38
                            radius: 10
                            color: cma.containsMouse ? Qt.rgba(1, 1, 1, 0.13)
                                                     : Qt.rgba(1, 1, 1, 0.05)
                            Behavior on color { ColorAnimation { duration: Theme.durFade } }

                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                text: crow.modelData.text
                                font.family: Theme.font
                                font.pixelSize: 10
                                color: Theme.txt
                            }

                            MouseArea {
                                id: cma
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    Sys.pasteClip(crow.modelData.id)
                                    Ui.clipboard = false
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: Sys.clips.length === 0
                    text: "Historique vide"
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim
                }
            }
        }
    }
}
