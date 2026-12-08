// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.notifs
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:notifcenter"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea { anchors.fill: parent; onClicked: Ui.notifs = false }

    Glass {
        anchors.top: parent.top
        anchors.topMargin: Theme.barHeight + 8
        anchors.right: parent.right
        anchors.rightMargin: 8
        width: Math.min(380, parent.width - 16)
        height: Math.min(520, parent.height - Theme.barHeight - 80)
        rad: 20
        solid: true
        scale: Ui.notifs ? 1 : 0.95
        opacity: Ui.notifs ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Row {
                width: parent.width

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notifications"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: 8; height: 1 }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Notifs.count > 0
                    width: cnt.width + 13
                    height: 19
                    radius: 10
                    color: Theme.a1
                    Text {
                        id: cnt
                        anchors.centerIn: parent
                        text: Notifs.count
                        font.family: Theme.font
                        font.pixelSize: 10
                        font.bold: true
                        color: "#ffffff"
                    }
                }
                Item { width: Math.max(0, parent.width - 230); height: 1 }
                WinBtn {
                    glyph: Notifs.dnd ? "" : ""
                    onClicked: Notifs.toggleDnd()
                }
                Item { width: 5; height: 1 }
                WinBtn { glyph: ""; onClicked: Notifs.clearAll() }
                Item { width: 5; height: 1 }
                WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.notifs = false }
            }

            Text {
                width: parent.width
                visible: !Notifs.serverUp
                text: "Le service de notifications n'a pas démarré. "
                    + "mako prend le relais : les messages s'affichent, "
                    + "mais ne sont pas gardés ici."
                wrapMode: Text.Wrap
                font.family: Theme.font
                font.pixelSize: 10
                color: "#ffb3ad"
            }

            Text {
                width: parent.width
                visible: Notifs.dnd
                text: "Ne pas déranger est actif. Les messages arrivent ici "
                    + "sans s'afficher à l'écran."
                wrapMode: Text.Wrap
                font.family: Theme.font
                font.pixelSize: 10
                color: Theme.dim2
            }

            Flickable {
                id: nf
                width: parent.width
                height: parent.height - 50 - (Notifs.dnd ? 30 : 0)
                        - (Notifs.serverUp ? 0 : 44)
                contentHeight: list.height
                contentWidth: width
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: list
                    width: nf.width
                    spacing: 6

                    Repeater {
                        model: Notifs.items

                        Rectangle {
                            id: nrow
                            required property var modelData
                            width: list.width
                            height: nbody.height + 18
                            radius: 13
                            color: nma.containsMouse ? Qt.rgba(1, 1, 1, 0.11)
                                                     : Qt.rgba(1, 1, 1, 0.05)
                            Behavior on color { ColorAnimation { duration: Theme.durFade } }

                            Rectangle {
                                visible: nrow.modelData.urgency === 2
                                anchors { left: parent.left; top: parent.top
                                          bottom: parent.bottom }
                                anchors.margins: 3
                                width: 3
                                radius: 2
                                color: "#e5534b"
                            }

                            Row {
                                id: nbody
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.right: parent.right
                                anchors.rightMargin: 9
                                spacing: 10

                                Item {
                                    width: 26
                                    height: 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: nrow.modelData.icon.length > 0
                                          || nrow.modelData.image.length > 0

                                    Image {
                                        anchors.fill: parent
                                        visible: nrow.modelData.image.length > 0
                                        source: nrow.modelData.image
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                    IconImage {
                                        anchors.fill: parent
                                        visible: nrow.modelData.image.length === 0
                                        source: Quickshell.iconPath(nrow.modelData.icon,
                                                                    true)
                                        asynchronous: true
                                    }
                                }

                                Column {
                                    width: nbody.width - 26 - nbody.spacing - 32
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 2

                                    Row {
                                        spacing: 6
                                        Text {
                                            text: nrow.modelData.app
                                            font.family: Theme.font
                                            font.pixelSize: 9
                                            color: Theme.dim2
                                        }
                                        Text {
                                            text: nrow.modelData.time
                                            font.family: Theme.mono
                                            font.pixelSize: 9
                                            color: Theme.dim2
                                        }
                                    }
                                    Text {
                                        width: parent.width
                                        text: nrow.modelData.summary
                                        elide: Text.ElideRight
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        font.family: Theme.font
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: Theme.txt
                                    }
                                    Text {
                                        width: parent.width
                                        visible: nrow.modelData.body.length > 0
                                        text: nrow.modelData.body
                                        textFormat: Text.StyledText
                                        elide: Text.ElideRight
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 4
                                        font.family: Theme.font
                                        font.pixelSize: 10
                                        color: Theme.dim
                                    }
                                }

                                WinBtn {
                                    anchors.verticalCenter: parent.verticalCenter
                                    glyph: "×"
                                    hot: "#e5534b"
                                    onClicked: Notifs.dismiss(nrow.modelData.key)
                                }
                            }

                            MouseArea {
                                id: nma
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.NoButton
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: Notifs.items.length === 0
                    text: "Rien pour le moment"
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim2
                }
            }
        }
    }

    Item {
        focus: Ui.notifs
        Keys.onEscapePressed: Ui.notifs = false
    }
}
