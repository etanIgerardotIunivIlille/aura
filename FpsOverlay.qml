// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "."

PanelWindow {
    id: root

    visible: GameMode.active
    anchors { top: true; left: true }
    margins { top: Theme.barHeight + Theme.margin + 6; left: Theme.margin }
    implicitWidth: 142
    implicitHeight: rows.height + 18
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "quickshell:fps"
    WlrLayershell.layer: WlrLayer.Overlay

    property int gpuBusy: 0
    property real vram: 0

    Timer {
        interval: 1000
        running: GameMode.active
        repeat: true
        triggeredOnStart: true
        onTriggered: { gpuFile.reload(); vramFile.reload() }
    }

    FileView {
        id: gpuFile
        path: "/sys/class/drm/card1/device/gpu_busy_percent"
        onLoaded: root.gpuBusy = parseInt(gpuFile.text().trim()) || 0
        onLoadFailed: root.gpuBusy = -1
    }
    FileView {
        id: vramFile
        path: "/sys/class/drm/card1/device/mem_info_vram_used"
        onLoaded: root.vram = (parseInt(vramFile.text().trim()) || 0) / 1073741824
        onLoadFailed: root.vram = 0
    }

    Glass {
        anchors.fill: parent
        rad: 13
        tint: 0.10

        Column {
            id: rows
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 9
            spacing: 2

            Row {
                spacing: 8
                Text {
                    text: GameMode.fps + " FPS"
                    font.family: Theme.mono; font.pixelSize: 11; font.bold: true
                    color: "#5fe0a0"
                }
                Text {
                    text: GameMode.fps > 0 ? (1000 / GameMode.fps).toFixed(1) + " ms" : "—"
                    font.family: Theme.mono; font.pixelSize: 10
                    color: Theme.txt
                }
            }
            FpsLine { k: "GPU";  v: root.gpuBusy >= 0 ? root.gpuBusy + "%" : "n/a" }
            FpsLine { k: "CPU";  v: Sys.cpu + "%" }
            FpsLine { k: "VRAM"; v: root.vram > 0 ? root.vram.toFixed(1) + " Go" : "n/a" }
            FpsLine { k: "RAM";  v: Sys.ram + "%" }
        }
    }
}
