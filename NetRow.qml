// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: row

    property string title: ""
    property string sub: ""
    property string glyph: ""
    property bool connected: false

    signal picked()
    signal secondary()

    height: 46
    radius: 12
    color: row.connected ? Qt.rgba(0.37, 0.62, 1.0, 0.22)
         : ma.containsMouse ? Qt.rgba(1, 1, 1, 0.12)
         : Qt.rgba(1, 1, 1, 0.05)
    Behavior on color { ColorAnimation { duration: Theme.durFade } }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 11

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: row.glyph
            font.family: Theme.mono
            font.pixelSize: 13
            color: row.connected ? Theme.a1 : Theme.dim
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 60
            spacing: 1
            Text {
                width: parent.width
                elide: Text.ElideRight
                text: row.title
                font.family: Theme.font
                font.pixelSize: 11
                font.bold: row.connected
                color: Theme.txt
            }
            Text {
                width: parent.width
                elide: Text.ElideRight
                text: row.sub
                font.family: Theme.font
                font.pixelSize: 9
                color: Theme.dim
            }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) row.secondary()
            else row.picked()
        }
    }
}
