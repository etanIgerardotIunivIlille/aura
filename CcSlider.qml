// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Glass {
    id: sld

    property string label: ""
    property string glyph: ""
    property int value: 0
    signal moved(int v)

    height: 56
    rad: 16
    tint: 0.07
    shadow: false

    function setFromX(x) {
        const w = Math.max(1, track.width)
        sld.moved(Math.round(Math.max(0, Math.min(1, x / w)) * 100))
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 9

        Row {
            width: parent.width
            spacing: 8
            Text {
                text: sld.glyph
                font.family: Theme.mono; font.pixelSize: 12; color: Theme.dim
            }
            Text {
                text: sld.label
                font.family: Theme.font; font.pixelSize: 11; color: Theme.dim
            }
            Item { width: Math.max(0, parent.width - 120); height: 1 }
            Text {
                text: sld.value + " %"
                font.family: Theme.font; font.pixelSize: 11; color: Theme.txt
            }
        }

        Rectangle {
            id: track
            width: parent.width
            height: 7
            radius: 4
            color: Qt.rgba(1, 1, 1, 0.18)

            Rectangle {
                id: fill
                width: track.width * Math.max(0, Math.min(100, sld.value)) / 100
                height: parent.height
                radius: 4
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.a1 }
                    GradientStop { position: 1; color: Theme.a2 }
                }
                Behavior on width { NumberAnimation { duration: 90 } }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: -7
                    width: 15; height: 15; radius: 8
                    color: "white"
                }
            }

            MouseArea {
                id: grab
                anchors.fill: parent
                anchors.margins: -8
                onPressed: mouse => sld.setFromX(mouse.x)
                onPositionChanged: mouse => { if (grab.pressed) sld.setFromX(mouse.x) }
            }
        }
    }
}
