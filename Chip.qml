// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: chip

    property string glyph: ""
    property string label: ""
    property bool alert: false
    property string tip: ""
    signal clicked()
    signal rightClicked()
    signal scrolled(int dir)

    implicitHeight: 27
    implicitWidth: chipRow.width + 20
    radius: 13
    color: chip.alert ? Qt.rgba(0.90, 0.33, 0.29, chipHov.hovered ? 0.42 : 0.26)
         : chipHov.hovered ? Qt.rgba(1, 1, 1, 0.17)
         : Qt.rgba(1, 1, 1, 0.07)
    scale: chipTap.pressed ? 0.93 : 1
    Behavior on color { ColorAnimation { duration: Theme.durFade } }
    Behavior on scale {
        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
    }

    Row {
        id: chipRow
        anchors.centerIn: parent
        spacing: 6
        Text {
            text: chip.glyph
            font.family: Theme.mono
            font.pixelSize: 12
            color: chip.alert ? "#ff9a92" : Theme.txt
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: chip.label
            font.family: Theme.font
            font.pixelSize: 11
            color: chip.alert ? "#ff9a92" : Theme.txt
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Rectangle {
        visible: chip.tip.length > 0 && chipHov.hovered
        anchors.top: parent.bottom
        anchors.topMargin: 7
        anchors.horizontalCenter: parent.horizontalCenter
        width: tipTxt.width + 18
        height: 24
        radius: 8
        color: Qt.rgba(0.02, 0.03, 0.05, 0.95)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.11)
        z: 50

        Text {
            id: tipTxt
            anchors.centerIn: parent
            text: chip.tip
            font.family: Theme.font
            font.pixelSize: 10
            color: Theme.txt
        }
    }

    HoverHandler { id: chipHov }
    TapHandler { id: chipTap; onTapped: chip.clicked() }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: chip.rightClicked()
    }
    WheelHandler {
        onWheel: event => chip.scrolled(event.angleDelta.y > 0 ? 1 : -1)
    }
}
