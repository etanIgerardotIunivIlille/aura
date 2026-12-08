// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.welcome
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:welcome"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    property int step: 0

    readonly property var steps: [
        {
            t: "Bienvenue dans Aura",
            b: "Quelques gestes suffisent pour tout piloter. "
             + "Cette visite en montre cinq ; elle ne reviendra plus.",
            k: ""
        },
        {
            t: "Ouvrir une application",
            b: "Le lanceur cherche parmi toutes tes applications. "
             + "Tape « = 12*7 » pour calculer, « ? » pour chercher sur le web, "
             + "« > » pour lancer une commande.",
            k: "Super + Espace"
        },
        {
            t: "Régler la machine",
            b: "Wi-Fi, son, luminosité, thème, fond d'écran, profils "
             + "d'alimentation : tout est au même endroit.",
            k: "Super + C"
        },
        {
            t: "Ranger les fenêtres",
            b: "Accroche une fenêtre à un bord d'écran, ou retrouve-les "
             + "toutes d'un coup d'œil avec la vue d'ensemble.",
            k: "Super + Alt + flèches   ·   Super + Tab"
        },
        {
            t: "Ne rien manquer",
            b: "Les notifications sont gardées dans leur centre, même "
             + "pendant « ne pas déranger ».",
            k: "Super + Maj + N"
        },
        {
            t: "Tout le reste",
            b: "Cinquante raccourcis sont listés dans l'aide-mémoire. "
             + "Garde ce raccourci en tête, il répond à tout.",
            k: "Super + K"
        }
    ]

    function next() {
        if (root.step < root.steps.length - 1) root.step += 1
        else root.finish()
    }
    function finish() {
        Settings.set("seenWelcome", true)
        Ui.welcome = false
        root.step = 0
    }

    MouseArea { anchors.fill: parent }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.5)
        opacity: Ui.welcome ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
    }

    Glass {
        anchors.centerIn: parent
        width: Math.min(440, parent.width - 2 * Theme.margin)
        height: wc.height + 36
        rad: 24
        solid: true
        scale: Ui.welcome ? 1 : 0.93
        opacity: Ui.welcome ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        Column {
            id: wc
            anchors.centerIn: parent
            width: parent.width - 36
            spacing: 10

            Text {
                width: wc.width
                text: root.steps[root.step].t
                wrapMode: Text.Wrap
                font.family: Theme.font
                font.pixelSize: 19
                font.bold: true
                color: Theme.txt
            }

            Text {
                width: wc.width
                text: root.steps[root.step].b
                wrapMode: Text.Wrap
                lineHeight: 1.25
                font.family: Theme.font
                font.pixelSize: 12
                color: Theme.dim
            }

            Rectangle {
                visible: root.steps[root.step].k.length > 0
                width: kt.width + 22
                height: 32
                radius: 10
                color: Qt.rgba(1, 1, 1, 0.09)

                Text {
                    id: kt
                    anchors.centerIn: parent
                    text: root.steps[root.step].k
                    font.family: Theme.mono
                    font.pixelSize: 12
                    color: Theme.txt
                }
            }

            Item { width: 1; height: 4 }

            Row {
                width: wc.width
                spacing: 6

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    Repeater {
                        model: root.steps.length

                        Rectangle {
                            id: dot
                            required property int index
                            width: dot.index === root.step ? 16 : 6
                            height: 6
                            radius: 3
                            color: dot.index === root.step
                                 ? Theme.a1 : Qt.rgba(1, 1, 1, 0.22)
                            Behavior on width {
                                NumberAnimation { duration: 160 }
                            }
                            Behavior on color { ColorAnimation { duration: 160 } }
                        }
                    }
                }

                Item {
                    width: Math.max(0, wc.width - 220)
                    height: 1
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 74
                    height: 32
                    radius: 11
                    color: skipMa.containsMouse ? Qt.rgba(1, 1, 1, 0.16)
                                                : Qt.rgba(1, 1, 1, 0.06)
                    Behavior on color { ColorAnimation { duration: Theme.durFade } }

                    Text {
                        anchors.centerIn: parent
                        text: "Passer"
                        font.family: Theme.font
                        font.pixelSize: 11
                        color: Theme.dim
                    }
                    MouseArea {
                        id: skipMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.finish()
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 86
                    height: 32
                    radius: 11
                    color: nextMa.containsMouse ? Qt.lighter(Theme.a1, 1.15) : Theme.a1
                    Behavior on color { ColorAnimation { duration: Theme.durFade } }

                    Text {
                        anchors.centerIn: parent
                        text: root.step === root.steps.length - 1 ? "Terminer" : "Suivant"
                        font.family: Theme.font
                        font.pixelSize: 11
                        font.bold: true
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: nextMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.next()
                    }
                }
            }
        }
    }

    Item {
        focus: Ui.welcome
        Keys.onEscapePressed: root.finish()
        Keys.onReturnPressed: root.next()
    }
}
