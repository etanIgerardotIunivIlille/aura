// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.overview
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.overview = false
    }

    Glass {
        id: card
        anchors.centerIn: parent
        width: Math.min(820, parent.width - 2 * Theme.margin)
        height: Math.min(480, parent.height - 130)
        rad: 24
        solid: true

        scale: Ui.overview ? 1 : 0.95
        opacity: Ui.overview ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Row {
                width: parent.width
                Text {
                    text: "Fenêtres ouvertes"
                    font.family: Theme.font
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: Math.max(0, parent.width - 230); height: 1 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Winman.windows.length + " au total"
                    font.family: Theme.font
                    font.pixelSize: 10
                    color: Theme.dim
                }
                Item { width: 12; height: 1 }
                WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.overview = false }
            }

            Flickable {
                id: ovFlick
                width: parent.width
                height: parent.height - 50
                contentHeight: ovGrid.height
                contentWidth: width
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Grid {
                    id: ovGrid
                    width: ovFlick.width
                    columns: 3
                    columnSpacing: 12
                    rowSpacing: 12

                    Repeater {
                        model: Winman.windows

                        Rectangle {
                            id: wcard
                            required property var modelData
                            width: (ovGrid.width - 24) / 3
                            height: 76
                            radius: 14
                            color: wcardMa.containsMouse ? Qt.rgba(1, 1, 1, 0.16)
                                                         : Qt.rgba(1, 1, 1, 0.07)
                            opacity: Winman.isHidden(wcard.modelData) ? 0.55 : 1
                            Behavior on color { ColorAnimation { duration: Theme.durFade } }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.margins: 6
                                width: 3
                                radius: 2
                                color: Theme.a1
                                visible: Winman.isActive(wcard.modelData)
                            }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 10
                                spacing: 10

                                IconImage {
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 30
                                    source: Winman.iconFor(wcard.modelData)
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 60
                                    spacing: 2

                                    Text {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        text: Winman.prettyName(wcard.modelData)
                                        font.family: Theme.font
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: Theme.txt
                                    }
                                    Text {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        text: Winman.isHidden(wcard.modelData)
                                            ? "Réduite"
                                            : "Bureau " + Winman.workspaceOf(wcard.modelData)
                                        font.family: Theme.font
                                        font.pixelSize: 9
                                        color: Theme.dim
                                    }
                                }
                            }

                            MouseArea {
                                id: wcardMa
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                                onClicked: mouse => {
                                    if (mouse.button === Qt.MiddleButton) {
                                        Winman.close(wcard.modelData)
                                        return
                                    }
                                    if (Winman.isHidden(wcard.modelData))
                                        Winman.restore(wcard.modelData)
                                    else
                                        Winman.focus(wcard.modelData)
                                    Ui.overview = false
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: Winman.windows.length === 0
                    text: "Aucune fenêtre ouverte"
                    font.family: Theme.font
                    font.pixelSize: 12
                    color: Theme.dim
                }
            }
        }
    }
}
