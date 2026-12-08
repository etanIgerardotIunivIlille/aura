// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string dir:  "$HOME/.config/aura"
    readonly property string file: "$HOME/.config/aura/settings.json"
    readonly property string old:  "$HOME/.config/quickshell/aura-shell/settings.json"

    property var data: ({})
    property bool loaded: false

    Process {
        id: readProc
        running: true
        command: ["sh", "-c",

            "mkdir -p " + root.dir + "; "
            + "[ ! -f " + root.file + " ] && [ -f " + root.old + " ] && "
            + "cp " + root.old + " " + root.file + "; "
            + "cat " + root.file + " 2>/dev/null"]
        stdout: StdioCollector {
            id: readOut
            onStreamFinished: {
                const t = readOut.text.trim()
                if (t.length) {
                    try { root.data = JSON.parse(t) } catch (e) { root.data = ({}) }
                }
                root.loaded = true
                root.applied()
            }
        }
    }

    signal applied()

    Process { id: writeProc }

    function save() {
        const json = JSON.stringify(root.data)
        writeProc.command = ["sh", "-c",
            "mkdir -p " + root.dir + " && printf '%s' "
            + JSON.stringify(json) + " > " + root.file]
        writeProc.running = true
    }

    function get(key, fallback) {
        return root.data[key] !== undefined ? root.data[key] : fallback
    }

    function set(key, value) {
        const d = Object.assign({}, root.data)
        d[key] = value
        root.data = d
        root.save()
    }

    Process { id: tool }

    function run(cmd) {
        tool.command = ["sh", "-c", cmd]
        tool.running = true
    }

    function backup() {
        root.run("mkdir -p ~/Documents && cp " + root.file
               + " ~/Documents/aura-reglages-$(date +%Y%m%d-%H%M%S).json && "
               + "notify-send 'Aura' 'Réglages copiés dans Documents'")
    }

    function restoreLatest() {
        root.run("last=$(ls -1t " + root.dir + "/settings.json.bak-* 2>/dev/null "
               + "| head -1); if [ -n \"$last\" ]; then cp \"$last\" "
               + root.file + " && notify-send 'Aura' 'Réglages restaurés — "
               + "redémarre l\\'interface'; else notify-send 'Aura' "
               + "'Aucune sauvegarde trouvée'; fi")
    }

    function reset() {
        root.data = ({})
        root.save()
        root.applied()
    }

    function reload() { readProc.running = true }
}
