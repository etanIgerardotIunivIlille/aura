// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    property int tab: 0

    onVisibleChanged: if (visible) Sys.loadLog()

    visible: Ui.about
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:about"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.about = false
    }

    Glass {
        id: card
        width: Math.min(620, parent.width - 2 * Theme.margin)
        height: Math.min(540, parent.height - Theme.barHeight - 120)
        anchors.centerIn: parent
        rad: 24
        tint: 0.30

        Rectangle {
            anchors.fill: parent
            radius: 24
            color: "#07080b"
            opacity: 0.94
        }

        scale: Ui.about ? 1 : 0.95
        opacity: Ui.about ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Row {
                width: parent.width
                spacing: 13

                Rectangle {
                    width: 46; height: 46; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Theme.a1 }
                        GradientStop { position: 1; color: Theme.a2 }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "⊞"
                        font.pixelSize: 21
                        color: "white"
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text {
                        text: Legal.appName + "  " + Legal.version
                        font.family: Theme.font
                        font.pixelSize: 16
                        font.bold: true
                        color: Theme.txt
                    }
                    Text {
                        text: Legal.copyright
                        font.family: Theme.font
                        font.pixelSize: 11
                        color: Theme.dim
                    }
                    Text {
                        text: Legal.contact
                        font.family: Theme.font
                        font.pixelSize: 10
                        color: Theme.dim
                    }
                }

                Item { width: Math.max(0, parent.width - 320); height: 1 }

                WinBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "×"
                    hot: "#e5534b"
                    onClicked: Ui.about = false
                }
            }

            Row {
                spacing: 6

                Repeater {
                    model: ["Licence GPL-3.0", "Composants tiers", "Système", "Journal"]

                    Rectangle {
                        id: tabBtn
                        required property int index
                        required property string modelData
                        width: tabTxt.width + 22
                        height: 28
                        radius: 14
                        color: root.tab === tabBtn.index
                             ? Qt.rgba(1, 1, 1, 0.18)
                             : (tabMa.containsMouse ? Qt.rgba(1, 1, 1, 0.10)
                                                    : Qt.rgba(1, 1, 1, 0.05))
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Text {
                            id: tabTxt
                            anchors.centerIn: parent
                            text: tabBtn.modelData
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: root.tab === tabBtn.index ? Theme.txt : Theme.dim
                        }

                        MouseArea {
                            id: tabMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.tab = tabBtn.index
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: parent.height - 186
                radius: 14
                color: Qt.rgba(0, 0, 0, 0.26)
                clip: true

                Flickable {
                    id: flick
                    anchors.fill: parent
                    anchors.margins: 13
                    contentHeight: body.height
                    contentWidth: width
                    boundsBehavior: Flickable.StopAtBounds

                    Text {
                        id: body
                        visible: root.tab < 2
                        width: flick.width
                        wrapMode: Text.Wrap
                        text: root.tab === 0 ? Legal.license : Legal.thirdParty
                        font.family: Theme.mono
                        font.pixelSize: 10
                        lineHeight: 1.25
                        color: Theme.txt
                    }
                }

                Column {
                    width: parent.width
                    spacing: 7
                    visible: root.tab === 3

                    Row {
                        width: parent.width
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "60 dernières lignes"
                            font.family: Theme.font
                            font.pixelSize: 10
                            color: Theme.dim
                        }
                        Item { width: Math.max(0, parent.width - 210); height: 1 }
                        WinBtn { glyph: "\uf021"; onClicked: Sys.loadLog() }
                        Item { width: 5; height: 1 }
                        WinBtn {
                            glyph: "\uf0c5"
                            onClicked: Sys.exec("printf '%s' "
                                + JSON.stringify(Sys.shellLog) + " | wl-copy")
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Qt.rgba(1, 1, 1, 0.09)
                    }

                    Text {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: Sys.shellLog.length ? Sys.shellLog
                                                  : "Journal vide pour le moment."
                        font.family: Theme.mono
                        font.pixelSize: 9
                        color: Theme.dim
                    }
                }

                Column {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 1
                    visible: root.tab === 2

                    InfoRow { label: "Interface";    value: Legal.appName + " " + Legal.version }
                    InfoRow { label: "Distribution"; value: SysInfo.distro }
                    InfoRow { label: "Noyau";        value: SysInfo.kernel }
                    InfoRow { label: "Compositeur";  value: SysInfo.compositor }
                    InfoRow { label: "Moteur";       value: SysInfo.shellVersion }
                    InfoRow { label: "Session";      value: SysInfo.session }
                    InfoRow { label: "Processeur";   value: SysInfo.cpu }
                    InfoRow { label: "Carte vidéo";  value: SysInfo.gpu }
                    InfoRow { label: "Mémoire";      value: SysInfo.ram }
                    InfoRow { label: "Titulaire";    value: Legal.owner }
                    InfoRow { label: "Licence";      value: Legal.licenseId }
                    InfoRow { label: "Contact";      value: Legal.contact }
                    InfoRow { label: "Temps d'écran"; value: Sys.screenTimeText }
                    InfoRow { label: "Allumé depuis"; value: Sys.uptime }
                    InfoRow {
                        label: "Batterie"
                        value: Sys.hasBattery
                             ? Sys.batteryDetail
                               + (Sys.batHealth > 0 ? "  ·  santé " + Sys.batHealth + " %" : "")
                             : "Aucune"
                    }
                    InfoRow { label: "Disque"; value: Sys.diskPct + " %  ·  " + Sys.diskText }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    y: 4 + flick.visibleArea.yPosition * (parent.height - 8)
                    width: 3
                    radius: 2
                    height: Math.max(26, flick.visibleArea.heightRatio * (parent.height - 8))
                    color: Qt.rgba(1, 1, 1, 0.22)
                    visible: root.tab < 2 && flick.visibleArea.heightRatio < 1
                }
            }

            Item {
                width: parent.width
                height: 34

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.tab === 1
                        ? "Les composants listés restent régis par leurs licences d'origine."
                        : "Document contractuel · " + Legal.appName + " " + Legal.version
                    font.family: Theme.font
                    font.pixelSize: 9
                    color: Theme.dim
                }

                Rectangle {
                    id: closeBtn
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 96
                    height: 30
                    radius: 15
                    color: closeMa.containsMouse ? Qt.rgba(1, 1, 1, 0.20)
                                                 : Qt.rgba(1, 1, 1, 0.09)
                    scale: closeMa.pressed ? 0.95 : 1
                    Behavior on color { ColorAnimation { duration: Theme.durFade } }
                    Behavior on scale {
                        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "Fermer"
                        font.family: Theme.font
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.txt
                    }

                    MouseArea {
                        id: closeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: Ui.about = false
                    }
                }
            }
        }
    }
}
