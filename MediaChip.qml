// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell.Services.Mpris
import QtQuick
import "."

Rectangle {
    id: media

    readonly property var player: {
        const list = Mpris.players ? Mpris.players.values : []
        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i]
        return list.length ? list[0] : null
    }

    readonly property string label: {
        if (!media.player) return ""
        const t = String(media.player.trackTitle || "")
        const a = String(media.player.trackArtist || "")
        if (!t.length) return ""
        return a.length ? a + " — " + t : t
    }

    visible: media.label.length > 0
    implicitHeight: 27
    implicitWidth: visible ? Math.min(230, row.width + 18) : 0
    radius: 13
    color: ma.containsMouse ? Qt.rgba(1, 1, 1, 0.17) : Qt.rgba(1, 1, 1, 0.07)
    Behavior on color { ColorAnimation { duration: Theme.durFade } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: media.player && media.player.isPlaying ? "" : ""
            font.family: Theme.mono
            font.pixelSize: 11
            color: Theme.txt
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 170)
            elide: Text.ElideRight
            text: media.label
            font.family: Theme.font
            font.pixelSize: 10
            color: Theme.dim
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (!media.player) return
            try {
                if (mouse.button === Qt.RightButton) media.player.next()
                else media.player.togglePlaying()
            } catch (e) {}
        }
    }
    WheelHandler {
        onWheel: event => {
            if (!media.player) return
            try {
                if (event.angleDelta.y > 0) media.player.next()
                else media.player.previous()
            } catch (e) {}
        }
    }
}
