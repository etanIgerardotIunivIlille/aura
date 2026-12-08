// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: btn

    property string glyph: "×"
    property color  hot: Qt.rgba(1, 1, 1, 0.22)
    property bool   enabledWhen: true
    signal clicked()

    width: 20
    height: 20
    radius: 10
    opacity: btn.enabledWhen ? 1 : 0.35
    color: ma.containsMouse && btn.enabledWhen ? btn.hot : Qt.rgba(1, 1, 1, 0.08)
    scale: ma.pressed ? 0.88 : 1

    Behavior on color { ColorAnimation { duration: Theme.durFade } }
    Behavior on scale {
        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
    }

    Text {
        anchors.centerIn: parent
        text: btn.glyph
        font.family: Theme.font
        font.pixelSize: 12
        color: Theme.txt
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        onClicked: if (btn.enabledWhen) btn.clicked()
    }
}
