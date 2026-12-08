// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Glass {
    id: tile

    property string title: ""
    property string sub: ""
    property string glyph: ""
    property bool active: false
    signal clicked()

    height: 58
    rad: 16
    tint: tile.active ? 0.02 : 0.07
    shadow: false
    scale: tileTap.pressed ? 0.95 : 1
    Behavior on scale {
        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        opacity: tile.active ? 1 : 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.a1 }
            GradientStop { position: 1; color: Theme.a2 }
        }
        Behavior on opacity { NumberAnimation { duration: 220 } }
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 12
        spacing: 9

        Text {
            text: tile.glyph
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.mono
            font.pixelSize: 15
            color: tile.active ? "white" : Theme.txt
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: tile.width - 46
            Text {
                text: tile.title
                elide: Text.ElideRight
                width: parent.width
                font.family: Theme.font
                font.pixelSize: 11
                font.bold: true
                color: tile.active ? "white" : Theme.txt
            }
            Text {
                text: tile.sub
                elide: Text.ElideRight
                width: parent.width
                font.family: Theme.font
                font.pixelSize: 9
                color: tile.active ? Qt.rgba(1, 1, 1, 0.75) : Theme.dim
            }
        }
    }

    TapHandler { id: tileTap; onTapped: tile.clicked() }
}
