// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Rectangle {
    id: row

    property string label: ""
    property string hint: ""
    property string kind: "switch"
    property bool   on: false
    property var    options: []
    property int    index: 0
    property string value: ""
    property string actionText: "Ouvrir"
    property bool   danger: false

    signal toggled()
    signal chose(int i)
    signal triggered()

    width: parent ? parent.width : 400
    height: Math.max(52, txt.height + 22)
    radius: 13
    color: hov.hovered ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(1, 1, 1, 0.035)
    Behavior on color { ColorAnimation { duration: Theme.durFade } }

    HoverHandler { id: hov }

    Column {
        id: txt
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 14
        width: parent.width - ctl.width - 40
        spacing: 2

        Text {
            width: parent.width
            text: row.label
            wrapMode: Text.Wrap
            font.family: Theme.font
            font.pixelSize: 12
            color: row.danger ? "#ff9a92" : Theme.txt
        }
        Text {
            width: parent.width
            visible: row.hint.length > 0
            text: row.hint
            wrapMode: Text.Wrap
            font.family: Theme.font
            font.pixelSize: 10
            color: Theme.dim2
        }
    }

    Item {
        id: ctl
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 13
        width: childrenRect.width
        height: 28

        Rectangle {
            visible: row.kind === "switch"
            width: 42
            height: 24
            radius: 12
            anchors.verticalCenter: parent.verticalCenter
            color: row.on ? Theme.a1 : Qt.rgba(1, 1, 1, 0.14)
            Behavior on color { ColorAnimation { duration: Theme.durFade } }

            Rectangle {
                width: 18
                height: 18
                radius: 9
                color: "#ffffff"
                anchors.verticalCenter: parent.verticalCenter
                x: row.on ? parent.width - width - 3 : 3
                Behavior on x {
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }
            }

            MouseArea { anchors.fill: parent; onClicked: row.toggled() }
        }

        Row {
            visible: row.kind === "choice"
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Repeater {
                model: row.options

                Rectangle {
                    id: opt
                    required property int index
                    required property var modelData
                    readonly property bool sel: opt.index === row.index
                    width: optTxt.width + 18
                    height: 26
                    radius: 9
                    color: opt.sel ? Theme.a1
                         : oma.containsMouse ? Qt.rgba(1, 1, 1, 0.16)
                         : Qt.rgba(1, 1, 1, 0.06)
                    Behavior on color { ColorAnimation { duration: Theme.durFade } }

                    Text {
                        id: optTxt
                        anchors.centerIn: parent
                        text: opt.modelData
                        font.family: Theme.font
                        font.pixelSize: 10
                        color: opt.sel ? "#ffffff" : Theme.txt
                    }

                    MouseArea {
                        id: oma
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: row.chose(opt.index)
                    }
                }
            }
        }

        Rectangle {
            visible: row.kind === "action"
            anchors.verticalCenter: parent.verticalCenter
            width: actTxt.width + 24
            height: 28
            radius: 10
            color: ama.containsMouse
                 ? (row.danger ? Qt.rgba(0.90, 0.33, 0.29, 0.40) : Qt.rgba(1, 1, 1, 0.20))
                 : (row.danger ? Qt.rgba(0.90, 0.33, 0.29, 0.22) : Qt.rgba(1, 1, 1, 0.09))
            Behavior on color { ColorAnimation { duration: Theme.durFade } }

            Text {
                id: actTxt
                anchors.centerIn: parent
                text: row.actionText
                font.family: Theme.font
                font.pixelSize: 11
                color: Theme.txt
            }

            MouseArea {
                id: ama
                anchors.fill: parent
                hoverEnabled: true
                onClicked: row.triggered()
            }
        }

        Text {
            visible: row.kind === "info"
            anchors.verticalCenter: parent.verticalCenter
            text: row.value
            font.family: Theme.font
            font.pixelSize: 11
            color: Theme.dim
        }
    }
}
