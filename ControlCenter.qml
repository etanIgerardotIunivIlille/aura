// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    property bool shown: false

    function toggle() { root.shown = !root.shown }
    onShownChanged: if (root.shown) {
        Sys.loadWallpapers(); Sys.loadProcs(); Sys.loadAudio(); Sys.checkUpdates()
    }
    function dismiss() { root.shown = false }

    visible: root.shown
    anchors { top: true; right: true; bottom: true; left: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:control"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismiss()
    }

    Glass {
        id: panel
        width: 320
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: Theme.margin
        anchors.topMargin: Theme.barHeight + Theme.margin + 6

        height: Math.min(col.height + 28,
                         root.height - (Theme.barHeight + Theme.margin + 6) - 18)
        rad: 24
        solid: true

        transformOrigin: Item.TopRight
        scale: root.shown ? 1 : 0.92
        opacity: root.shown ? 1 : 0
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop; epsilon: 0.004 }
        }
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }

        MouseArea { anchors.fill: parent }

        Flickable {
            id: ccFlick
            anchors.fill: parent
            anchors.margins: 14
            contentHeight: col.height
            contentWidth: width
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: -8
                y: ccFlick.visibleArea.yPosition * ccFlick.height
                width: 3
                radius: 2
                height: Math.max(30, ccFlick.visibleArea.heightRatio * ccFlick.height)
                color: Qt.rgba(1, 1, 1, 0.22)
                visible: ccFlick.visibleArea.heightRatio < 1
                z: 10
            }

        Column {
            id: col
            width: ccFlick.width
            spacing: 9

            Grid {
                id: tiles
                columns: 2
                spacing: 8
                width: parent.width

                readonly property real tileWidth: (tiles.width - tiles.spacing) / 2

                CcTile {
                    width: tiles.tileWidth
                    title: "Wi-Fi"
                    sub: Sys.wifi + (Sys.wifiSignal >= 0 ? "  ·  " + Sys.wifiSignal + " %" : "")
                    glyph: ""
                    active: Sys.wifi !== "Déconnecté"
                    onClicked: { root.dismiss(); Ui.networkTab = 0; Ui.network = true }
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Bluetooth"
                    sub: Sys.btDevice.length ? Sys.btDevice
                       : (Sys.btPowered ? "Activé" : "Désactivé")
                    glyph: ""
                    active: Sys.btPowered
                    onClicked: { root.dismiss(); Ui.networkTab = 1; Ui.network = true }
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Mode Jeu"
                    sub: GameMode.active ? "Actif · " + GameMode.fps + " fps" : "Inactif"
                    glyph: ""
                    active: GameMode.active
                    onClicked: GameMode.toggle()
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Mode nuit"
                    sub: Sys.nightLight ? "Teinte chaude" : "Désactivé"
                    glyph: ""
                    active: Sys.nightLight
                    onClicked: Sys.toggleNight()
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Micro"
                    sub: Sys.micMuted ? "Coupé" : "Actif"
                    glyph: Sys.micMuted ? "" : ""
                    active: !Sys.micMuted
                    onClicked: Sys.toggleMic()
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Capture"
                    sub: "Zone à la souris"
                    glyph: ""
                    active: false
                    onClicked: {
                        root.dismiss()
                        Sys.exec("$HOME/.config/quickshell/aura-shell/screenshot.sh --zone")
                    }
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Veille auto"
                    sub: Sys.idleOn ? "Verrouille à 10 min" : "Désactivée"
                    glyph: ""
                    active: Sys.idleOn
                    onClicked: Sys.toggleIdle()
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Mode avion"
                    sub: Sys.airplane ? "Radios coupées" : "Désactivé"
                    glyph: ""
                    active: Sys.airplane
                    onClicked: Sys.toggleAirplane()
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Capture écran"
                    sub: "Tout l'écran"
                    glyph: ""
                    active: false
                    onClicked: {
                        root.dismiss()
                        Sys.exec("$HOME/.config/quickshell/aura-shell/screenshot.sh --full")
                    }
                }
                CcTile {
                    width: tiles.tileWidth
                    title: "Ne pas déranger"
                    sub: Notifs.dnd ? "Gardées sans s'afficher" : "Désactivé"
                    glyph: ""
                    active: Notifs.dnd
                    onClicked: Notifs.toggleDnd()
                }
            }

            CcSlider {
                width: col.width
                label: "Luminosité"
                glyph: ""
                value: Sys.brightness
                onMoved: v => Sys.setBrightness(v)
            }
            CcSlider {
                width: col.width
                label: "Volume"
                glyph: Sys.muted ? "" : ""
                value: Sys.volume
                onMoved: v => Sys.setVolume(v)
            }

            Glass {
                width: parent.width
                height: sysCol.height + 22
                rad: 16
                tint: 0.07
                shadow: false
                Column {
                    id: sysCol
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 11
                    spacing: 6
                    Row {
                        width: parent.width
                        Text { text: "Processeur"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 120); height: 1 }
                        Text { text: Sys.cpu + " %"; font.family: Theme.font; font.pixelSize: 11; color: Theme.txt }
                    }
                    Row {
                        width: parent.width
                        Text { text: "Mémoire"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 180); height: 1 }
                        Text { text: Sys.ramText; font.family: Theme.font; font.pixelSize: 11; color: Theme.txt }
                    }
                    Row {
                        width: parent.width
                        visible: Sys.cpuTemp > 0
                        Text { text: "Température"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 160); height: 1 }
                        Text { text: Sys.cpuTemp + " °C"; font.family: Theme.font; font.pixelSize: 11
                               color: Sys.cpuTemp >= 85 ? "#ff9a92" : Theme.txt }
                    }
                    Row {
                        width: parent.width
                        visible: Sys.hasBattery
                        Text { text: "Batterie"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 190); height: 1 }
                        Text {
                            text: Sys.batteryText + (Sys.plugged ? " · sur secteur" : "")
                            font.family: Theme.font; font.pixelSize: 11
                            color: (!Sys.plugged && Sys.battery <= 20) ? "#ff9a92" : Theme.txt
                        }
                    }
                    Row {
                        width: parent.width
                        Text { text: "Allumé depuis"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 190); height: 1 }
                        Text { text: Sys.uptime; font.family: Theme.font; font.pixelSize: 11; color: Theme.txt }
                    }
                    Row {
                        width: parent.width
                        Text { text: "Rendu"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 230); height: 1 }
                        Text {
                            text: (Theme.lite ? "Léger" : "Complet")
                                + (Theme.cores > 0 ? "  ·  " + Theme.cores + " cœurs" : "")
                            font.family: Theme.font; font.pixelSize: 11; color: Theme.txt
                        }
                    }
                    Row {
                        width: parent.width
                        Text { text: "Temps d'écran aujourd'hui"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 240); height: 1 }
                        Text { text: Sys.screenTimeText; font.family: Theme.font; font.pixelSize: 11; color: Theme.txt }
                    }
                    Row {
                        width: parent.width
                        visible: Sys.diskPct > 0
                        Text { text: "Disque"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 210); height: 1 }
                        Text {
                            text: Sys.diskPct + " %  ·  " + Sys.diskText
                            font.family: Theme.font; font.pixelSize: 11
                            color: Sys.diskPct >= 92 ? "#ff9a92" : Theme.txt
                        }
                    }
                    Row {
                        width: parent.width
                        Text { text: "Réseau"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 220); height: 1 }
                        Text { text: Sys.netText; font.family: Theme.mono; font.pixelSize: 10; color: Theme.txt }
                    }
                    Row {
                        width: parent.width
                        visible: Sys.batHealth > 0
                        Text { text: "Santé de la batterie"; font.family: Theme.font; font.pixelSize: 11; color: Theme.dim }
                        Item { width: Math.max(0, parent.width - 220); height: 1 }
                        Text {
                            text: Sys.batHealth + " %"
                            font.family: Theme.font; font.pixelSize: 11
                            color: Sys.batHealth < 60 ? "#ff9a92" : Theme.txt
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 46
                radius: 14
                color: setMa.containsMouse ? Qt.rgba(1, 1, 1, 0.16)
                                           : Qt.rgba(1, 1, 1, 0.07)
                Behavior on color { ColorAnimation { duration: Theme.durFade } }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    spacing: 12

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uf085"
                        font.family: Theme.mono
                        font.pixelSize: 14
                        color: Theme.txt
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Text {
                            text: "Tous les paramètres"
                            font.family: Theme.font
                            font.pixelSize: 12
                            color: Theme.txt
                        }
                        Text {
                            text: "Apparence, énergie, captures, performance…"
                            font.family: Theme.font
                            font.pixelSize: 9
                            color: Theme.dim2
                        }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    text: "Super + I"
                    font.family: Theme.mono
                    font.pixelSize: 9
                    color: Theme.dim2
                }

                MouseArea {
                    id: setMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { root.dismiss(); Ui.settings = true }
                }
            }

            Row {
                width: parent.width
                spacing: 7

                Repeater {
                    model: [
                        { g: "\uf0ea", t: "Presse-papier", a: "clip" },
                        { g: "\uf249", t: "Notes",         a: "notes" },
                        { g: "\uf118", t: "Emoji",         a: "emoji" },
                        { g: "\uf1fe", t: "Processus",     a: "procs" }
                    ]

                    Rectangle {
                        id: qa
                        required property var modelData
                        width: (parent.width - 21) / 4
                        height: 54
                        radius: 13
                        color: qma.containsMouse ? Qt.rgba(1, 1, 1, 0.16)
                                                 : Qt.rgba(1, 1, 1, 0.06)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Column {
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qa.modelData.g
                                font.family: Theme.mono
                                font.pixelSize: 14
                                color: Theme.txt
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qa.modelData.t
                                font.family: Theme.font
                                font.pixelSize: 9
                                color: Theme.dim
                            }
                        }

                        MouseArea {
                            id: qma
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                root.dismiss()
                                const a = qa.modelData.a
                                if (a === "clip")  Ui.clipboard = true
                                else if (a === "notes") Ui.notes = true
                                else if (a === "emoji") Ui.emoji = true
                                else if (a === "procs") Ui.procs = true
                            }
                        }
                    }
                }
            }

            Row {
                id: foot
                width: parent.width
                spacing: 7

                Text {
                    text: "Aura 8.0"
                    font.family: Theme.font; font.pixelSize: 10
                    color: Theme.dim
                    anchors.verticalCenter: parent.verticalCenter
                }
                Item { width: Math.max(0, parent.width - 150); height: 1 }

                FootBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: ""
                    onClicked: Sys.exec("makoctl dismiss -a")
                }
                FootBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: ""
                    onClicked: Sys.lockSession()
                }
                FootBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: ""
                    onClicked: Sys.suspend()
                }
                FootBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "⏻"
                    onClicked: { root.dismiss(); Ui.power = true }
                }
            }
        }
        }
    }
}
