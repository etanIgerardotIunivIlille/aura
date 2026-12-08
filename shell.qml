// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import "." as Aura

ShellRoot {
    id: shell

    Aura.Bar {
        onToggleLauncher: launcher.toggle()
        onToggleControlCenter: control.toggle()
    }

    Aura.Dock {
        id: dock
        onLauncherRequested: launcher.toggle()
    }

    Aura.Launcher { id: launcher }

    Aura.ControlCenter { id: control }

    Aura.FpsOverlay {}

    Aura.Osd {}

    Aura.WinMenu {}

    Aura.CalendarPop {}

    Aura.AboutPanel {}

    Aura.Shortcuts {}

    Aura.Overview {}

    Aura.NetPanel {}

    Aura.ClipPanel {}

    Aura.PowerMenu {}

    Aura.NotesPanel {}

    Aura.ProcPanel {}

    Aura.EmojiPanel {}

    Aura.WeatherPanel {}

    Aura.NotifPopups {}
    Aura.NotifCenter {}

    Aura.AudioPanel {}

    Aura.DockMenu {}

    Aura.Welcome {}

    Aura.SettingsApp {}

    Connections {
        target: Settings
        function onApplied() {
            if (!Settings.get("seenWelcome", false)) welcomeDelay.start()
        }
    }
    Timer {
        id: welcomeDelay
        interval: 1200
        onTriggered: Ui.welcome = true
    }

    GlobalShortcut {
        appid: "aura"; name: "launcher"
        description: "Ouvrir le lanceur Aura"
        onPressed: launcher.toggle()
    }
    GlobalShortcut {
        appid: "aura"; name: "control"
        description: "Centre de contrôle"
        onPressed: control.toggle()
    }
    GlobalShortcut {
        appid: "aura"; name: "minimize"
        description: "Réduire la fenêtre active"
        onPressed: Winman.minimizeActive()
    }
    GlobalShortcut {
        appid: "aura"; name: "desktop"
        description: "Afficher le bureau"
        onPressed: Winman.toggleDesktop()
    }
    GlobalShortcut {
        appid: "aura"; name: "clipboard"
        description: "Historique du presse-papier"
        onPressed: Ui.clipboard = !Ui.clipboard
    }
    GlobalShortcut {
        appid: "aura"; name: "network"
        description: "Réseaux et appareils"
        onPressed: Ui.network = !Ui.network
    }
    GlobalShortcut {
        appid: "aura"; name: "overview"
        description: "Vue d'ensemble des fenêtres"
        onPressed: Ui.overview = !Ui.overview
    }
    GlobalShortcut {
        appid: "aura"; name: "keys"
        description: "Aide-mémoire des raccourcis"
        onPressed: Ui.shortcuts = !Ui.shortcuts
    }
    GlobalShortcut {
        appid: "aura"; name: "night"
        description: "Mode nuit"
        onPressed: Sys.toggleNight()
    }
    GlobalShortcut {
        appid: "aura"; name: "mic"
        description: "Couper le micro"
        onPressed: Sys.toggleMic()
    }
    GlobalShortcut {
        appid: "aura"; name: "settings"
        description: "Paramètres"
        onPressed: Ui.settings = !Ui.settings
    }
    GlobalShortcut {
        appid: "aura"; name: "delayshot"
        description: "Capture dans trois secondes"
        onPressed: Sys.shotAfter(3)
    }
    GlobalShortcut {
        appid: "aura"; name: "lite"
        description: "Basculer le mode léger"
        onPressed: Theme.setLite(Theme.lite ? "off" : "on")
    }
    GlobalShortcut {
        appid: "aura"; name: "notifs"
        description: "Centre de notifications"
        onPressed: Ui.notifs = !Ui.notifs
    }
    GlobalShortcut {
        appid: "aura"; name: "dnd"
        description: "Ne pas déranger"
        onPressed: Notifs.toggleDnd()
    }
    GlobalShortcut {
        appid: "aura"; name: "audio"
        description: "Son et appareils"
        onPressed: Ui.audio = !Ui.audio
    }
    GlobalShortcut {
        appid: "aura"; name: "snapleft"
        description: "Accrocher à gauche"
        onPressed: Sys.snap("left")
    }
    GlobalShortcut {
        appid: "aura"; name: "snapright"
        description: "Accrocher à droite"
        onPressed: Sys.snap("right")
    }
    GlobalShortcut {
        appid: "aura"; name: "snaptop"
        description: "Accrocher en haut"
        onPressed: Sys.snap("top")
    }
    GlobalShortcut {
        appid: "aura"; name: "snapbottom"
        description: "Accrocher en bas"
        onPressed: Sys.snap("bottom")
    }
    GlobalShortcut {
        appid: "aura"; name: "power"
        description: "Menu d'alimentation"
        onPressed: Ui.power = !Ui.power
    }
    GlobalShortcut {
        appid: "aura"; name: "notes"
        description: "Notes rapides"
        onPressed: Ui.notes = !Ui.notes
    }
    GlobalShortcut {
        appid: "aura"; name: "procs"
        description: "Moniteur de processus"
        onPressed: Ui.procs = !Ui.procs
    }
    GlobalShortcut {
        appid: "aura"; name: "emoji"
        description: "Sélecteur d'emoji"
        onPressed: Ui.emoji = !Ui.emoji
    }
    GlobalShortcut {
        appid: "aura"; name: "weather"
        description: "Prévision météo"
        onPressed: Ui.weather = !Ui.weather
    }
    GlobalShortcut {
        appid: "aura"; name: "record"
        description: "Enregistrement de l'écran"
        onPressed: Sys.toggleRecord()
    }
    GlobalShortcut {
        appid: "aura"; name: "colorpick"
        description: "Pipette de couleur"
        onPressed: Sys.pickColor()
    }
    GlobalShortcut {
        appid: "aura"; name: "opacityup"
        description: "Rendre la fenêtre plus opaque"
        onPressed: Winman.nudgeOpacity(Winman.activeWindow, 0.05)
    }
    GlobalShortcut {
        appid: "aura"; name: "opacitydown"
        description: "Rendre la fenêtre plus transparente"
        onPressed: Winman.nudgeOpacity(Winman.activeWindow, -0.05)
    }
    GlobalShortcut {
        appid: "aura"; name: "ontop"
        description: "Garder la fenêtre au-dessus"
        onPressed: Winman.toggleTop(Winman.activeWindow)
    }
    GlobalShortcut {
        appid: "aura"; name: "present"
        description: "Mode présentation"
        onPressed: Sys.togglePresenting()
    }
    GlobalShortcut {
        appid: "aura"; name: "lock"
        description: "Verrouiller la session"
        onPressed: Sys.lockSession()
    }
    GlobalShortcut {
        appid: "aura"; name: "game"
        description: "Basculer le mode Jeu"
        onPressed: GameMode.toggle()
    }

    IpcHandler {
        target: "aura"
        function menu(): void { launcher.toggle() }
        function panel(): void { control.toggle() }
        function game(): void { GameMode.toggle() }
        function minimize(): void { Winman.minimizeActive() }
        function desktop(): void { Winman.toggleDesktop() }
        function volume(v: int): void { Sys.setVolume(v) }
        function brightness(v: int): void { Sys.setBrightness(v) }
        function power(): void { Ui.power = !Ui.power }
        function notes(): void { Ui.notes = !Ui.notes }
        function procs(): void { Ui.procs = !Ui.procs }
        function emoji(): void { Ui.emoji = !Ui.emoji }
        function weather(): void { Ui.weather = !Ui.weather }
        function record(): void { Sys.toggleRecord() }
        function present(): void { Sys.togglePresenting() }
        function lock(): void { Sys.lockSession() }
        function restart(): void { Sys.restartShell() }
        function notifs(): void { Ui.notifs = !Ui.notifs }
        function dnd(): void { Notifs.toggleDnd() }
        function audio(): void { Ui.audio = !Ui.audio }
        function snap(where: string): void { Sys.snap(where) }
        function delayshot(): void { Sys.shotAfter(3) }
        function lite(): void { Theme.setLite(Theme.lite ? "off" : "on") }
        function settings(): void { Ui.settings = !Ui.settings }
    }
}
