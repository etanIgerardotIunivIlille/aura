// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: row

    property string glyph: ""
    property string label: ""
    property bool danger: false
    signal picked()

    width: parent ? parent.width : 180
    height: 28
    radius: 8
    color: ma.containsMouse
         ? (row.danger ? Qt.rgba(0.90, 0.33, 0.29, 0.30) : Qt.rgba(1, 1, 1, 0.14))
         : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.durFade } }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 10
        spacing: 9

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 13
            text: row.glyph
            font.family: Theme.font
            font.pixelSize: 12
            color: row.danger ? "#ff9a92" : Theme.txt
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: row.label
            font.family: Theme.font
            font.pixelSize: 11
            color: row.danger ? "#ff9a92" : Theme.txt
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.picked()
    }
}
