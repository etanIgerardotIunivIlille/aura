// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import "."

PanelWindow {
    id: root

    visible: Ui.emoji
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:emoji"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    onVisibleChanged: if (visible) { find.text = ""; find.forceActiveFocus() }

    readonly property var all: [
        { c: "😀", k: "sourire content rire" },
        { c: "😃", k: "sourire content joie" },
        { c: "😄", k: "rire content heureux" },
        { c: "😆", k: "mdr rire larmes" },
        { c: "😅", k: "rire sueur gene" },
        { c: "🤣", k: "mdr ptdr roule rire" },
        { c: "😂", k: "pleure de rire mdr" },
        { c: "🙂", k: "sourire leger" },
        { c: "😉", k: "clin oeil" },
        { c: "😊", k: "content timide" },
        { c: "😇", k: "ange sage" },
        { c: "😍", k: "amour coeur yeux" },
        { c: "😘", k: "bisou coeur" },
        { c: "😗", k: "bisou" },
        { c: "😋", k: "miam delicieux langue" },
        { c: "😛", k: "langue moqueur" },
        { c: "🤪", k: "fou dingue langue" },
        { c: "😎", k: "lunettes cool classe" },
        { c: "🤓", k: "intello lunettes nerd" },
        { c: "🧐", k: "monocle regarde doute" },
        { c: "🤔", k: "reflechir doute hmm" },
        { c: "😐", k: "neutre sans avis" },
        { c: "😑", k: "sans expression" },
        { c: "😶", k: "sans bouche silence" },
        { c: "😒", k: "blase sceptique" },
        { c: "🙄", k: "yeux au ciel soupir" },
        { c: "😬", k: "grimace malaise" },
        { c: "🤥", k: "menteur pinocchio" },
        { c: "😪", k: "fatigue sommeil" },
        { c: "😴", k: "dort sommeil nuit" },
        { c: "😫", k: "epuise fatigue" },
        { c: "🥵", k: "chaud chaleur" },
        { c: "🥶", k: "froid gele" },
        { c: "🤯", k: "explose cerveau choc" },
        { c: "🤠", k: "cowboy" },
        { c: "🥳", k: "fete anniversaire" },
        { c: "🥸", k: "deguise" },
        { c: "😏", k: "malicieux sourire" },
        { c: "😒", k: "pas content" },
        { c: "😞", k: "decu triste" },
        { c: "😔", k: "pensif triste" },
        { c: "😢", k: "pleure triste" },
        { c: "😭", k: "pleure fort chagrin" },
        { c: "😡", k: "colere enerve rouge" },
        { c: "😠", k: "fache colere" },
        { c: "🤬", k: "jure insulte colere" },
        { c: "😱", k: "peur cri choc" },
        { c: "😨", k: "peur angoisse" },
        { c: "😰", k: "angoisse peur sueur" },
        { c: "😳", k: "gene rouge honte" },
        { c: "🥺", k: "suppliant mignon" },
        { c: "🤑", k: "argent riche dollar" },
        { c: "🤐", k: "bouche cousue secret" },
        { c: "🤒", k: "malade thermometre" },
        { c: "🤕", k: "blesse bandage" },
        { c: "🤢", k: "degout nausee" },
        { c: "🤧", k: "eternue rhume" },
        { c: "😵", k: "ko etourdi" },
        { c: "😯", k: "surpris bouche ouverte" },
        { c: "😲", k: "etonne choc" },
        { c: "😡", k: "rage" },
        { c: "💀", k: "mort crane squelette" },
        { c: "👻", k: "fantome halloween" },
        { c: "👽", k: "alien extraterrestre" },
        { c: "🤖", k: "robot ia" },
        { c: "🤡", k: "clown" },
        { c: "💩", k: "caca merde" },
        { c: "🔥", k: "feu chaud top" },
        { c: "✨",  k: "etoiles brillant magie" },
        { c: "💯", k: "cent parfait note" },
        { c: "❤",  k: "coeur amour rouge" },
        { c: "🧡", k: "coeur orange" },
        { c: "💛", k: "coeur jaune" },
        { c: "💚", k: "coeur vert" },
        { c: "💙", k: "coeur bleu" },
        { c: "💜", k: "coeur violet" },
        { c: "🖤", k: "coeur noir" },
        { c: "💔", k: "coeur brise rupture" },
        { c: "👍", k: "pouce haut ok bien" },
        { c: "👎", k: "pouce bas nul" },
        { c: "👏", k: "applaudit bravo" },
        { c: "🙌", k: "mains levees youpi" },
        { c: "🙏", k: "merci priere stp" },
        { c: "🤝", k: "poignee de main accord" },
        { c: "💪", k: "muscle force" },
        { c: "👋", k: "salut coucou bonjour" },
        { c: "✌",  k: "victoire paix" },
        { c: "🤘", k: "rock cornes" },
        { c: "👀", k: "yeux regarde" },
        { c: "🧠", k: "cerveau intelligent" },
        { c: "👶", k: "bebe" },
        { c: "🐈", k: "chat" },
        { c: "🐕", k: "chien" },
        { c: "🐶", k: "chien tete toutou" },
        { c: "🐱", k: "chat tete minou" },
        { c: "🦊", k: "renard" },
        { c: "🐻", k: "ours" },
        { c: "🐼", k: "panda" },
        { c: "🐰", k: "lapin" },
        { c: "🦁", k: "lion" },
        { c: "🐷", k: "cochon" },
        { c: "🐔", k: "poule coq" },
        { c: "🐧", k: "pingouin manchot" },
        { c: "🐟", k: "poisson" },
        { c: "🐙", k: "poulpe pieuvre" },
        { c: "🦋", k: "papillon" },
        { c: "🐝", k: "abeille" },
        { c: "🌲", k: "sapin arbre" },
        { c: "🌺", k: "fleur hibiscus" },
        { c: "🌷", k: "tulipe fleur" },
        { c: "🍄", k: "champignon" },
        { c: "🍎", k: "pomme fruit" },
        { c: "🍌", k: "banane" },
        { c: "🍇", k: "raisin" },
        { c: "🍓", k: "fraise" },
        { c: "🍉", k: "pasteque" },
        { c: "🍕", k: "pizza" },
        { c: "🍔", k: "burger hamburger" },
        { c: "🍟", k: "frites" },
        { c: "🍣", k: "sushi japon" },
        { c: "🍜", k: "ramen nouilles japon" },
        { c: "🍱", k: "bento japon repas" },
        { c: "🍙", k: "onigiri riz japon" },
        { c: "🍡", k: "dango japon" },
        { c: "🍰", k: "gateau part" },
        { c: "🎂", k: "anniversaire gateau" },
        { c: "🍫", k: "chocolat" },
        { c: "☕",  k: "cafe the chaud" },
        { c: "🍺", k: "biere" },
        { c: "🍾", k: "champagne fete" },
        { c: "🧋", k: "bubble tea the" },
        { c: "⚽",  k: "foot ballon" },
        { c: "🎮", k: "jeu manette gaming" },
        { c: "🎲", k: "de hasard jeu" },
        { c: "🎯", k: "cible objectif" },
        { c: "🏆", k: "trophee gagne" },
        { c: "🥇", k: "medaille or premier" },
        { c: "🎵", k: "musique note" },
        { c: "🎧", k: "casque audio musique" },
        { c: "🎸", k: "guitare" },
        { c: "📷", k: "appareil photo" },
        { c: "🎬", k: "cinema clap video" },
        { c: "📺", k: "television tv" },
        { c: "💻", k: "ordinateur portable pc" },
        { c: "🖥", k: "ordinateur bureau ecran" },
        { c: "📱", k: "telephone mobile" },
        { c: "🔋", k: "batterie" },
        { c: "🔌", k: "prise electrique" },
        { c: "💡", k: "idee ampoule" },
        { c: "🔧", k: "cle outil reparer" },
        { c: "⚙",  k: "reglage engrenage parametres" },
        { c: "🔒", k: "cadenas ferme securite" },
        { c: "🔑", k: "cle mot de passe" },
        { c: "📁", k: "dossier fichier" },
        { c: "📄", k: "document page" },
        { c: "📌", k: "punaise epingle" },
        { c: "📝", k: "note ecrire memo" },
        { c: "✏",  k: "crayon ecrire" },
        { c: "📚", k: "livres etudes" },
        { c: "🎓", k: "diplome etudiant fac" },
        { c: "📈", k: "graphique hausse stats" },
        { c: "📉", k: "graphique baisse" },
        { c: "💰", k: "argent sac euros" },
        { c: "💶", k: "billet euro argent" },
        { c: "🛒", k: "caddie courses achat" },
        { c: "🎁", k: "cadeau" },
        { c: "🎉", k: "fete confettis bravo" },
        { c: "🎊", k: "fete boule confettis" },
        { c: "⏰",  k: "reveil heure alarme" },
        { c: "🕐", k: "heure horloge" },
        { c: "📅", k: "calendrier date" },
        { c: "✈",  k: "avion voyage" },
        { c: "🚗", k: "voiture auto" },
        { c: "🚆", k: "train" },
        { c: "🚲", k: "velo" },
        { c: "🏠", k: "maison" },
        { c: "🏯", k: "chateau japon" },
        { c: "⛩",  k: "sanctuaire japon shinto" },
        { c: "🗼", k: "tour tokyo japon" },
        { c: "🌸", k: "sakura cerisier japon" },
        { c: "🎑", k: "lune japon fete" },
        { c: "🎋", k: "tanabata japon" },
        { c: "🇯", k: "japon drapeau" },
        { c: "🌍", k: "terre monde" },
        { c: "☀",  k: "soleil beau temps" },
        { c: "🌙", k: "lune nuit" },
        { c: "☁",  k: "nuage nuageux" },
        { c: "🌧", k: "pluie" },
        { c: "⛄",  k: "neige bonhomme hiver" },
        { c: "⚡",  k: "eclair rapide" },
        { c: "🌈", k: "arc en ciel" },
        { c: "✅",  k: "coche valide ok fait" },
        { c: "❌",  k: "croix non faux" },
        { c: "⚠",  k: "attention danger" },
        { c: "🚫", k: "interdit non" },
        { c: "❓",  k: "question" },
        { c: "❗",  k: "exclamation important" },
        { c: "💬", k: "bulle message chat" },
        { c: "📧", k: "mail courriel" },
        { c: "🔔", k: "cloche notification" },
        { c: "🔇", k: "muet son coupe" },
        { c: "🚀", k: "fusee lancement rapide" },
        { c: "🛠", k: "outils dev" },
        { c: "🐛", k: "bug insecte erreur" },
        { c: "🧪", k: "test eprouvette labo" }
    ]

    readonly property string q: find.text.trim().toLowerCase()

    readonly property var shown: {
        if (root.q.length === 0) return root.all
        const out = []
        for (let i = 0; i < root.all.length; i++)
            if (root.all[i].k.indexOf(root.q) !== -1) out.push(root.all[i])
        return out
    }

    function copy(c) {
        Sys.exec("printf '%s' " + JSON.stringify(c) + " | wl-copy")
        Ui.emoji = false
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.emoji = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(500, parent.width - 2 * Theme.margin)
        height: Math.min(420, parent.height - 130)
        rad: 22
        solid: true
        scale: Ui.emoji ? 1 : 0.95
        opacity: Ui.emoji ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 11

            Row {
                width: parent.width
                spacing: 9

                Rectangle {
                    width: parent.width - 42
                    height: 34
                    radius: 11
                    color: Qt.rgba(1, 1, 1, 0.07)

                    TextField {
                        id: find
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        placeholderText: "Chercher : coeur, chat, japon…"
                        font.family: Theme.font
                        font.pixelSize: 12
                        color: Theme.txt
                        placeholderTextColor: Theme.dim2
                        background: null
                        Keys.onEscapePressed: Ui.emoji = false
                        onAccepted: if (root.shown.length) root.copy(root.shown[0].c)
                    }
                }
                WinBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "×"
                    hot: "#e5534b"
                    onClicked: Ui.emoji = false
                }
            }

            Flickable {
                id: ef
                width: parent.width
                height: parent.height - 45
                contentHeight: grid.height
                contentWidth: width
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Grid {
                    id: grid
                    width: ef.width
                    columns: Math.max(6, Math.floor(ef.width / 46))
                    spacing: 2

                    Repeater {
                        model: root.shown

                        Rectangle {
                            id: cell
                            required property var modelData
                            width: 44
                            height: 44
                            radius: 11
                            color: ema.containsMouse ? Qt.rgba(1, 1, 1, 0.16)
                                                     : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.durFade } }

                            Text {
                                anchors.centerIn: parent
                                text: cell.modelData.c
                                font.pixelSize: 22
                            }

                            MouseArea {
                                id: ema
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.copy(cell.modelData.c)
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: root.shown.length === 0
                    text: "Rien trouvé"
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim
                }
            }
        }
    }
}
