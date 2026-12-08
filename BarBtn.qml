// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: btn

    property string glyph: ""
    property bool active: false
    property bool mono: true
    signal clicked()

    implicitWidth: 28
    implicitHeight: 28
    radius: 14

    color: btn.active ? Theme.a1
         : ma.containsMouse ? Qt.rgba(1, 1, 1, 0.18)
         : Qt.rgba(1, 1, 1, 0.07)
    scale: ma.pressed ? 0.9 : 1

    Behavior on color { ColorAnimation { duration: Theme.durFade } }
    Behavior on scale {
        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
    }

    Text {
        anchors.centerIn: parent
        text: btn.glyph
        font.family: btn.mono ? Theme.mono : Theme.font
        font.pixelSize: 13
        color: btn.active ? "white" : Theme.txt
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        onClicked: btn.clicked()
    }
}
