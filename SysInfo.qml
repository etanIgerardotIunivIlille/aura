// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string distro: "Linux"
    property string kernel: "—"
    property string cpu: "—"
    property string ram: "—"
    property string gpu: "—"
    property string compositor: "Hyprland"
    property string shellVersion: "—"
    property string session: "Wayland"

    FileView {
        id: osFile
        path: "/etc/os-release"
        onLoaded: {
            const m = osFile.text().match(/PRETTY_NAME="([^"]+)"/)
            if (m) root.distro = m[1]
        }
    }

    FileView {
        id: cpuFile
        path: "/proc/cpuinfo"
        onLoaded: {
            const m = cpuFile.text().match(/model name\s*:\s*(.+)/)
            if (m) root.cpu = m[1].trim()
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            const m = memFile.text().match(/MemTotal:\s*(\d+)/)
            if (m) root.ram = (parseInt(m[1]) / 1048576).toFixed(1) + " Gio"
        }
    }

    Process {
        running: true
        command: ["uname", "-r"]
        stdout: StdioCollector {
            id: unameOut
            onStreamFinished: root.kernel = unameOut.text.trim()
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "hyprctl version 2>/dev/null | head -1 | sed 's/^Hyprland //'"]
        stdout: StdioCollector {
            id: hyprOut
            onStreamFinished: {
                const t = hyprOut.text.trim()
                if (t.length) root.compositor = "Hyprland " + t.split(" ")[0]
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "quickshell --version 2>&1 | head -1"]
        stdout: StdioCollector {
            id: qsOut
            onStreamFinished: {
                const t = qsOut.text.trim()
                if (t.length) root.shellVersion = t
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c",
                  "lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -1 | cut -d: -f3- | sed 's/^ //'"]
        stdout: StdioCollector {
            id: gpuOut
            onStreamFinished: {
                const t = gpuOut.text.trim()
                if (t.length) root.gpu = t
            }
        }
    }
}
