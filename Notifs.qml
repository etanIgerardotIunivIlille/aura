// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import "."

Singleton {
    id: root

    property var items: []

    property var live: []
    property int seq: 0

    readonly property bool dnd: Settings.get("dnd", false)
    readonly property int count: root.items.length

    function toggleDnd() { Settings.set("dnd", !root.dnd) }

    property bool serverUp: false

    Loader {
        source: "NotifServer.qml"
        asynchronous: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Aura : serveur de notifications indisponible")
    }

    function push(n, urgency) {
        root.seq += 1

        let img = ""
        try { if (n.image && String(n.image).length) img = String(n.image) } catch (e) {}
        let ico = ""
        try { if (n.appIcon && String(n.appIcon).length) ico = String(n.appIcon) } catch (e) {}

        const acts = []
        try {
            const a = n.actions || []
            for (let i = 0; i < a.length; i++)
                acts.push({ text: String(a[i].text || ""), ref: a[i] })
        } catch (e) {}

        const u = (urgency === undefined) ? 1 : urgency
        const entry = {
            key: root.seq,
            app: String(n.appName || "Système"),
            summary: String(n.summary || ""),
            body: String(n.body || ""),
            icon: ico,
            image: img,
            urgency: u,
            time: Qt.formatDateTime(new Date(), "HH:mm"),
            stamp: Date.now(),
            actions: acts,
            ref: n
        }

        const h = root.items.slice()
        h.unshift(entry)
        root.items = h.slice(0, 50)

        if (root.dnd && u < 2) return

        const l = root.live.slice()
        l.unshift(entry)
        root.live = l.slice(0, 4)
    }

    function expire(key) {
        root.live = root.live.filter(x => x.key !== key)
    }

    function dismiss(key) {
        const e = root.items.filter(x => x.key === key)[0]
        if (e) { try { e.ref.dismiss() } catch (err) {} }
        root.expire(key)
        root.items = root.items.filter(x => x.key !== key)
    }

    function invoke(key, idx) {
        const e = root.items.filter(x => x.key === key)[0]
        if (!e || !e.actions[idx]) return
        try { e.actions[idx].ref.invoke() } catch (err) {}
        root.expire(key)
    }

    function clearAll() {
        for (let i = 0; i < root.items.length; i++) {
            try { root.items[i].ref.dismiss() } catch (e) {}
        }
        root.items = []
        root.live = []
    }

    function clearLive() { root.live = [] }

    function say(summary, body) {
        Sys.exec("notify-send " + JSON.stringify(summary)
                 + " " + JSON.stringify(body || ""))
    }
}
