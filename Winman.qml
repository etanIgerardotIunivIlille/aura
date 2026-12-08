// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import "."

Singleton {
    id: root

    readonly property var windows:
        Hyprland.toplevels ? Hyprland.toplevels.values : []

    function send(lua) {
        try { Hyprland.dispatch(lua) } catch (e) {  }
    }

    function addressOf(w) {
        if (!w || !w.address) return ""
        const a = String(w.address)
        return a.indexOf("0x") === 0 ? a : "0x" + a
    }

    function act(w, name, extra) {
        const a = root.addressOf(w)
        if (!a.length) return
        root.send('hl.dsp.window.' + name + '({ window = "address:' + a + '"'
                  + (extra ? ', ' + extra : '') + ' })')
    }

    readonly property string activeAddress: {
        const t = Hyprland.activeToplevel
        return t ? root.addressOf(t) : ""
    }

    function isActive(w) {
        const a = root.addressOf(w)
        return a.length > 0 && a === root.activeAddress
    }

    readonly property var activeWindow: {
        const list = root.windows
        for (let i = 0; i < list.length; i++)
            if (root.isActive(list[i]) && !root.isHidden(list[i])) return list[i]
        return null
    }

    function workspaceOf(w) {
        if (w && w.workspace && w.workspace.id !== undefined) return w.workspace.id
        return Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    }

    readonly property int parkFirst: 90
    readonly property int parkLast:  98

    property var stash: ({})

    function isHidden(w) {
        const a = root.addressOf(w)
        return a.length > 0 && root.stash[a] !== undefined
    }

    function freePark() {
        const used = {}
        for (const k in root.stash) used[root.stash[k].park] = true
        for (let n = root.parkFirst; n <= root.parkLast; n++) if (!used[n]) return n
        return root.parkLast
    }

    onWindowsChanged: {
        const live = {}
        const list = root.windows
        for (let i = 0; i < list.length; i++) live[root.addressOf(list[i])] = true

        const s = Object.assign({}, root.stash)
        let changed = false
        for (const k in s) if (!live[k]) { delete s[k]; changed = true }
        if (changed) root.stash = s
    }

    function minimize(w) {
        const a = root.addressOf(w)
        if (!a.length || root.stash[a] !== undefined) return

        const from = root.workspaceOf(w)
        const park = root.freePark()

        const s = Object.assign({}, root.stash)
        s[a] = { from: from, park: park }
        root.stash = s

        root.act(w, "move", "workspace = " + park)
    }

    function restore(w) {
        const a = root.addressOf(w)
        if (!a.length) return

        const rec = root.stash[a]
        const back = rec ? rec.from
                   : (Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1)

        const s = Object.assign({}, root.stash)
        delete s[a]
        root.stash = s

        root.act(w, "move", "workspace = " + back)
        root.act(w, "bring_to_top")
        root.focus(w)
    }

    function waylandOf(w) {
        const a = root.addressOf(w)
        if (!a.length || !ToplevelManager.toplevels) return null
        const list = ToplevelManager.toplevels.values
        for (let i = 0; i < list.length; i++) {
            const t = list[i]
            if (w.title && t.title === w.title) return t
        }
        return null
    }

    function focus(w) {
        const a = root.addressOf(w)
        if (!a.length) return
        const t = root.waylandOf(w)
        if (t) { try { t.activate(); return } catch (e) {} }
        root.send('hl.dsp.focus({ window = "address:' + a + '" })')
    }

    property string lastClick: ""

    function cycle(w) {
        const a = root.addressOf(w)
        if (!a.length) return

        if (root.isHidden(w)) {
            root.restore(w)
            root.lastClick = a
            return
        }
        if (root.isActive(w) || root.lastClick === a) {
            root.minimize(w)
            root.lastClick = ""
            return
        }
        root.focus(w)
        root.lastClick = a
    }

    function close(w)        { root.act(w, "close") }
    function kill(w)         { root.act(w, "kill") }
    function maximize(w)     { root.act(w, "fullscreen") }
    function toggleFloat(w)  { root.act(w, "float") }
    function center(w)       { root.act(w, "center") }
    function pin(w)          { root.act(w, "pin") }
    function bringToTop(w)   { root.act(w, "bring_to_top") }
    function sendTo(w, n)    { root.act(w, "move", "workspace = " + n) }

    function minimizeActive() {
        const w = root.activeWindow
        if (w) root.minimize(w)
    }

    function minimizeOthers(keep) {
        const a = root.addressOf(keep)
        const list = root.windows
        for (let i = 0; i < list.length; i++)
            if (root.addressOf(list[i]) !== a && !root.isHidden(list[i]))
                root.minimize(list[i])
    }

    function closeOthers(keep) {
        const a = root.addressOf(keep)
        const list = root.windows
        for (let i = 0; i < list.length; i++)
            if (root.addressOf(list[i]) !== a) root.close(list[i])
    }

    readonly property bool anyVisible: {
        const list = root.windows
        for (let i = 0; i < list.length; i++) if (!root.isHidden(list[i])) return true
        return false
    }

    function toggleDesktop() {
        const list = root.windows
        if (root.anyVisible) {
            for (let i = 0; i < list.length; i++)
                if (!root.isHidden(list[i])) root.minimize(list[i])
        } else {
            for (let i = 0; i < list.length; i++)
                if (root.isHidden(list[i])) root.restore(list[i])
        }
    }

    function countOn(wsId) {
        let n = 0
        const list = root.windows
        for (let i = 0; i < list.length; i++)
            if (!root.isHidden(list[i]) && root.workspaceOf(list[i]) === wsId) n++
        return n
    }

    readonly property bool anyFullscreen: {
        const list = root.windows
        for (let i = 0; i < list.length; i++) {
            const o = list[i].lastIpcObject
            if (o && o.fullscreen && !root.isHidden(list[i])) return true
        }
        return false
    }

    function isPinned(id) {
        const pins = Settings.get("pins", [])
        return pins.indexOf(id) !== -1
    }

    function togglePin(id) {
        if (!id || id === "Fenêtre") return
        const pins = Settings.get("pins", []).slice()
        const i = pins.indexOf(id)
        if (i === -1) pins.push(id); else pins.splice(i, 1)
        Settings.set("pins", pins)
    }

    property var  menuWin: null
    property real menuX: 0
    property bool menuFromDock: false

    function openMenu(w, x, fromDock) {
        root.menuX = x
        root.menuFromDock = fromDock === true
        root.menuWin = w
    }
    function closeMenu() { root.menuWin = null }

    function titleOf(w) {
        if (!w) return "Fenêtre"
        const t = String(w.title || "")
        return t.length ? t : root.classOf(w)
    }

    function classOf(w) {
        if (!w) return "Fenêtre"
        let c = ""
        if (w.lastIpcObject && w.lastIpcObject.class)
            c = String(w.lastIpcObject.class)
        if (!c.length && w.appId)
            c = String(w.appId)
        if (!c.length && w.wayland && w.wayland.appId)
            c = String(w.wayland.appId)
        if (!c.length && w.lastIpcObject && w.lastIpcObject.initialClass)
            c = String(w.lastIpcObject.initialClass)
        return c.length ? c : "Fenêtre"
    }

    readonly property var nameMap: ({
        "discord": "Discord",
        "vesktop": "Discord",
        "webcord": "Discord",
        "firefox": "Firefox",
        "zen": "Zen",
        "chromium": "Chromium",
        "google-chrome": "Chrome",
        "brave-browser": "Brave",
        "code": "VS Code",
        "code-oss": "VS Code",
        "codium": "VSCodium",
        "steam": "Steam",
        "steam_app": "Jeu Steam",
        "lutris": "Lutris",
        "heroic": "Heroic",
        "vinegar": "Roblox",
        "sober": "Roblox",
        "org.vinegarhq.sober": "Roblox",
        "spotify": "Spotify",
        "thunar": "Fichiers",
        "nautilus": "Fichiers",
        "org.gnome.nautilus": "Fichiers",
        "nemo": "Fichiers",
        "dolphin": "Fichiers",
        "org.kde.dolphin": "Fichiers",
        "foot": "Terminal",
        "kitty": "Terminal",
        "alacritty": "Terminal",
        "org.wezfurlong.wezterm": "Terminal",
        "wezterm": "Terminal",
        "org.gnome.console": "Terminal",
        "pavucontrol": "Son",
        "blueman-manager": "Bluetooth",
        "nm-connection-editor": "Réseau",
        "libreoffice": "LibreOffice",
        "gimp": "GIMP",
        "org.gimp.gimp": "GIMP",
        "obs": "OBS",
        "com.obsproject.studio": "OBS",
        "vlc": "VLC",
        "mpv": "mpv",
        "wine": "Wine",
        "explorer.exe": "Wine",
        "winecfg.exe": "Configuration Wine",
        "qbittorrent": "qBittorrent",
        "org.telegram.desktop": "Telegram",
        "signal": "Signal",
        "xdg-desktop-portal-gtk": "Système"
    })

    function prettyName(w) {
        const id = root.classOf(w)
        if (id === "Fenêtre") return "Fenêtre"
        const low = id.toLowerCase()
        if (root.nameMap[low]) return root.nameMap[low]
        if (low.indexOf("steam_app") === 0) return "Jeu Steam"
        let e = null
        try { e = DesktopEntries.byId(id) } catch (err) { e = null }
        if (!e) { try { e = DesktopEntries.byId(low) } catch (err) { e = null } }
        if (e && e.name && String(e.name).length) return String(e.name)

        let s = id
        const dot = s.lastIndexOf(".")
        if (dot > 0 && dot < s.length - 1 && s.indexOf(".") !== dot) s = s.slice(dot + 1)
        s = s.replace(/\.(exe|desktop)$/i, "").replace(/[-_]+/g, " ").trim()
        if (!s.length) return id
        return s.charAt(0).toUpperCase() + s.slice(1)
    }

    function initialOf(w) {
        const n = root.prettyName(w)
        return n.length ? n.charAt(0).toUpperCase() : "?"
    }

    function iconFor(w) {
        const id = root.classOf(w)
        if (id === "Fenêtre") return ""
        const low = id.toLowerCase()
        let e = null
        try { e = DesktopEntries.byId(id) } catch (err) { e = null }
        if (!e) { try { e = DesktopEntries.byId(low) } catch (err) { e = null } }
        if (!e) {
            try {
                const all = DesktopEntries.applications.values
                for (let i = 0; i < all.length; i++) {
                    const a = all[i]
                    const an = String(a.name || "").toLowerCase()
                    if (an === low || an.replace(/ /g, "") === low) { e = a; break }
                }
            } catch (err) { e = null }
        }
        const p = Quickshell.iconPath(e ? e.icon : low, true)
        if (p && String(p).length) return p
        return Quickshell.iconPath(low, true) || ""
    }

    function hc(args) { Sys.exec("hyprctl " + args) }

    property var alphas: ({})

    function opacityOf(w) {
        const a = root.addressOf(w)
        return (a.length && root.alphas[a] !== undefined) ? root.alphas[a] : 1
    }

    function setOpacity(w, v) {
        const a = root.addressOf(w)
        if (!a.length) return
        const val = Math.max(0.3, Math.min(1, v))
        const t = val.toFixed(2)
        root.hc("setprop address:" + a + " alpha " + t + " lock")
        root.hc("setprop address:" + a + " alphainactive " + t + " lock")
        const st = Object.assign({}, root.alphas)
        st[a] = val
        root.alphas = st
    }

    function nudgeOpacity(w, d) { root.setOpacity(w, root.opacityOf(w) + d) }
    function resetOpacity(w) {
        const a = root.addressOf(w)
        if (!a.length) return
        root.hc("setprop address:" + a + " alpha 1 lock")
        root.hc("setprop address:" + a + " alphainactive 1 lock")
        const st = Object.assign({}, root.alphas)
        delete st[a]
        root.alphas = st
    }

    function isTop(w) {
        return !!(w && w.lastIpcObject && w.lastIpcObject.pinned === true)
    }

    function toggleTop(w) {
        const a = root.addressOf(w)
        if (!a.length) return
        if (root.isTop(w)) {
            root.hc("dispatch pin address:" + a)
        } else {
            root.hc("dispatch setfloating address:" + a)
            root.hc("dispatch pin address:" + a)
            root.hc("dispatch bringactivetotop")
        }
    }

    function grow(dx, dy)  { root.hc("dispatch resizeactive " + dx + " " + dy) }
    function shift(dx, dy) { root.hc("dispatch moveactive " + dx + " " + dy) }
}
