// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.audio
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:audio"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    onVisibleChanged: if (visible) Sys.loadAudio()

    readonly property var player: {
        const list = Mpris.players ? Mpris.players.values : []
        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i]
        return list.length ? list[0] : null
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.audio = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(420, parent.width - 2 * Theme.margin)
        height: Math.min(acol.height + 30, parent.height - 110)
        rad: 22
        solid: true
        scale: Ui.audio ? 1 : 0.95
        opacity: Ui.audio ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Flickable {
            anchors.fill: parent
            anchors.margins: 15
            contentHeight: acol.height
            contentWidth: width
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: acol
                width: parent.width
                spacing: 10

                Row {
                    width: parent.width
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Son"
                        font.family: Theme.font
                        font.pixelSize: 15
                        font.bold: true
                        color: Theme.txt
                    }
                    Item { width: Math.max(0, parent.width - 120); height: 1 }
                    WinBtn { glyph: ""; onClicked: Sys.loadAudio() }
                    Item { width: 5; height: 1 }
                    WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.audio = false }
                }

                Rectangle {
                    width: parent.width
                    height: 74
                    radius: 15
                    visible: root.player !== null
                    color: Qt.rgba(1, 1, 1, 0.06)

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 13
                        anchors.rightMargin: 13
                        spacing: 12

                        Image {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 48
                            height: 48
                            visible: source != ""
                            source: root.player && root.player.trackArtUrl
                                  ? root.player.trackArtUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 160
                            spacing: 2

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: root.player ? String(root.player.trackTitle || "")
                                                  : ""
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.txt
                            }
                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: root.player ? String(root.player.trackArtist || "")
                                                  : ""
                                font.family: Theme.font
                                font.pixelSize: 10
                                color: Theme.dim
                            }
                        }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            WinBtn {
                                glyph: ""
                                onClicked: Sys.exec("playerctl previous")
                            }
                            WinBtn {
                                glyph: root.player && root.player.isPlaying
                                     ? "" : ""
                                onClicked: Sys.exec("playerctl play-pause")
                            }
                            WinBtn {
                                glyph: ""
                                onClicked: Sys.exec("playerctl next")
                            }
                        }
                    }
                }

                Text {
                    text: "Sortie"
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim
                    topPadding: 2
                }

                Repeater {
                    model: Sys.sinks

                    Rectangle {
                        id: srow
                        required property var modelData
                        readonly property bool on: srow.modelData.id === Sys.defaultSink
                        width: acol.width
                        height: 40
                        radius: 12
                        color: srow.on ? Qt.rgba(Theme.a1.r, Theme.a1.g, Theme.a1.b, 0.30)
                             : sma.containsMouse ? Qt.rgba(1, 1, 1, 0.13)
                             : Qt.rgba(1, 1, 1, 0.05)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            anchors.right: parent.right
                            anchors.rightMargin: 13
                            spacing: 11

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: srow.modelData.id.indexOf("bluez") === 0
                                    ? "" : ""
                                font.family: Theme.mono
                                font.pixelSize: 13
                                color: Theme.txt
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 60
                                elide: Text.ElideRight
                                text: srow.modelData.label
                                font.family: Theme.font
                                font.pixelSize: 11
                                color: Theme.txt
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: srow.on
                                text: ""
                                font.family: Theme.mono
                                font.pixelSize: 12
                                color: Theme.txt
                            }
                        }

                        MouseArea {
                            id: sma
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Sys.setSink(srow.modelData.id)
                        }
                    }
                }

                Text {
                    text: "Microphone"
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim
                    topPadding: 4
                }

                Repeater {
                    model: Sys.sources

                    Rectangle {
                        id: mrow
                        required property var modelData
                        readonly property bool on: mrow.modelData.id === Sys.defaultSource
                        width: acol.width
                        height: 40
                        radius: 12
                        color: mrow.on ? Qt.rgba(Theme.a1.r, Theme.a1.g, Theme.a1.b, 0.30)
                             : mma.containsMouse ? Qt.rgba(1, 1, 1, 0.13)
                             : Qt.rgba(1, 1, 1, 0.05)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            anchors.right: parent.right
                            anchors.rightMargin: 13
                            spacing: 11

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: ""
                                font.family: Theme.mono
                                font.pixelSize: 13
                                color: Theme.txt
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 60
                                elide: Text.ElideRight
                                text: mrow.modelData.label
                                font.family: Theme.font
                                font.pixelSize: 11
                                color: Theme.txt
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: mrow.on
                                text: ""
                                font.family: Theme.mono
                                font.pixelSize: 12
                                color: Theme.txt
                            }
                        }

                        MouseArea {
                            id: mma
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Sys.setSource(mrow.modelData.id)
                        }
                    }
                }

                Text {
                    width: acol.width
                    visible: Sys.sinks.length === 0
                    wrapMode: Text.Wrap
                    text: "Aucun appareil détecté. Vérifie que PipeWire tourne."
                    font.family: Theme.font
                    font.pixelSize: 10
                    color: Theme.dim2
                }
            }
        }
    }

    Item {
        focus: Ui.audio
        Keys.onEscapePressed: Ui.audio = false
    }
}
