// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    property date shownMonth: new Date()

    visible: Ui.calendar
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:calendar"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    readonly property var moisFr: ["janvier", "février", "mars", "avril", "mai", "juin",
                                   "juillet", "août", "septembre", "octobre",
                                   "novembre", "décembre"]

    QtObject {
        id: tick
        property date now: new Date()
    }
    Timer {
        running: Ui.calendar
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: tick.now = new Date()
    }

    function shift(n) {
        const d = new Date(root.shownMonth)
        d.setMonth(d.getMonth() + n)
        root.shownMonth = d
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.calendar = false
    }

    Glass {
        id: card
        width: 296
        height: body.height + 24
        rad: 20
        tint: 0.13
        solid: true

        x: Math.max(Theme.margin,
             Math.min(parent.width - card.width - Theme.margin,
                      Ui.calendarX - card.width / 2))
        y: Theme.barHeight + Theme.margin + 8

        scale: Ui.calendar ? 1 : 0.94
        opacity: Ui.calendar ? 1 : 0
        transformOrigin: Item.Top
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: body
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 12
            spacing: 10

            Item {
                width: parent.width
                height: 26

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.moisFr[root.shownMonth.getMonth()] + " "
                        + root.shownMonth.getFullYear()
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.bold: true
                    color: Theme.txt
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    WinBtn { glyph: "‹"; onClicked: root.shift(-1) }
                    WinBtn { glyph: "•"; onClicked: root.shownMonth = new Date() }
                    WinBtn { glyph: "›"; onClicked: root.shift(1) }
                }
            }

            Row {
                spacing: 0
                Text {
                    width: 24
                    horizontalAlignment: Text.AlignHCenter
                    text: "S"
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Qt.rgba(1, 1, 1, 0.25)
                }
                Repeater {
                    model: ["L", "M", "M", "J", "V", "S", "D"]
                    Text {
                        id: dayHead
                        required property string modelData
                        width: 34
                        horizontalAlignment: Text.AlignHCenter
                        text: dayHead.modelData
                        font.family: Theme.font
                        font.pixelSize: 9
                        color: Theme.dim
                    }
                }
            }

            Grid {
                columns: 8
                spacing: 0

                Repeater {
                    model: 48

                    Item {
                        id: cellItem
                        required property int index
                        readonly property bool isWeekCol: cellItem.index % 8 === 0
                        width: cellItem.isWeekCol ? 24 : 34
                        height: 30

                        readonly property int firstDow: {
                            const f = new Date(root.shownMonth.getFullYear(),
                                               root.shownMonth.getMonth(), 1)
                            return (f.getDay() + 6) % 7
                        }
                        readonly property int slot: cellItem.index - Math.floor(cellItem.index / 8) - 1
                        readonly property int dayNum: cellItem.slot - cellItem.firstDow + 1
                        readonly property int lastDay: new Date(
                            root.shownMonth.getFullYear(),
                            root.shownMonth.getMonth() + 1, 0).getDate()
                        readonly property bool inMonth:
                            cellItem.dayNum >= 1 && cellItem.dayNum <= cellItem.lastDay

                        readonly property bool isToday: {
                            const n = new Date()
                            return cellItem.inMonth
                                && n.getDate() === cellItem.dayNum
                                && n.getMonth() === root.shownMonth.getMonth()
                                && n.getFullYear() === root.shownMonth.getFullYear()
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: 26; height: 26; radius: 13
                            visible: !cellItem.isWeekCol && cellItem.isToday
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Theme.a1 }
                                GradientStop { position: 1; color: Theme.a2 }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: cellItem.isWeekCol
                            text: {
                                const d = new Date(root.shownMonth.getFullYear(),
                                                   root.shownMonth.getMonth(), 1)
                                const first = (d.getDay() + 6) % 7
                                const day = Math.floor(cellItem.index / 8) * 7 - first + 1
                                const ref = new Date(root.shownMonth.getFullYear(),
                                                     root.shownMonth.getMonth(), day)
                                const t = new Date(ref.getFullYear(), ref.getMonth(), ref.getDate())
                                t.setDate(t.getDate() + 3 - ((t.getDay() + 6) % 7))
                                const w1 = new Date(t.getFullYear(), 0, 4)
                                return 1 + Math.round(((t - w1) / 86400000
                                       - 3 + ((w1.getDay() + 6) % 7)) / 7)
                            }
                            font.family: Theme.font
                            font.pixelSize: 9
                            color: Qt.rgba(1, 1, 1, 0.25)
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !cellItem.isWeekCol && cellItem.inMonth
                            text: cellItem.dayNum
                            font.family: Theme.font
                            font.pixelSize: 11
                            font.bold: cellItem.isToday
                            color: cellItem.isToday ? "white" : Theme.txt
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.09)
            }

            Repeater {
                model: [
                    { v: "Tokyo",     o:  9 },
                    { v: "Londres",   o:  0 },
                    { v: "New York",  o: -5 }
                ]

                Row {
                    id: wc
                    required property var modelData
                    width: body.width
                    topPadding: 2

                    Text {
                        text: wc.modelData.v
                        font.family: Theme.font
                        font.pixelSize: 10
                        color: Theme.dim
                    }
                    Item { width: Math.max(0, body.width - 150); height: 1 }
                    Text {
                        text: {
                            const n = tick.now
                            const utc = n.getTime() + n.getTimezoneOffset() * 60000
                            const d = new Date(utc + wc.modelData.o * 3600000)
                            return Qt.formatDateTime(d, "ddd HH:mm")
                        }
                        font.family: Theme.mono
                        font.pixelSize: 10
                        color: Theme.txt
                    }
                }
            }

            Item { width: 1; height: 2 }
        }
    }
}
