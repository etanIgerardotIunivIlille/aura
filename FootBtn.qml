// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: btn

    property string glyph: ""
    signal clicked()

    width: 29
    height: 29
    radius: 15
    color: fHov.hovered ? Qt.rgba(1, 1, 1, 0.2) : Qt.rgba(1, 1, 1, 0.08)
    Behavior on color { ColorAnimation { duration: Theme.durFade } }

    Text {
        anchors.centerIn: parent
        text: btn.glyph
        font.family: Theme.mono
        font.pixelSize: 12
        color: Theme.txt
    }

    HoverHandler { id: fHov }
    TapHandler { onTapped: btn.clicked() }
}
