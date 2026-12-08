// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.weather
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:weather"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    onVisibleChanged: if (visible) Sys.loadForecast()

    MouseArea { anchors.fill: parent; onClicked: Ui.weather = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(430, parent.width - 2 * Theme.margin)
        height: wcol.height + 32
        rad: 22
        solid: true
        scale: Ui.weather ? 1 : 0.95
        opacity: Ui.weather ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: wcol
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 8

            Row {
                width: parent.width
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Météo"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: 10; height: 1 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Sys.weather
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim
                }
                Item { width: Math.max(0, parent.width - 240); height: 1 }
                WinBtn { glyph: ""; onClicked: Sys.loadForecast() }
                Item { width: 5; height: 1 }
                WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.weather = false }
            }

            Item { width: 1; height: 2 }

            Repeater {
                model: Sys.forecast

                Rectangle {
                    id: drow
                    required property var modelData
                    width: wcol.width
                    height: 58
                    radius: 14
                    color: Qt.rgba(1, 1, 1, 0.06)

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        spacing: 2

                        Text {
                            text: Sys.dayName(drow.modelData.date)
                            font.family: Theme.font
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.txt
                        }
                        Text {
                            text: drow.modelData.desc
                            font.family: Theme.font
                            font.pixelSize: 10
                            color: Theme.dim
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        spacing: 2

                        Text {
                            anchors.right: parent.right
                            text: drow.modelData.max + "  /  " + drow.modelData.min
                            font.family: Theme.mono
                            font.pixelSize: 12
                            color: Theme.txt
                        }
                        Text {
                            anchors.right: parent.right
                            text: "☀ " + drow.modelData.sun
                                  + "   ☽ " + drow.modelData.set
                            font.family: Theme.mono
                            font.pixelSize: 9
                            color: Theme.dim2
                        }
                    }
                }
            }

            Text {
                width: wcol.width
                horizontalAlignment: Text.AlignHCenter
                visible: Sys.forecast.length === 0
                text: "Prévision en cours de chargement…"
                font.family: Theme.font
                font.pixelSize: 11
                color: Theme.dim
                topPadding: 14
                bottomPadding: 14
            }

            Text {
                width: wcol.width
                horizontalAlignment: Text.AlignHCenter
                text: "Données wttr.in"
                font.family: Theme.font
                font.pixelSize: 9
                color: Theme.dim2
                topPadding: 4
            }
        }
    }
}
