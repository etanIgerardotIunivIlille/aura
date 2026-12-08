// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import "."

Row {
    id: tray
    spacing: 3

    Repeater {
        model: SystemTray.items

        Item {
            id: cell
            required property var modelData
            width: 22
            height: 22

            Rectangle {
                anchors.fill: parent
                radius: 11
                color: Qt.rgba(1, 1, 1, 0.14)
                opacity: cellMa.containsMouse ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: 15
                source: cell.modelData.icon
            }

            MouseArea {
                id: cellMa
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        try { cell.modelData.secondaryActivate() } catch (e) {}
                    } else {
                        try { cell.modelData.activate() } catch (e) {}
                    }
                }
            }
        }
    }
}
