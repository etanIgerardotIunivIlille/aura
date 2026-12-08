// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    property var pinned: [
        ["foot", "kitty", "Alacritty", "alacritty", "org.wezfurlong.wezterm", "xterm"],
        ["org.gnome.Nautilus", "thunar", "Thunar", "nemo", "org.kde.dolphin", "pcmanfm-qt"],
        ["firefox", "zen", "chromium", "google-chrome", "brave-browser", "librewolf"],
        ["code", "codium", "code-oss", "org.gnome.TextEditor", "org.kde.kate", "gedit"],
        ["steam", "net.lutris.Lutris", "com.heroicgameslauncher.hgl"]
    ]

    signal launcherRequested()

    readonly property int cell: Theme.dockCell
    readonly property int iconSize: Theme.dockIcon
    readonly property real amp: Theme.flat ? 0 : 0.36
    readonly property real sigma: 42

    property real mx: -9999

    visible: !Winman.anyFullscreen

    readonly property bool autoHide: Settings.get("dockAutoHide", false)
    property bool peeking: false
    readonly property bool tucked: root.autoHide && !root.peeking && !dockHov.hovered

    property real slide: root.tucked ? -(Theme.dockHeight - 3) : 7
    Behavior on slide {
        NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
    }

    anchors { bottom: true }
    margins { bottom: Math.round(root.slide) }
    implicitHeight: Theme.dockHeight
    implicitWidth: row.width + 14
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "quickshell:dock"

    HoverHandler {
        id: dockHov
        onHoveredChanged: if (hovered) root.peeking = true
                          else peekOff.restart()
    }
    Timer { id: peekOff; interval: 700; onTriggered: root.peeking = false }

    readonly property var entries: {
        const out = []
        for (let i = 0; i < root.pinned.length; i++) {
            const group = root.pinned[i]
            for (let j = 0; j < group.length; j++) {
                let e = null
                try { e = DesktopEntries.byId(group[j]) } catch (err) { e = null }
                if (e) { out.push(e); break }
            }
        }

        const extra = Settings.get("pins", [])
        for (let k = 0; k < extra.length; k++) {
            let e = null
            try { e = DesktopEntries.byId(extra[k]) } catch (err) { e = null }
            if (!e) { try { e = DesktopEntries.byId(extra[k].toLowerCase()) } catch (err) { e = null } }
            if (e) out.push(e)
        }
        return out
    }

    readonly property var wins: Winman.windows

    function isRunning(entry) {
        if (!entry) return false
        const tls = ToplevelManager.toplevels.values
        const id = String(entry.id || entry.name || "").toLowerCase()
        if (!id.length) return false
        for (let i = 0; i < tls.length; i++) {
            const a = String(tls[i].appId || "").toLowerCase()
            if (a.length && (id.indexOf(a) !== -1 || a.indexOf(id.split(".").pop()) !== -1))
                return true
        }
        return false
    }

    function bell(d) {
        const x = d / root.sigma
        return Math.exp(-x * x)
    }

    Glass {
        anchors.fill: parent
        anchors.bottomMargin: 0
        rad: 15

        Row {
            id: row
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 5
            spacing: 0

            Item {
                id: launchSlot
                width: root.cell
                height: 34

                readonly property real centre: x + width / 2 + row.x
                readonly property real dist: root.mx < -9000 ? 9999 : root.mx - centre
                readonly property real b: root.bell(launchSlot.dist)

                Rectangle {
                    width: root.iconSize
                    height: root.iconSize
                    radius: 10
                    anchors.bottom: parent.bottom
                    x: (launchSlot.width - width) / 2
                       - launchSlot.dist / root.sigma * launchSlot.b * 13
                    y: -launchSlot.b * 15
                    scale: (1 + root.amp * launchSlot.b) * (ltap.pressed ? 0.88 : 1)
                    transformOrigin: Item.Bottom

                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.a1 }
                        GradientStop { position: 1; color: Theme.a2 }
                    }

                    Behavior on scale {
                        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop
                                          epsilon: 0.002 }
                    }
                    Behavior on y {
                        SpringAnimation { spring: Theme.springPop; damping: Theme.dampPop }
                    }
                    Behavior on x {
                        SpringAnimation { spring: Theme.springGlide; damping: Theme.dampGlide }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "⊞"
                        font.pixelSize: 15
                        color: "white"
                    }
                }

                TapHandler { id: ltap; onTapped: root.launcherRequested() }
            }

            DockSep {}

            Repeater {
                model: root.entries

                DockSlot {
                    id: pinSlot
                    required property var modelData
                    cursorX: root.mx
                    rowX: row.x
                    source: Quickshell.iconPath(pinSlot.modelData.icon,
                                                "application-x-executable")
                    label: pinSlot.modelData.name
                    initial: String(pinSlot.modelData.name || "?").charAt(0).toUpperCase()
                    dotted: root.isRunning(pinSlot.modelData)
                    onMenuRequested: x => Ui.openDockMenu(pinSlot.modelData, x)
                    onActivated: pinSlot.modelData.execute()
                    onMaximizeRequested: pinSlot.modelData.execute()
                }
            }

            DockSep { visible: root.wins.length > 0 }

            Repeater {
                model: root.wins

                DockSlot {
                    id: winSlot
                    required property var modelData
                    cursorX: root.mx
                    rowX: row.x
                    source: Winman.iconFor(winSlot.modelData)
                    label: Winman.prettyName(winSlot.modelData)
                           + " — " + Winman.titleOf(winSlot.modelData)
                    initial: Winman.initialOf(winSlot.modelData)
                    dotted: true
                    dim: Winman.isHidden(winSlot.modelData)
                    highlighted: Winman.isActive(winSlot.modelData)
                               && !Winman.isHidden(winSlot.modelData)
                    controls: true
                    onActivated: Winman.cycle(winSlot.modelData)
                    onMinimized: Winman.isHidden(winSlot.modelData)
                               ? Winman.restore(winSlot.modelData)
                               : Winman.minimize(winSlot.modelData)
                    onClosed: Winman.close(winSlot.modelData)
                    onMaximizeRequested: Winman.maximize(winSlot.modelData)
                    onMenuRequested: x => Winman.openMenu(winSlot.modelData, x, true)
                }
            }
        }
    }

    WheelHandler {
        onWheel: event => {
            const cur = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
            const n = Math.max(1, Math.min(5, cur + (event.angleDelta.y > 0 ? -1 : 1)))
            if (n !== cur) Hyprland.dispatch("hl.dsp.focus({ workspace = " + n + " })")
        }
    }

    HoverHandler {
        id: dockHover

        onPointChanged: {
            if (Theme.lite) return
            const v = Math.round(dockHover.point.position.x)
            if (v !== root.mx) root.mx = v
        }
    }
    Connections {
        target: dockHover
        function onHoveredChanged() {
            if (!dockHover.hovered) root.mx = -9999
        }
    }
}
