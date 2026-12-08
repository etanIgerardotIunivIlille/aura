// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "."

Scope {
    id: scope

    signal toggleLauncher()
    signal toggleControlCenter()

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: bar.modelData

            readonly property bool wide:     bar.width > 1250
            readonly property bool veryWide: bar.width > 1550

            anchors { top: true; left: true; right: true }
            margins { top: Theme.margin; left: Theme.margin; right: Theme.margin }
            implicitHeight: Theme.barHeight
            exclusiveZone: Theme.barHeight + Theme.margin
            color: "transparent"
            WlrLayershell.namespace: "quickshell:bar"

            Glass {
                anchors.fill: parent
                rad: Theme.barHeight / 2

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    spacing: 6

                    Rectangle {
                        id: wsBox
                        Layout.preferredHeight: 26
                        Layout.preferredWidth: 5 * 24 + 4 * 2 + 6
                        Layout.minimumWidth: 5 * 24 + 4 * 2 + 6
                        radius: 13
                        color: Qt.rgba(1, 1, 1, 0.07)

                        readonly property int activeWs:
                            Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

                        Rectangle {
                            width: 24; height: 22; radius: 10
                            y: 2
                            x: 3 + (Math.max(1, Math.min(5, wsBox.activeWs)) - 1) * 26
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Theme.a1 }
                                GradientStop { position: 1; color: Theme.a2 }
                            }
                            Behavior on x {
                                SpringAnimation { spring: Theme.springGlide
                                                  damping: Theme.dampGlide
                                                  epsilon: 0.3 }
                            }
                        }

                        WheelHandler {
                            onWheel: event => {
                                const d = event.angleDelta.y > 0 ? -1 : 1
                                const n = Math.max(1, Math.min(5, wsBox.activeWs + d))
                                if (n !== wsBox.activeWs)
                                    Hyprland.dispatch("hl.dsp.focus({ workspace = " + n + " })")
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 2

                            Repeater {
                                model: 5

                                WsPip {
                                    id: pipItem
                                    required property int index
                                    wsId: pipItem.index + 1
                                    focused: wsBox.activeWs === pipItem.index + 1
                                }
                            }
                        }
                    }

                    Row {
                        Layout.leftMargin: 6
                        Layout.maximumWidth: bar.wide ? 300 : 190
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 7
                        clip: true

                        readonly property var win: Winman.activeWindow

                        TapHandler {
                            acceptedButtons: Qt.MiddleButton
                            onTapped: if (parent.win) Winman.close(parent.win)
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: text.length > 0
                            text: parent.win ? Winman.prettyName(parent.win) : ""
                            font.family: Theme.font
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.txt
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, 230)
                            elide: Text.ElideRight
                            text: parent.win ? Winman.titleOf(parent.win) : "Bureau"
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.dim
                        }
                    }

                    WinControls {
                        Layout.leftMargin: 8
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        Layout.preferredWidth: clockCol.width + 24
                        Layout.preferredHeight: 30
                        radius: 11
                        color: clockHov.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Column {
                            id: clockCol
                            anchors.centerIn: parent
                            spacing: 0
                            Text {
                                text: Qt.formatDateTime(clock.date, Ui.clock24 ? "HH:mm" : "h:mm AP")
                                font.family: Theme.font; font.pixelSize: 13; font.bold: true
                                color: Theme.txt
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                            Text {
                                text: clock.date.toLocaleDateString(Qt.locale("fr_FR"), "dddd d MMMM")
                                font.family: Theme.font; font.pixelSize: 9
                                color: Theme.dim
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }
                        HoverHandler { id: clockHov }
                        TapHandler {
                            onTapped: {
                                const p = parent.mapToItem(null, parent.width / 2, 0)
                                Ui.calendarX = p.x + Theme.margin
                                Ui.calendar = !Ui.calendar
                            }
                        }

                        TapHandler {
                            acceptedButtons: Qt.MiddleButton
                            onTapped: Ui.toggleClockFormat()
                        }

                        TapHandler {
                            acceptedButtons: Qt.RightButton
                            onTapped: {
                                const d = Qt.formatDateTime(clock.date, "dd/MM/yyyy")
                                Sys.exec("printf '%s' " + JSON.stringify(d) + " | wl-copy")
                                Sys.exec("notify-send -t 1800 'Date copiée' " + JSON.stringify(d))
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Loader {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.rightMargin: 2
                        source: "MediaChip.qml"
                    }

                    Loader {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.rightMargin: 2
                        source: "Tray.qml"
                    }

                    Chip {
                        glyph: ""
                        label: Sys.wifi
                        tip: "Réseau · clic droit : Wi-Fi et Bluetooth"
                        alert: Sys.wifi === "Déconnecté"
                        onClicked: scope.toggleControlCenter()

                        onRightClicked: { Ui.networkTab = 0; Ui.network = true }
                    }
                    Chip {
                        glyph: Sys.muted ? "" : ""
                        label: Sys.volume + "%"
                        tip: "Volume · molette pour régler, clic pour couper"
                        onClicked: Sys.toggleMute()
                        onScrolled: d => Sys.setVolume(Sys.volume + d * 5)
                        onRightClicked: Sys.exec("pavucontrol")
                    }
                    Chip {
                        visible: Sys.hasBattery
                        glyph: Sys.plugged ? "" : ""
                        label: Sys.batteryText
                        tip: Sys.batteryDetail
                        alert: Sys.hasBattery && !Sys.plugged && Sys.battery <= 20
                        onRightClicked: Sys.exec("notify-send 'Batterie' "
                            + JSON.stringify(Sys.batteryDetail
                              + (Sys.batHealth > 0 ? " · santé " + Sys.batHealth + " %" : "")))
                        onClicked: scope.toggleControlCenter()
                    }
                    Chip {
                        visible: bar.wide || Sys.cpu >= 90
                        glyph: ""
                        label: Sys.cpu + "%"
                        tip: "Processeur · clic : moniteur de processus"
                        alert: Sys.cpu >= 90
                        onClicked: Ui.procs = true
                    }
                    Chip {
                        visible: bar.wide && Sys.weather.length > 0
                        glyph: ""
                        label: Sys.weather
                        tip: "Météo · clic pour la prévision"
                        onClicked: Ui.weather = true
                    }
                    Chip {
                        visible: Sys.btDevice.length > 0
                        glyph: ""
                        label: bar.wide ? Sys.btDevice : ""
                        onClicked: scope.toggleControlCenter()
                        onRightClicked: { Ui.networkTab = 1; Ui.network = true }
                    }
                    Chip {
                        visible: bar.wide && Sys.layout.length > 0
                        glyph: ""
                        label: Sys.layout
                        tip: "Disposition du clavier · clic pour changer"
                        onClicked: Sys.exec("hyprctl switchxkblayout all next")
                    }
                    Chip {
                        visible: bar.veryWide
                        glyph: ""
                        label: Sys.brightness + "%"
                        tip: "Luminosité · molette pour régler"
                        onClicked: Sys.setBrightness(Sys.brightness >= 100 ? 30 : 100)
                        onScrolled: d => Sys.setBrightness(
                            Math.max(5, Math.min(100, Sys.brightness + d * 5)))
                    }
                    Chip {
                        visible: Sys.cpuTemp >= 70 || (bar.veryWide && Sys.cpuTemp > 0)
                        glyph: ""
                        label: Sys.cpuTemp + "°"
                        tip: "Température du processeur"
                        alert: Sys.cpuTemp >= 85
                        onClicked: Sys.exec("foot -e btop || kitty -e btop")
                    }

                    Chip {
                        visible: bar.veryWide
                            && (Sys.netDown > 20 || Sys.netUp > 20)
                        glyph: "\uf0ec"
                        label: Sys.netText
                        tip: "Débit réseau · descendant et montant"
                        onClicked: { Ui.networkTab = 0; Ui.network = true }
                    }

                    Chip {
                        visible: Sys.diskPct >= 85 || (bar.veryWide && Sys.diskPct > 0)
                        glyph: "\uf0a0"
                        label: Sys.diskPct + "%"
                        alert: Sys.diskPct >= 92
                        tip: "Disque · " + Sys.diskText
                        onClicked: scope.toggleControlCenter()
                    }

                    Chip {
                        visible: bar.wide && Sys.updates > 0
                        glyph: "\uf021"
                        label: Sys.updates
                        tip: Sys.updates + " mise(s) à jour disponible(s)"
                        onClicked: Sys.exec(
                            "foot -e sh -c 'sudo pacman -Syu; read -n1' || " +
                            "kitty -e sh -c 'sudo pacman -Syu; read -n1' || " +
                            "alacritty -e sh -c 'sudo pacman -Syu; read -n1'")
                    }

                    Chip {
                        visible: Sys.recording
                        glyph: "\uf111"
                        label: Sys.recText
                        alert: true
                        tip: "Enregistrement · clic pour arrêter"
                        onClicked: Sys.toggleRecord()
                    }
                    Chip {
                        visible: bar.veryWide
                        glyph: ""
                        label: Sys.ramText
                        tip: "Mémoire vive"
                        onClicked: Sys.exec("foot -e btop || kitty -e btop || alacritty -e btop")
                    }

                    BarBtn {
                        Layout.alignment: Qt.AlignVCenter
                        glyph: Winman.anyVisible ? "▭" : "▣"
                        mono: false
                        onClicked: Winman.toggleDesktop()
                    }

                    BarBtn {
                        Layout.alignment: Qt.AlignVCenter
                        glyph: ""
                        active: GameMode.active
                        onClicked: GameMode.toggle()
                    }

                    BarBtn {
                        Layout.alignment: Qt.AlignVCenter
                        glyph: "⊞"
                        mono: false
                        onClicked: scope.toggleLauncher()
                    }

                    Item {
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: bell.implicitWidth
                        implicitHeight: bell.implicitHeight

                        BarBtn {
                            id: bell
                            glyph: Notifs.dnd ? "\uf1f6" : "\uf0f3"
                            onClicked: Ui.notifs = !Ui.notifs
                        }

                        Rectangle {
                            visible: Notifs.count > 0 && !Ui.notifs
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: 1
                            anchors.rightMargin: 1
                            width: Math.max(13, badge.width + 6)
                            height: 13
                            radius: 7
                            color: Notifs.dnd ? Theme.dim : "#e5534b"

                            Text {
                                id: badge
                                anchors.centerIn: parent
                                text: Notifs.count > 9 ? "9+" : Notifs.count
                                font.family: Theme.font
                                font.pixelSize: 8
                                font.bold: true
                                color: "#ffffff"
                            }
                        }
                    }

                    BarBtn {
                        Layout.alignment: Qt.AlignVCenter
                        glyph: "\uf011"
                        onClicked: Ui.power = true
                    }
                }
            }
        }
    }
}
