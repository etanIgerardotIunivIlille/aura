// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell.Hyprland
import QtQuick
import "."

Item {
    id: pip

    property int wsId: 1
    property bool focused: false

    readonly property bool occupied: {
        const list = Hyprland.workspaces.values
        for (let i = 0; i < list.length; i++)
            if (list[i].id === pip.wsId) return true
        return false
    }

    width: 24
    height: 22
    scale: wsTap.pressed ? 0.88 : 1
    Behavior on scale {
        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.13)
        opacity: (wsHov.hovered && !pip.focused) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
    }

    Text {
        anchors.centerIn: parent
        text: pip.wsId
        font.family: Theme.font
        font.pixelSize: 11
        font.bold: true
        color: pip.focused ? "white" : Theme.dim
        Behavior on color { ColorAnimation { duration: Theme.durFade } }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        spacing: 2
        visible: !pip.focused

        Repeater {
            model: Math.min(3, Winman.countOn(pip.wsId))
            Rectangle {
                width: 3; height: 3; radius: 2
                color: Theme.dim
            }
        }
    }

    HoverHandler { id: wsHov }
    TapHandler {
        id: wsTap
        onTapped: Hyprland.dispatch("hl.dsp.focus({ workspace = " + pip.wsId + " })")
    }
}
