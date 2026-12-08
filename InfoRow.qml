// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Item {
    id: line

    property string label: ""
    property string value: ""

    width: parent ? parent.width : 300
    height: 26

    Text {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 130
        text: line.label
        font.family: Theme.font
        font.pixelSize: 11
        color: Theme.dim
    }
    Text {
        anchors.left: parent.left
        anchors.leftMargin: 136
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: line.value
        font.family: Theme.font
        font.pixelSize: 11
        color: Theme.txt
    }
}
