// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import "."

PanelWindow {
    id: root

    property bool shown: false
    function toggle() {
        shown = !shown
        if (shown) { query.text = ""; query.forceActiveFocus() }
    }
    function dismiss() { shown = false }

    visible: shown
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.05, 0.055, 0.08, 0.40)
        TapHandler { onTapped: root.dismiss() }
    }

    readonly property var allApps: {
        const out = []
        const list = DesktopEntries.applications.values
        for (let i = 0; i < list.length; i++) {
            const e = list[i]
            if (!e.noDisplay) out.push(e)
        }
        return out.sort((a, b) => a.name.localeCompare(b.name))
    }

    readonly property string q: query.text.trim().toLowerCase()

    readonly property var actions: [
        { name: "Verrouiller l'écran", icon: "system-lock-screen",
          keys: "verrouiller lock ecran",
          execute: function () { Sys.exec("hyprlock") } },
        { name: "Mettre en veille", icon: "system-suspend",
          keys: "veille suspend dormir",
          execute: function () { Sys.exec("systemctl suspend") } },
        { name: "Redémarrer", icon: "system-reboot",
          keys: "redemarrer reboot relancer",
          execute: function () { Sys.exec("systemctl reboot") } },
        { name: "Éteindre", icon: "system-shutdown",
          keys: "eteindre arreter poweroff shutdown",
          execute: function () { Sys.exec("systemctl poweroff") } },
        { name: "Fermer la session", icon: "system-log-out",
          keys: "deconnexion logout session quitter",
          execute: function () { Sys.exec("hyprctl dispatch exit") } },
        { name: "Appareils Bluetooth", icon: "bluetooth",
          keys: "bluetooth appareil casque manette",
          execute: function () { Ui.networkTab = 1; Ui.network = true } },
        { name: "Réseaux Wi-Fi", icon: "network-wireless",
          keys: "wifi reseau connexion internet",
          execute: function () { Ui.networkTab = 0; Ui.network = true } },
        { name: "Mode Jeu", icon: "applications-games",
          keys: "jeu game performance",
          execute: function () { GameMode.toggle() } },
        { name: "Licence et composants tiers", icon: "help-about",
          keys: "licence legal copyright a propos about",
          execute: function () { Ui.about = true } },
        { name: "Relancer Aura", icon: "view-refresh",
          keys: "relancer restart aura shell",
          execute: function () {
              Sys.exec("$HOME/.config/quickshell/aura-shell/start.sh --restart")
          } }
    ]

    readonly property var matchedActions: {
        if (root.q.length < 2) return []
        const out = []
        for (let i = 0; i < root.actions.length; i++) {
            const a = root.actions[i]
            if (a.name.toLowerCase().indexOf(root.q) !== -1
             || a.keys.indexOf(root.q) !== -1) out.push(a)
        }
        return out
    }

    readonly property var ranked: {
        const uses = Settings.get("uses", {})
        const list = root.allApps.slice()
        list.sort(function (a, b) {
            const ua = uses[String(a.id || a.name)] || 0
            const ub = uses[String(b.id || b.name)] || 0
            if (ua !== ub) return ub - ua
            return String(a.name).localeCompare(String(b.name))
        })
        return list
    }

    function launch(entry) {
        if (!entry) return
        const key = String(entry.id || entry.name || "")
        if (key.length && entry.execute) {
            const uses = Object.assign({}, Settings.get("uses", {}))
            uses[key] = (uses[key] || 0) + 1
            Settings.set("uses", uses)
        }
        try { entry.execute() } catch (e) {}
    }

    readonly property var filtered: {
        if (root.q.length === 0) return root.ranked
        const out = []
        for (let i = 0; i < root.allApps.length; i++) {
            const e = root.allApps[i]
            const n = e.name.toLowerCase()
            const c = (e.comment || "").toLowerCase()
            if (n.indexOf(root.q) !== -1 || c.indexOf(root.q) !== -1) out.push(e)
        }

        return out.concat(root.matchedActions)
    }

    readonly property var units: ({
        km: { base: 1000, fam: "d" },      m:  { base: 1, fam: "d" },
        cm: { base: 0.01, fam: "d" },      mm: { base: 0.001, fam: "d" },
        mi: { base: 1609.344, fam: "d" },  mile: { base: 1609.344, fam: "d" },
        miles: { base: 1609.344, fam: "d" },
        ft:  { base: 0.3048, fam: "d" },   pied: { base: 0.3048, fam: "d" },
        in:  { base: 0.0254, fam: "d" },   pouce: { base: 0.0254, fam: "d" },
        kg: { base: 1, fam: "p" },         g:  { base: 0.001, fam: "p" },
        mg: { base: 0.000001, fam: "p" },  t:  { base: 1000, fam: "p" },
        lb: { base: 0.45359237, fam: "p" }, livre: { base: 0.45359237, fam: "p" },
        oz: { base: 0.028349523, fam: "p" },
        l:  { base: 1, fam: "v" },         ml: { base: 0.001, fam: "v" },
        cl: { base: 0.01, fam: "v" },      gal: { base: 3.785411784, fam: "v" },
        s:  { base: 1, fam: "t" },         min: { base: 60, fam: "t" },
        h:  { base: 3600, fam: "t" },      j:  { base: 86400, fam: "t" },
        jour: { base: 86400, fam: "t" },   jours: { base: 86400, fam: "t" },
        mo: { base: 1, fam: "o" },         ko: { base: 1024, fam: "o" },
        go: { base: 1048576, fam: "o" },   to: { base: 1073741824, fam: "o" }
    })

    function fmtNum(v) {
        if (!isFinite(v)) return ""
        const a = Math.abs(v)
        const d = a >= 100 ? 2 : a >= 1 ? 3 : 5
        return String(parseFloat(v.toFixed(d)))
    }

    readonly property string convResult: {
        const t = query.text.trim().toLowerCase().replace(/,/g, ".")
        const m = t.match(/^(-?[0-9.]+)\s*([a-zç°]+)\s*(?:en|to|->|vers)\s*([a-zç°]+)$/)
        if (!m) return ""
        const n = parseFloat(m[1])
        if (isNaN(n)) return ""
        let from = m[2], to = m[3]

        const temp = { c: 1, "°c": 1, celsius: 1, f: 2, "°f": 2, fahrenheit: 2,
                       k: 3, kelvin: 3 }
        if (temp[from] && temp[to]) {
            let c = temp[from] === 1 ? n
                  : temp[from] === 2 ? (n - 32) * 5 / 9
                  : n - 273.15
            const out = temp[to] === 1 ? c
                      : temp[to] === 2 ? c * 9 / 5 + 32
                      : c + 273.15
            return root.fmtNum(out) + " " + to.replace("°", "").toUpperCase()
        }

        const a = root.units[from], b = root.units[to]
        if (!a || !b || a.fam !== b.fam) return ""
        return root.fmtNum(n * a.base / b.base) + " " + to
    }

    readonly property string answer:
        root.convResult.length > 0 ? root.convResult : root.mathResult

    readonly property string mathResult: {
        const t = query.text.trim()
        if (!/^[-+*/().,\d\s]+$/.test(t) || !/\d/.test(t) || !/[-+*/]/.test(t)) return ""
        try {
            const v = Function('"use strict";return(' + t.replace(/,/g, ".") + ")")()
            return (typeof v === "number" && isFinite(v)) ? String(v) : ""
        } catch (e) { return "" }
    }

    Glass {
        id: box
        anchors.centerIn: parent
        width: Math.min(700, parent.width - 60)
        height: Math.min(520, parent.height - 140)
        solid: true
        rad: Theme.radius

        scale: root.shown ? 1 : 0.93
        opacity: root.shown ? 1 : 0
        Behavior on scale {
            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop; epsilon: 0.003 }
        }
        Behavior on opacity { NumberAnimation { duration: Theme.durFade } }

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            Glass {
                width: parent.width
                height: 46
                rad: 15
                tint: 0.10
                shadow: false

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 11

                    Text {
                        text: ""
                        font.family: Theme.mono; font.pixelSize: 14
                        color: Theme.dim
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    TextField {
                        id: query
                        width: parent.width - 40
                        anchors.verticalCenter: parent.verticalCenter
                        background: null
                        color: Theme.txt
                        font.family: Theme.font
                        font.pixelSize: 15
                        placeholderText: "Applications · calcul · conversion · ?web · >commande"
                        placeholderTextColor: Theme.dim

                        Keys.onEscapePressed: root.dismiss()
                        Keys.onReturnPressed: root.launchFirst()
                        Keys.onDownPressed: list.currentIndex = Math.min(list.currentIndex + 1, list.count - 1)
                        Keys.onUpPressed: list.currentIndex = Math.max(list.currentIndex - 1, 0)
                    }
                }
            }

            Glass {
                visible: root.answer.length > 0
                width: parent.width
                height: visible ? 50 : 0
                rad: 14
                tint: 0.10
                shadow: false

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    spacing: 12
                    Text {
                        text: "="
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 18; color: Theme.a1
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            text: root.answer
                            font.family: Theme.font; font.pixelSize: 15; font.bold: true
                            color: Theme.txt
                        }
                        Text {
                            text: "Entrée pour copier"
                            font.family: Theme.font; font.pixelSize: 10; color: Theme.dim
                        }
                    }
                }
                TapHandler { onTapped: root.copyResult() }
            }

            GridView {
                id: list
                width: parent.width
                height: parent.height - 46 - 14 - (root.answer.length ? 64 : 0)
                cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 96)))
                cellHeight: 96
                clip: true
                model: root.filtered
                currentIndex: 0

                delegate: Item {
                    id: appCell
                    required property var modelData
                    required property int index
                    width: list.cellWidth
                    height: list.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 3
                        radius: 15
                        color: (gHov.hovered || list.currentIndex === appCell.index)
                               ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }

                        opacity: root.shown ? 1 : 0
                        y: root.shown ? 0 : 14
                        scale: gTap.pressed ? 0.90 : 1
                        Behavior on opacity {
                            NumberAnimation { duration: 220
                                              easing.type: Easing.OutCubic }
                        }
                        Behavior on y {
                            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
                        }
                        Behavior on scale {
                            SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 8

                            IconImage {
                                anchors.horizontalCenter: parent.horizontalCenter
                                implicitSize: 44
                                source: Quickshell.iconPath(appCell.modelData.icon,
                                                            "application-x-executable")
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: list.cellWidth - 14
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                maximumLineCount: 2
                                wrapMode: Text.WordWrap
                                text: appCell.modelData.name
                                font.family: Theme.font; font.pixelSize: 10
                                color: Theme.dim
                            }
                        }

                        HoverHandler { id: gHov }
                        TapHandler {
                            id: gTap
                            onTapped: { root.launch(appCell.modelData); root.dismiss() }
                        }
                    }
                }
            }
        }
    }

    function launchFirst() {
        if (root.answer.length > 0) { root.copyResult(); return }
        const app = root.filtered[Math.max(0, list.currentIndex)] || root.filtered[0]
        if (app) { root.launch(app); root.dismiss(); return }

        const raw = query.text.trim()
        if (!raw.length) return

        if (raw.charAt(0) === "?") {
            const query = encodeURIComponent(raw.slice(1).trim())
            Sys.exec("xdg-open " + JSON.stringify("https://duckduckgo.com/?q=" + query))
        } else if (raw.charAt(0) === "/" || raw.indexOf("~/") === 0) {
            Sys.exec("xdg-open " + JSON.stringify(raw))
        } else {
            Sys.exec(raw)
        }
        root.dismiss()
    }

    function copyResult() {
        Sys.exec("printf '%s' " + JSON.stringify(root.answer) + " | wl-copy")
        root.dismiss()
    }
}
