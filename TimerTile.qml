// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Glass {
    id: tim

    property int remaining: 0
    property bool running: false
    readonly property var presets: [5, 10, 25]

    height: 46
    rad: 14
    tint: 0.07
    shadow: false

    function start(minutes) {
        tim.remaining = minutes * 60
        tim.running = true
    }

    function stop() {
        tim.running = false
        tim.remaining = 0
    }

    Timer {
        interval: 1000
        running: tim.running
        repeat: true
        onTriggered: {
            if (tim.remaining <= 1) {
                tim.running = false
                tim.remaining = 0
                Sys.exec("notify-send -u critical 'Minuteur' 'Temps écoulé'")
            } else {
                tim.remaining--
            }
        }
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 9

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            font.family: Theme.mono
            font.pixelSize: 13
            color: tim.running ? Theme.a1 : Theme.dim
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: tim.running
                ? Math.floor(tim.remaining / 60) + ":"
                  + ("0" + (tim.remaining % 60)).slice(-2)
                : "Minuteur"
            font.family: tim.running ? Theme.mono : Theme.font
            font.pixelSize: 11
            font.bold: tim.running
            color: Theme.txt
        }

        Item { width: Math.max(0, parent.width - 230); height: 1 }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Repeater {
                model: tim.presets

                Rectangle {
                    id: pb
                    required property int modelData
                    width: 34; height: 24; radius: 12
                    color: pbMa.containsMouse ? Qt.rgba(1, 1, 1, 0.18)
                                              : Qt.rgba(1, 1, 1, 0.07)
                    Behavior on color { ColorAnimation { duration: Theme.durFade } }
                    Text {
                        anchors.centerIn: parent
                        text: pb.modelData + "′"
                        font.family: Theme.font
                        font.pixelSize: 9
                        color: Theme.txt
                    }
                    MouseArea {
                        id: pbMa
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) tim.stop()
                            else tim.start(pb.modelData)
                        }
                    }
                }
            }
        }
    }
}
