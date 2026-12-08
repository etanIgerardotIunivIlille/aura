// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: Ui.settings
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:settings"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    property int tab: 0

    readonly property var cats: [
        { g: "", t: "Apparence" },
        { g: "", t: "Fenêtres" },
        { g: "", t: "Son" },
        { g: "", t: "Réseau" },
        { g: "", t: "Énergie" },
        { g: "", t: "Écran et captures" },
        { g: "", t: "Notifications" },
        { g: "", t: "Performance" },
        { g: "", t: "Système" },
        { g: "", t: "À propos" }
    ]

    onVisibleChanged: if (visible) {
        Sys.loadWallpapers()
        Sys.loadAudio()
        Sys.checkUpdates()
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.settings = false }

    Glass {
        anchors.centerIn: parent
        width: Math.min(760, parent.width - 2 * Theme.margin)
        height: Math.min(560, parent.height - 90)
        rad: 22
        solid: true
        scale: Ui.settings ? 1 : 0.95
        opacity: Ui.settings ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
        }

        MouseArea { anchors.fill: parent }

        Row {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 14

            Column {
                id: side
                width: 176
                height: parent.height
                spacing: 2

                Text {
                    text: "Paramètres"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.txt
                    bottomPadding: 9
                    leftPadding: 6
                }

                Repeater {
                    model: root.cats

                    Rectangle {
                        id: cat
                        required property int index
                        required property var modelData
                        readonly property bool sel: cat.index === root.tab
                        width: side.width
                        height: 34
                        radius: 11
                        color: cat.sel ? Qt.rgba(Theme.a1.r, Theme.a1.g, Theme.a1.b, 0.32)
                             : cma.containsMouse ? Qt.rgba(1, 1, 1, 0.10)
                             : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 11
                            spacing: 10

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: cat.modelData.g
                                font.family: Theme.mono
                                font.pixelSize: 12
                                color: Theme.txt
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: cat.modelData.t
                                font.family: Theme.font
                                font.pixelSize: 11
                                color: Theme.txt
                            }
                        }

                        MouseArea {
                            id: cma
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.tab = cat.index
                        }
                    }
                }
            }

            Rectangle {
                width: 1
                height: parent.height
                color: Qt.rgba(1, 1, 1, 0.08)
            }

            Item {
                width: parent.width - side.width - 30
                height: parent.height

                Row {
                    id: head
                    width: parent.width
                    height: 30

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.cats[root.tab].t
                        font.family: Theme.font
                        font.pixelSize: 15
                        font.bold: true
                        color: Theme.txt
                    }
                    Item { width: Math.max(0, parent.width - 240); height: 1 }
                    WinBtn {
                        anchors.verticalCenter: parent.verticalCenter
                        glyph: "×"
                        hot: "#e5534b"
                        onClicked: Ui.settings = false
                    }
                }

                Flickable {
                    id: pane
                    anchors.top: head.bottom
                    anchors.topMargin: 10
                    width: parent.width
                    height: parent.height - 40
                    contentHeight: body.height
                    contentWidth: width
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: body
                        width: pane.width - 8
                        spacing: 5

                        SetRow {
                            visible: root.tab === 0
                            label: "Thème clair"
                            hint: "Inverse les fonds et le texte de tout le shell"
                            on: Theme.light
                            onToggled: Theme.setLight(!Theme.light)
                        }
                        SetRow {
                            visible: root.tab === 0
                            label: "Taille du dock"
                            hint: "Hauteur des icônes de la barre des tâches"
                            kind: "choice"
                            options: ["Petit", "Moyen", "Grand"]
                            index: Theme.dockScale
                            onChose: i => Theme.setDockScale(i)
                        }
                        SetRow {
                            visible: root.tab === 0
                            label: "Masquer le dock"
                            hint: "Il se retire en bas et revient quand la souris descend"
                            on: Settings.get("dockAutoHide", false)
                            onToggled: Settings.set("dockAutoHide",
                                                    !Settings.get("dockAutoHide", false))
                        }
                        SetRow {
                            visible: root.tab === 0
                            label: "Horloge sur 24 heures"
                            hint: "Sinon, matin et après-midi"
                            on: Ui.clock24
                            onToggled: Ui.clock24 = !Ui.clock24
                        }

                        Text {
                            visible: root.tab === 0
                            text: "Couleur d'accent"
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.dim
                            topPadding: 8
                            bottomPadding: 2
                        }
                        Row {
                            visible: root.tab === 0
                            spacing: 8
                            leftPadding: 4
                            bottomPadding: 6

                            Repeater {
                                model: Theme.accents

                                Rectangle {
                                    id: sw
                                    required property int index
                                    required property var modelData
                                    width: 32
                                    height: 32
                                    radius: 16
                                    color: sw.modelData.a
                                    border.width: Theme.accentIndex === sw.index ? 3 : 0
                                    border.color: Theme.txt

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: Theme.applyAccent(sw.index)
                                    }
                                }
                            }
                        }

                        Text {
                            visible: root.tab === 0
                            text: "Fond d'écran"
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.dim
                            topPadding: 6
                            bottomPadding: 2
                        }
                        Flickable {
                            visible: root.tab === 0
                            width: body.width
                            height: Sys.wallpapers.length > 0 ? 58 : 26
                            contentWidth: wrow.width
                            contentHeight: height
                            clip: true
                            flickableDirection: Flickable.HorizontalFlick
                            boundsBehavior: Flickable.StopAtBounds

                            Row {
                                id: wrow
                                spacing: 6

                                Repeater {
                                    model: Sys.wallpapers

                                    Rectangle {
                                        id: wc
                                        required property string modelData
                                        width: 88
                                        height: 56
                                        radius: 10
                                        clip: true
                                        color: Qt.rgba(1, 1, 1, 0.07)
                                        border.width: wma.containsMouse ? 2 : 0
                                        border.color: Theme.a1

                                        Image {
                                            anchors.fill: parent
                                            source: "file://" + wc.modelData
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                            sourceSize.width: 180
                                        }
                                        MouseArea {
                                            id: wma
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: Sys.setWallpaper(wc.modelData)
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: Sys.wallpapers.length === 0
                                text: "Rien trouvé dans ~/Images"
                                font.family: Theme.font
                                font.pixelSize: 10
                                color: Theme.dim2
                            }
                        }

                        SetRow {
                            visible: root.tab === 1
                            label: "Animations des fenêtres"
                            hint: "Ouverture, fermeture et déplacement animés"
                            on: Sys.winAnimations
                            onToggled: Sys.toggleAnimations()
                        }
                        SetRow {
                            visible: root.tab === 1
                            label: "Assombrir les fenêtres inactives"
                            hint: "Met en avant celle où tu travailles"
                            on: Sys.dimInactive
                            onToggled: Sys.toggleDimInactive()
                        }
                        SetRow {
                            visible: root.tab === 1
                            label: "Espacement"
                            hint: "Écart entre les fenêtres et les bords de l'écran"
                            kind: "choice"
                            options: ["Aucun", "Normal", "Aéré"]
                            index: Sys.gapsLevel
                            onChose: i => Sys.setGaps(i)
                        }
                        SetRow {
                            visible: root.tab === 1
                            label: "Mode Jeu"
                            hint: "Éteint le verre et les effets pendant une partie"
                            on: GameMode.active
                            onToggled: GameMode.toggle()
                        }
                        SetRow {
                            visible: root.tab === 1
                            label: "Mode présentation"
                            hint: "Empêche la veille et met les alertes en sourdine"
                            on: Sys.presenting
                            onToggled: Sys.togglePresenting()
                        }
                        SetRow {
                            visible: root.tab === 1
                            label: "Vue d'ensemble"
                            hint: "Toutes les fenêtres d'un coup d'œil · Super + Tab"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: { Ui.settings = false; Ui.overview = true }
                        }

                        SetRow {
                            visible: root.tab === 2
                            label: "Sortie"
                            hint: Sys.sinkName
                            kind: "action"
                            actionText: "Changer"
                            onTriggered: { Ui.settings = false; Ui.audio = true }
                        }
                        SetRow {
                            visible: root.tab === 2
                            label: "Micro"
                            hint: Sys.micMuted ? "Coupé" : "Actif"
                            on: !Sys.micMuted
                            onToggled: Sys.toggleMic()
                        }
                        SetRow {
                            visible: root.tab === 2
                            label: "Son coupé"
                            hint: "Coupe toute la sortie audio"
                            on: Sys.muted
                            onToggled: Sys.toggleMute()
                        }
                        CcSlider {
                            visible: root.tab === 2
                            width: body.width
                            label: "Volume"
                            glyph: ""
                            value: Sys.volume
                            onMoved: v => Sys.setVolume(v)
                        }

                        SetRow {
                            visible: root.tab === 3
                            label: "Wi-Fi"
                            hint: Sys.wifi
                            kind: "action"
                            actionText: "Réseaux"
                            onTriggered: {
                                Ui.settings = false
                                Ui.networkTab = 0
                                Ui.network = true
                            }
                        }
                        SetRow {
                            visible: root.tab === 3
                            label: "Bluetooth"
                            hint: Sys.btPowered ? (Sys.btDevice.length ? Sys.btDevice
                                                                  : "Activé")
                                           : "Désactivé"
                            kind: "action"
                            actionText: "Appareils"
                            onTriggered: {
                                Ui.settings = false
                                Ui.networkTab = 1
                                Ui.network = true
                            }
                        }
                        SetRow {
                            visible: root.tab === 3
                            label: "Mode avion"
                            hint: "Coupe toutes les radios d'un coup"
                            on: Sys.airplane
                            onToggled: Sys.toggleAirplane()
                        }
                        SetRow {
                            visible: root.tab === 3
                            label: "Débit actuel"
                            kind: "info"
                            value: Sys.netText
                        }

                        SetRow {
                            visible: root.tab === 4
                            label: "Profil d'alimentation"
                            hint: "Arbitre entre autonomie et vitesse"
                            kind: "choice"
                            options: ["Économie", "Équilibré", "Performance"]
                            index: Sys.powerProfile === "power-saver" ? 0
                                 : Sys.powerProfile === "performance" ? 2 : 1
                            onChose: i => Sys.setPowerProfile(
                                ["power-saver", "balanced", "performance"][i])
                        }
                        SetRow {
                            visible: root.tab === 4
                            label: "Économie automatique"
                            hint: "Bascule en économie sous 10 % de batterie"
                            on: Settings.get("batterySaver", true)
                            onToggled: Settings.set("batterySaver",
                                                    !Settings.get("batterySaver", true))
                        }
                        SetRow {
                            visible: root.tab === 4
                            label: "Veille automatique"
                            hint: "Éteint l'écran après quelques minutes d'inactivité"
                            on: Sys.idleOn
                            onToggled: Sys.toggleIdle()
                        }
                        SetRow {
                            visible: root.tab === 4
                            label: "Verrouillage automatique"
                            hint: "Demande le mot de passe après ce délai"
                            kind: "choice"
                            options: ["Jamais", "5 min", "10 min", "15 min"]
                            index: [0, 5, 10, 15].indexOf(Sys.lockAfter) >= 0
                                 ? [0, 5, 10, 15].indexOf(Sys.lockAfter) : 0
                            onChose: i => Settings.set("lockAfter", [0, 5, 10, 15][i])
                        }
                        SetRow {
                            visible: root.tab === 4
                            label: "Batterie"
                            kind: "info"
                            value: Sys.batteryDetail
                        }
                        SetRow {
                            visible: root.tab === 4 && Sys.batHealth > 0
                            label: "Santé de la batterie"
                            hint: "Capacité restante par rapport au neuf"
                            kind: "info"
                            value: Sys.batHealth + " %"
                        }

                        CcSlider {
                            visible: root.tab === 5
                            width: body.width
                            label: "Luminosité"
                            glyph: ""
                            value: Sys.brightness
                            onMoved: v => Sys.setBrightness(v)
                        }
                        SetRow {
                            visible: root.tab === 5
                            label: "Mode nuit"
                            hint: "Réchauffe les couleurs pour fatiguer moins les yeux"
                            on: Sys.nightLight
                            onToggled: Sys.toggleNight()
                        }
                        SetRow {
                            visible: root.tab === 5
                            label: "Mode nuit automatique"
                            hint: "De " + Sys.nightFrom + " h à " + Sys.nightTo + " h"
                            on: Sys.nightAuto
                            onToggled: Settings.set("nightAuto", !Sys.nightAuto)
                        }
                        SetRow {
                            visible: root.tab === 5
                            label: "Capture d'une zone"
                            hint: "Super + Maj + S"
                            kind: "action"
                            actionText: "Capturer"
                            onTriggered: {
                                Ui.settings = false
                                Sys.exec("~/.config/quickshell/aura-shell/"
                                       + "screenshot.sh --zone")
                            }
                        }
                        SetRow {
                            visible: root.tab === 5
                            label: "Capture différée"
                            hint: "Tout l'écran, dans trois secondes"
                            kind: "action"
                            actionText: "Lancer"
                            onTriggered: { Ui.settings = false; Sys.shotAfter(3) }
                        }
                        SetRow {
                            visible: root.tab === 5
                            label: "Enregistrement de l'écran"
                            hint: Sys.recording ? "En cours · " + Sys.recText
                                                : "Vidéo déposée dans ~/Vidéos"
                            on: Sys.recording
                            onToggled: Sys.toggleRecord()
                        }
                        SetRow {
                            visible: root.tab === 5
                            label: "Pipette de couleur"
                            hint: Sys.lastColor.length ? "Dernière : " + Sys.lastColor
                                                       : "Copie le code hexadécimal"
                            kind: "action"
                            actionText: "Prélever"
                            onTriggered: { Ui.settings = false; Sys.pickColor() }
                        }

                        SetRow {
                            visible: root.tab === 6
                            label: "Ne pas déranger"
                            hint: "Les messages sont gardés sans s'afficher"
                            on: Notifs.dnd
                            onToggled: Notifs.toggleDnd()
                        }
                        SetRow {
                            visible: root.tab === 6
                            label: "Historique"
                            hint: Notifs.count + " notification(s) en mémoire"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: { Ui.settings = false; Ui.notifs = true }
                        }
                        SetRow {
                            visible: root.tab === 6
                            label: "Tout effacer"
                            hint: "Vide l'historique"
                            kind: "action"
                            actionText: "Effacer"
                            danger: true
                            onTriggered: Notifs.clearAll()
                        }
                        SetRow {
                            visible: root.tab === 6
                            label: "Service"
                            kind: "info"
                            value: Notifs.serverUp ? "Aura" : "mako (repli)"
                        }

                        SetRow {
                            visible: root.tab === 7
                            label: "Mode léger"
                            hint: "Éteint le grain, les ombres, le halo et la "
                                + "magnification du dock"
                            kind: "choice"
                            options: ["Auto", "Oui", "Non"]
                            index: Theme.litePref === "on" ? 1
                                 : Theme.litePref === "off" ? 2 : 0
                            onChose: i => Theme.setLite(["auto", "on", "off"][i])
                        }
                        SetRow {
                            visible: root.tab === 7
                            label: "Rendu actuel"
                            hint: Theme.weak ? "Machine modeste détectée"
                                             : "Machine confortable"
                            kind: "info"
                            value: Theme.lite ? "Léger" : "Complet"
                        }
                        SetRow {
                            visible: root.tab === 7
                            label: "Cœurs du processeur"
                            kind: "info"
                            value: Theme.cores > 0 ? String(Theme.cores) : "…"
                        }
                        SetRow {
                            visible: root.tab === 7
                            label: "Charge"
                            kind: "info"
                            value: Sys.cpu + " %  ·  " + Sys.ramText
                        }
                        SetRow {
                            visible: root.tab === 7
                            label: "Processus"
                            hint: "Voir et arrêter ce qui occupe la machine"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: { Ui.settings = false; Ui.procs = true }
                        }
                        SetRow {
                            visible: root.tab === 7
                            label: "Redémarrer l'interface"
                            hint: "Recharge le shell sans fermer la session"
                            kind: "action"
                            actionText: "Redémarrer"
                            onTriggered: { Ui.settings = false; Sys.restartShell() }
                        }

                        SetRow {
                            visible: root.tab === 8
                            label: "Temps d'écran aujourd'hui"
                            kind: "info"
                            value: Sys.screenTimeText
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Allumé depuis"
                            kind: "info"
                            value: Sys.uptime
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Disque"
                            kind: "info"
                            value: Sys.diskPct + " %  ·  " + Sys.diskText
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Température"
                            kind: "info"
                            value: Sys.cpuTemp > 0 ? Sys.cpuTemp + " °C" : "—"
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Mises à jour"
                            hint: Sys.updates > 0 ? Sys.updates + " paquet(s) en attente"
                                 : Sys.updates === 0 ? "Tout est à jour"
                                 : "checkupdates n'est pas installé"
                            kind: "action"
                            actionText: "Installer"
                            onTriggered: {
                                Ui.settings = false
                                Sys.exec("foot -e sh -c 'sudo pacman -Syu; read -n1' || "
                                       + "kitty -e sh -c 'sudo pacman -Syu; read -n1'")
                            }
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Presse-papier"
                            hint: "Les quarante dernières copies"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: { Ui.settings = false; Ui.clipboard = true }
                        }
                        Text {
                            visible: root.tab === 8
                            text: "Mes réglages"
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Theme.dim
                            topPadding: 10
                            bottomPadding: 2
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Emplacement"
                            hint: "Hors du dossier du shell : une mise à jour "
                                + "ne peut plus l'effacer"
                            kind: "info"
                            value: "~/.config/aura"
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Sauvegarder mes réglages"
                            hint: "Une copie datée dans ~/Documents"
                            kind: "action"
                            actionText: "Copier"
                            onTriggered: Settings.backup()
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Restaurer la dernière sauvegarde"
                            hint: "Celle prise automatiquement à l'installation"
                            kind: "action"
                            actionText: "Restaurer"
                            onTriggered: Settings.restoreLatest()
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Mes raccourcis personnels"
                            hint: "~/.config/hypr/aura-perso.lua — jamais remplacé "
                                + "par une mise à jour"
                            kind: "action"
                            actionText: "Éditer"
                            onTriggered: {
                                Ui.settings = false
                                Sys.exec("xdg-open ~/.config/hypr/aura-perso.lua || "
                                       + "foot -e nano ~/.config/hypr/aura-perso.lua")
                            }
                        }
                        SetRow {
                            visible: root.tab === 8
                            label: "Tout remettre à zéro"
                            hint: "Thème, épinglages, notes : tout revient par défaut"
                            kind: "action"
                            actionText: "Réinitialiser"
                            danger: true
                            onTriggered: Settings.reset()
                        }

                        SetRow {
                            visible: root.tab === 8
                            label: "Journal du shell"
                            hint: "Les erreurs, sans ouvrir de terminal"
                            kind: "action"
                            actionText: "Voir"
                            onTriggered: { Ui.settings = false; Ui.about = true }
                        }

                        SetRow {
                            visible: root.tab === 9
                            label: "Aura"
                            kind: "info"
                            value: "Version " + Legal.version
                        }
                        SetRow {
                            visible: root.tab === 9
                            label: "Licence"
                            hint: "Logiciel libre : utilisable, modifiable et "
                                + "redistribuable, à condition que les versions "
                                + "modifiées restent libres"
                            kind: "info"
                            value: "GPL-3.0-or-later"
                        }
                        SetRow {
                            visible: root.tab === 9
                            label: "Code source"
                            hint: "Le code complet, tel qu'il tourne sur cette machine"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: Sys.exec(
                                "xdg-open ~/.config/quickshell/aura-shell || "
                                + "thunar ~/.config/quickshell/aura-shell")
                        }
                        SetRow {
                            visible: root.tab === 9
                            label: "Raccourcis clavier"
                            hint: "La liste complète, avec un filtre"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: { Ui.settings = false; Ui.shortcuts = true }
                        }
                        SetRow {
                            visible: root.tab === 9
                            label: "Revoir la visite"
                            hint: "Les gestes de base en six écrans"
                            kind: "action"
                            actionText: "Lancer"
                            onTriggered: { Ui.settings = false; Ui.welcome = true }
                        }
                        SetRow {
                            visible: root.tab === 9
                            label: "Licence et composants tiers"
                            hint: "Licence GPL-3.0 et composants tiers"
                            kind: "action"
                            actionText: "Ouvrir"
                            onTriggered: { Ui.settings = false; Ui.about = true }
                        }
                        SetRow {
                            visible: root.tab === 9
                            label: "Système"
                            kind: "info"
                            value: SysInfo.distro
                        }
                    }
                }
            }
        }
    }

    Item {
        focus: Ui.settings
        Keys.onEscapePressed: Ui.settings = false
    }
}
