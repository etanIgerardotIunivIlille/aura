// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Item {
    id: root

    property int  rad: Theme.radius
    property real tint: Theme.glassOpacity
    property bool specular: true
    property bool shadow: true

    property bool solid: false
    default property alias content: inner.data

    Repeater {
        model: root.shadow && Theme.effects ? 3 : 0

        Rectangle {
            id: sh
            required property int index
            anchors.fill: parent
            anchors.margins: -(sh.index + 1) * 2
            radius: root.rad + (sh.index + 1) * 2
            color: "transparent"
            border.width: 2
            border.color: Qt.rgba(0, 0, 0, Theme.shade * 0.22 / (sh.index + 1))
            z: -2
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.rad
        visible: root.solid
        color: Theme.light ? Theme.bgLight : Theme.bgDark
        opacity: Theme.light ? 0.96 : 0.93
        z: -1
    }

    Rectangle {
        id: base
        anchors.fill: parent
        radius: root.rad
        color: Qt.rgba(1, 1, 1, root.tint)
        clip: true

        Behavior on color { ColorAnimation { duration: Theme.durFade } }

        Rectangle {
            visible: root.specular && Theme.wantSpecular
            anchors.fill: parent
            radius: parent.radius
            opacity: hover.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 260 } }

            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, Theme.specular) }
                GradientStop { position: 0.6; color: "transparent" }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0.00; color: Qt.rgba(1, 1, 1, Theme.rimTop * 0.30) }
                GradientStop { position: 0.35; color: "transparent" }
                GradientStop { position: 0.88; color: "transparent" }
                GradientStop { position: 1.00; color: Qt.rgba(1, 1, 1, Theme.rimBottom * 0.5) }
            }
        }

        Image {
            anchors.fill: parent
            visible: Theme.grain > 0
            opacity: Theme.grain
            source: Qt.resolvedUrl("grain.png")
            fillMode: Image.Tile
            cache: true
            smooth: false
            asynchronous: true
        }

        Item { id: inner; anchors.fill: parent }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.rad
        color: "transparent"
        border.width: 1
        border.color: Theme.border
    }

    Rectangle {
        visible: Theme.rimTop > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 1
        width: parent.width - root.rad
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0;  color: "transparent" }
            GradientStop { position: 0.25; color: Qt.rgba(1, 1, 1, Theme.rimTop) }
            GradientStop { position: 0.75; color: Qt.rgba(1, 1, 1, Theme.rimTop) }
            GradientStop { position: 1.0;  color: "transparent" }
        }
    }

    HoverHandler { id: hover; enabled: Theme.wantSpecular }
}
