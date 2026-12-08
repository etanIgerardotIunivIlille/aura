// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    readonly property var win: Winman.menuWin

    visible: root.win !== null
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:winmenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        onClicked: Winman.closeMenu()
    }

    Glass {
        id: card
        width: 216
        height: col.height + 16
        rad: 16
        tint: 0.13
        solid: true

        x: Math.max(Theme.margin,
             Math.min(parent.width - card.width - Theme.margin,
                      Winman.menuX - card.width / 2))
        y: Winman.menuFromDock
           ? parent.height - card.height - 98
           : Theme.barHeight + Theme.margin + 8

        opacity: root.win ? 1 : 0
        scale: root.win ? 1 : 0.94
        transformOrigin: Winman.menuFromDock ? Item.Bottom : Item.Top
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: col
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 8
            spacing: 1

            MenuRow {
                glyph: "▴"; label: "Rouvrir"
                visible: Winman.isHidden(root.win)
                onPicked: { Winman.restore(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "–"; label: "Réduire"
                visible: !Winman.isHidden(root.win)
                onPicked: { Winman.minimize(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "▢"; label: "Plein écran"
                onPicked: { Winman.maximize(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "◰"; label: "Fenêtre flottante"
                onPicked: { Winman.toggleFloat(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "⊕"; label: "Centrer"
                onPicked: { Winman.center(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "⚲"
                label: Winman.isPinned(Winman.classOf(root.win))
                     ? "Retirer du dock" : "Épingler au dock"
                onPicked: {
                    Winman.togglePin(Winman.classOf(root.win))
                    Winman.closeMenu()
                }
            }
            MenuRow {
                glyph: "⇩"; label: "Réduire les autres"
                onPicked: { Winman.minimizeOthers(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "⇧"
                label: Winman.isTop(root.win)
                     ? "Ne plus garder au-dessus" : "Toujours au-dessus"
                onPicked: { Winman.toggleTop(root.win); Winman.closeMenu() }
            }

            MenuRow {
                glyph: "⤫"
                label: "Fermer toutes ses fenêtres"
                danger: true
                onPicked: {
                    Sys.closeClass(Winman.classOf(root.win))
                    Winman.closeMenu()
                }
            }

            MenuRow {
                glyph: "⚲"
                label: {
                    const id = Winman.classOf(root.win)
                    return Settings.get("pins", []).indexOf(id) !== -1
                         ? "Retirer du dock" : "Épingler au dock"
                }
                onPicked: {
                    const id = Winman.classOf(root.win)
                    const l = Settings.get("pins", []).slice()
                    const i = l.indexOf(id)
                    if (i === -1) l.push(id); else l.splice(i, 1)
                    Settings.set("pins", l)
                    Winman.closeMenu()
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            Text {
                text: "  Transparence"
                font.family: Theme.font
                font.pixelSize: 9
                color: Theme.dim
                topPadding: 5
                bottomPadding: 3
            }

            Row {
                spacing: 5
                leftPadding: 8
                bottomPadding: 4

                Repeater {
                    model: [
                        { v: 1.00, t: "100" },
                        { v: 0.92, t: "92" },
                        { v: 0.80, t: "80" },
                        { v: 0.65, t: "65" }
                    ]

                    Rectangle {
                        id: opBtn
                        required property var modelData
                        width: 36; height: 24; radius: 8
                        color: opHov.containsMouse ? Qt.rgba(1, 1, 1, 0.20)
                                                   : Qt.rgba(1, 1, 1, 0.07)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Text {
                            anchors.centerIn: parent
                            text: opBtn.modelData.t
                            font.family: Theme.font
                            font.pixelSize: 10
                            color: Theme.txt
                        }

                        MouseArea {
                            id: opHov
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                Winman.setOpacity(root.win, opBtn.modelData.v)
                                Winman.closeMenu()
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            Text {
                text: "  Envoyer vers"
                font.family: Theme.font
                font.pixelSize: 9
                color: Theme.dim
                topPadding: 5
                bottomPadding: 3
            }

            Row {
                spacing: 5
                leftPadding: 8
                bottomPadding: 4

                Repeater {
                    model: 5
                    Rectangle {
                        id: wsBtn
                        required property int index
                        width: 28; height: 24; radius: 8
                        color: wsBtnHov.containsMouse ? Qt.rgba(1, 1, 1, 0.20)
                                                : Qt.rgba(1, 1, 1, 0.07)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }
                        Text {
                            anchors.centerIn: parent
                            text: wsBtn.index + 1
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.txt
                        }
                        MouseArea {
                            id: wsBtnHov
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                Winman.sendTo(root.win, wsBtn.index + 1)
                                Winman.closeMenu()
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            MenuRow {
                glyph: "⊗"; label: "Fermer les autres"
                danger: true
                onPicked: { Winman.closeOthers(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "×"; label: "Fermer"
                danger: true
                onPicked: { Winman.close(root.win); Winman.closeMenu() }
            }
            MenuRow {
                glyph: "⨯"; label: "Forcer la fermeture"
                danger: true
                onPicked: { Winman.kill(root.win); Winman.closeMenu() }
            }
        }
    }
}
