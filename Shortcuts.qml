// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    readonly property var groups: [
        { title: "Fenêtres", keys: [
            ["Super + Q",             "Fermer la fenêtre"],
            ["Super + H",             "Réduire"],
            ["Super + D",             "Afficher le bureau"],
            ["Super + F",             "Plein écran"],
            ["Super + V",             "Fenêtre flottante"],
            ["Super + Maj + C",       "Centrer"],
            ["Super + P",             "Épingler"],
            ["Super + Ctrl + T",      "Toujours au-dessus"],
            ["Super + O",             "Rendre plus opaque"],
            ["Super + Maj + O",       "Rendre plus transparente"],
            ["Alt + Tab",             "Fenêtre suivante"],
            ["Super + Tab",           "Vue d'ensemble"],
            ["Super + flèches",       "Changer de fenêtre"],
            ["Super + Maj + flèches", "Déplacer la fenêtre"],
            ["Super + Ctrl + flèches","Redimensionner"],
            ["Super + Alt + flèches", "Accrocher à un bord"]
        ]},
        { title: "Bureaux", keys: [
            ["Super + 1 … 5",         "Aller au bureau"],
            ["Super + Maj + 1 … 5",   "Y envoyer la fenêtre"],
            ["Molette sur la barre",  "Bureau suivant"],
            ["Molette sur le dock",   "Bureau suivant"]
        ]},
        { title: "Shell", keys: [
            ["Super + Espace",        "Lanceur"],
            ["Super + C",             "Centre de contrôle"],
            ["Super + I",             "Paramètres"],
            ["Super + K",             "Cet aide-mémoire"],
            ["Super + Échap",         "Menu d'alimentation"],
            ["Super + N",             "Notes rapides"],
            ["Super + Maj + V",       "Presse-papier"],
            ["Super + W",             "Réseaux et appareils"],
            ["Super + Maj + P",       "Moniteur de processus"],
            ["Super + Ctrl + E",      "Emoji"],
            ["Super + Maj + M",       "Prévision météo"],
            ["Super + Ctrl + P",      "Mode présentation"],
            ["Super + Maj + G",       "Mode Jeu"],
            ["Super + G",             "Mode Jeu (compositeur)"],
            ["Super + B",             "Mode nuit"],
            ["Super + M",             "Couper le micro"],
            ["Super + L",             "Verrouiller l'écran"],
            ["Super + Maj + N",       "Centre de notifications"],
            ["Super + Ctrl + D",      "Ne pas déranger"],
            ["Super + A",             "Son et appareils"],
            ["Super + R",             "Relancer la barre"],
            ["Super + Ctrl + R",      "Recharger la config"]
        ]},
        { title: "Applications", keys: [
            ["Super + Entrée",        "Terminal"],
            ["Super + E",             "Fichiers"],
            ["Super + Maj + B",       "Navigateur"],
            ["Super + Maj + T",       "Moniteur système"],
            ["Super + Maj + E",       "Explorateur en console"],
            ["Super + Maj + A",       "Mixeur audio"],
            ["Super + Maj + I",       "Réglages réseau avancés"]
        ]},
        { title: "Captures et média", keys: [
            ["Super + Maj + S",       "Zone à la souris"],
            ["Super + Maj + W",       "Fenêtre active"],
            ["Impr. écran",           "Tout l'écran"],
            ["Super + Maj + K",       "Pipette de couleur"],
            ["Super + Maj + R",       "Enregistrer l'écran"],
            ["Super + Maj + D",       "Capture dans 3 secondes"],
            ["Super + , / .",         "Volume fin"]
        ]}
    ]

    property string find: ""
    onVisibleChanged: if (!visible) { root.find = ""; sfind.text = "" }

    function keep(k) {
        if (root.find.length === 0) return true
        const q = root.find.toLowerCase()
        return k[0].toLowerCase().indexOf(q) !== -1
            || k[1].toLowerCase().indexOf(q) !== -1
    }

    function filteredKeys(g) {
        const out = []
        for (let i = 0; i < g.keys.length; i++)
            if (root.keep(g.keys[i])) out.push(g.keys[i])
        return out
    }

    visible: Ui.shortcuts
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:shortcuts"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.shortcuts = false
    }

    Glass {
        id: card
        anchors.centerIn: parent
        width: Math.min(760, parent.width - 2 * Theme.margin)
        height: Math.min(520, parent.height - 140)
        rad: 24
        solid: true

        scale: Ui.shortcuts ? 1 : 0.95
        opacity: Ui.shortcuts ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Row {
                width: parent.width
                Text {
                    text: "Raccourcis clavier"
                    font.family: Theme.font
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.txt
                }
                Item { width: 14; height: 1 }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(140, parent.width - 350)
                    height: 30
                    radius: 10
                    color: Qt.rgba(1, 1, 1, 0.07)

                    TextInput {
                        id: sfind
                        anchors.fill: parent
                        anchors.leftMargin: 11
                        anchors.rightMargin: 11
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        font.family: Theme.font
                        font.pixelSize: 11
                        color: Theme.txt
                        focus: Ui.shortcuts
                        onTextChanged: root.find = sfind.text
                        Keys.onEscapePressed: Ui.shortcuts = false

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: sfind.text.length === 0
                            text: "Filtrer…"
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.dim2
                        }
                    }
                }

                Item { width: 12; height: 1 }
                WinBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "×"
                    hot: "#e5534b"
                    onClicked: Ui.shortcuts = false
                }
            }

            Flickable {
                id: flick
                width: parent.width
                height: parent.height - 50
                contentHeight: grid.height
                contentWidth: width
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Grid {
                    id: grid
                    width: flick.width
                    columns: 2
                    columnSpacing: 22
                    rowSpacing: 16

                    Repeater {
                        model: root.groups

                        Column {
                            id: grp
                            required property var modelData
                            readonly property var shown: root.filteredKeys(grp.modelData)
                            visible: grp.shown.length > 0
                            width: (grid.width - 22) / 2
                            spacing: 3

                            Text {
                                text: grp.modelData.title
                                font.family: Theme.font
                                font.pixelSize: 11
                                font.bold: true
                                color: Theme.a1
                                bottomPadding: 3
                            }

                            Repeater {
                                model: grp.shown

                                Item {
                                    id: krow
                                    required property var modelData
                                    width: grp.width
                                    height: 22

                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: kTxt.width + 12
                                        height: 18
                                        radius: 5
                                        color: Qt.rgba(1, 1, 1, 0.09)
                                        Text {
                                            id: kTxt
                                            anchors.centerIn: parent
                                            text: krow.modelData[0]
                                            font.family: Theme.mono
                                            font.pixelSize: 9
                                            color: Theme.txt
                                        }
                                    }
                                    Text {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 150
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        text: krow.modelData[1]
                                        font.family: Theme.font
                                        font.pixelSize: 10
                                        color: Theme.dim
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
