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

    visible: Notifs.live.length > 0
    anchors { top: true; right: true }
    margins { top: Theme.barHeight + 8; right: 8 }
    implicitWidth: 350
    implicitHeight: Math.max(1, stack.height)
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: stack
        width: parent.width
        spacing: 7

        Repeater {
            model: Notifs.live

            Glass {
                id: card
                required property var modelData

                width: stack.width
                height: inner.height + 20
                rad: 16
                solid: true

                readonly property bool urgent: card.modelData.urgency === 2

                Rectangle {
                    visible: card.urgent
                    anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                    anchors.margins: 3
                    width: 3
                    radius: 2
                    color: "#e5534b"
                }

                Timer {
                    running: !card.urgent
                    interval: card.modelData.urgency === 0 ? 3500 : 6000
                    onTriggered: Notifs.expire(card.modelData.key)
                }

                Row {
                    id: inner
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 13
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    spacing: 11

                    Item {
                        width: 34
                        height: 34
                        anchors.verticalCenter: parent.verticalCenter
                        visible: card.modelData.image.length > 0
                              || card.modelData.icon.length > 0

                        Image {
                            anchors.fill: parent
                            visible: card.modelData.image.length > 0
                            source: card.modelData.image
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        IconImage {
                            anchors.fill: parent
                            visible: card.modelData.image.length === 0
                            source: Quickshell.iconPath(card.modelData.icon, true)
                            asynchronous: true
                        }
                    }

                    Column {
                        width: inner.width - 34 - inner.spacing - 34
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Row {
                            width: parent.width
                            spacing: 6
                            Text {
                                text: card.modelData.app
                                font.family: Theme.font
                                font.pixelSize: 9
                                color: Theme.dim2
                            }
                            Text {
                                text: card.modelData.time
                                font.family: Theme.mono
                                font.pixelSize: 9
                                color: Theme.dim2
                            }
                        }

                        Text {
                            width: parent.width
                            text: card.modelData.summary
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            wrapMode: Text.Wrap
                            font.family: Theme.font
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.txt
                        }

                        Text {
                            width: parent.width
                            visible: card.modelData.body.length > 0
                            text: card.modelData.body
                            textFormat: Text.StyledText
                            elide: Text.ElideRight
                            maximumLineCount: 3
                            wrapMode: Text.Wrap
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.dim
                        }

                        Row {
                            spacing: 5
                            topPadding: 4
                            visible: card.modelData.actions.length > 0

                            Repeater {
                                model: card.modelData.actions

                                Rectangle {
                                    id: act
                                    required property int index
                                    required property var modelData
                                    width: actTxt.width + 18
                                    height: 25
                                    radius: 9
                                    color: ama.containsMouse ? Qt.rgba(1, 1, 1, 0.22)
                                                             : Qt.rgba(1, 1, 1, 0.09)
                                    Behavior on color {
                                        ColorAnimation { duration: Theme.durFade }
                                    }

                                    Text {
                                        id: actTxt
                                        anchors.centerIn: parent
                                        text: act.modelData.text
                                        font.family: Theme.font
                                        font.pixelSize: 10
                                        color: Theme.txt
                                    }

                                    MouseArea {
                                        id: ama
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: Notifs.invoke(card.modelData.key,
                                                                 act.index)
                                    }
                                }
                            }
                        }
                    }

                    WinBtn {
                        anchors.verticalCenter: parent.verticalCenter
                        glyph: "×"
                        hot: "#e5534b"
                        onClicked: Notifs.dismiss(card.modelData.key)
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.MiddleButton
                    onClicked: Notifs.expire(card.modelData.key)
                    z: -1
                }
            }
        }
    }
}
