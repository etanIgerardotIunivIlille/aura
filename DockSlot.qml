// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell.Widgets
import QtQuick
import "."

Item {
    id: slot

    property real cursorX: -9999
    property real rowX: 0
    property url  source
    property string label: ""
    property string initial: ""
    property bool dotted: false
    property bool dim: false
    property bool highlighted: false

    property bool controls: false

    signal activated()
    signal minimized()
    signal closed()
    signal menuRequested(real x)
    signal maximizeRequested()

    readonly property int cell: Theme.dockCell
    readonly property real sigma: 42
    readonly property real amp: Theme.effects ? 0.36 : 0

    width: slot.cell
    height: 34

    readonly property real centre: x + width / 2 + slot.rowX
    readonly property real dist: (Theme.lite || slot.cursorX < -9000)
                               ? 9999 : slot.cursorX - slot.centre
    readonly property real b: Math.exp(-(slot.dist / slot.sigma) * (slot.dist / slot.sigma))
    readonly property real mag: 1 + slot.amp * slot.b
    readonly property real push: -slot.dist / slot.sigma * slot.b * 13

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.14)
        opacity: slot.highlighted ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
    }

    Rectangle {
        visible: String(slot.source).length === 0 || ico.status === Image.Error
        width: Theme.dockIcon
        height: Theme.dockIcon
        radius: Theme.dockIcon / 3.2
        anchors.bottom: parent.bottom
        x: (slot.width - width) / 2 + slot.push
        y: -slot.b * 9
        scale: slot.mag * (tap.pressed ? 0.88 : 1)
        transformOrigin: Item.Bottom
        opacity: slot.dim ? 0.45 : 1
        color: Qt.rgba(1, 1, 1, 0.16)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.13)

        Text {
            anchors.centerIn: parent
            text: slot.initial
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.dockIcon * 0.52)
            font.bold: true
            color: Theme.txt
        }

        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop
                              epsilon: 0.002 }
        }
        Behavior on y {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }
    }

    IconImage {
        id: ico
        implicitSize: Theme.dockIcon
        anchors.bottom: parent.bottom
        x: (slot.width - width) / 2 + slot.push
        y: -slot.b * 9
        scale: slot.mag * (tap.pressed ? 0.88 : 1)
        transformOrigin: Item.Bottom
        opacity: (slot.dim ? 0.45 : 1) * (ico.status === Image.Error ? 0 : 1)
        source: slot.source

        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop
                              epsilon: 0.002 }
        }
        Behavior on y {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }
        Behavior on x {
            SpringAnimation { spring: Theme.springGlide; damping: Theme.dampGlide }
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -4
        width: slot.highlighted ? 11 : 3
        height: 3
        radius: 2
        color: slot.highlighted ? Theme.a1 : Theme.txt
        opacity: slot.dotted ? (slot.dim ? 0.4 : 0.85) : 0
        Behavior on width {
            SpringAnimation { spring: Theme.springGlide; damping: Theme.dampGlide }
        }
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 2
        width: tipTxt.width + 18
        height: 21
        opacity: slot.b > 0.75 ? 1 : 0
        scale: slot.b > 0.75 ? 1 : 0.8
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: Qt.rgba(0, 0, 0, 0.78)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.10)
        }
        Text {
            id: tipTxt
            anchors.centerIn: parent
            width: Math.min(implicitWidth, 220)
            elide: Text.ElideRight
            text: slot.label
            font.family: Theme.font
            font.pixelSize: 10
            color: "white"
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -15
        spacing: 3
        visible: slot.controls && slotHov.hovered
        z: 5

        WinBtn {
            width: 15; height: 15; radius: 8
            glyph: slot.dim ? "▴" : "–"
            onClicked: slot.minimized()
        }
        WinBtn {
            width: 15; height: 15; radius: 8
            glyph: "×"
            hot: "#e5534b"
            onClicked: slot.closed()
        }
    }

    HoverHandler { id: slotHov }

    TapHandler {
        id: tap
        acceptedButtons: Qt.LeftButton
        onSingleTapped: slot.activated()
        onDoubleTapped: slot.maximizeRequested()
    }
    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: slot.closed()
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: {
            const p = slot.mapToItem(null, slot.width / 2, 0)
            slot.menuRequested(p.x)
        }
    }
}
