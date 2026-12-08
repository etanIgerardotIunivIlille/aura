// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    property string glyph: ""
    property int value: 0
    property bool shown: false
    property bool armed: false

    visible: root.shown
    anchors { bottom: true }
    margins { bottom: 150 }
    implicitWidth: 250
    implicitHeight: 62
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "quickshell:osd"
    WlrLayershell.layer: WlrLayer.Overlay

    function flash(g, v) {
        if (!root.armed) return
        root.glyph = g
        root.value = v
        root.shown = true
        hideTimer.restart()
    }

    Timer { id: hideTimer; interval: 1400; onTriggered: root.shown = false }
    Timer { interval: 3000; running: true; onTriggered: root.armed = true }

    property bool lowWarned: false

    Connections {
        target: Sys
        function onBatteryChanged() {
            if (Sys.plugged) { root.lowWarned = false; return }
            if (Sys.battery <= 15 && !root.lowWarned) {
                root.lowWarned = true
                root.flash("", Sys.battery)
                Sys.exec("notify-send -u critical 'Batterie faible' '"
                         + Sys.battery + " % restants — branche le chargeur'")
            }
        }
        function onVolumeChanged()     { root.flash(Sys.muted ? "" : "", Sys.volume) }
        function onMutedChanged()      { root.flash(Sys.muted ? "" : "", Sys.volume) }
        function onBrightnessChanged() { root.flash("", Sys.brightness) }
        function onMicMutedChanged() {
            root.flash(Sys.micMuted ? "" : "", Sys.micMuted ? 0 : 100)
        }
        function onNightLightChanged() {
            root.flash("", Sys.nightLight ? 100 : 0)
        }
    }

    Glass {
        anchors.fill: parent
        rad: 20
        tint: 0.12

        scale: root.shown ? 1 : 0.9
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        Row {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 13

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.glyph
                font.family: Theme.mono
                font.pixelSize: 17
                color: Theme.txt
            }

            Rectangle {
                id: osdTrack
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 100
                height: 6
                radius: 3
                color: Qt.rgba(1, 1, 1, 0.18)

                Rectangle {
                    width: osdTrack.width * Math.max(0, Math.min(100, root.value)) / 100
                    height: parent.height
                    radius: 3
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Theme.a1 }
                        GradientStop { position: 1; color: Theme.a2 }
                    }
                    Behavior on width { NumberAnimation { duration: 140 } }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                horizontalAlignment: Text.AlignRight
                text: root.value + "%"
                font.family: Theme.font
                font.pixelSize: 12
                font.bold: true
                color: Theme.txt
            }
        }
    }
}
