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

    property string pendingSsid: ""

    visible: Ui.network
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:network"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    onVisibleChanged: {
        if (!visible) { root.pendingSsid = ""; pw.text = "" }
        else if (Ui.networkTab === 0) Sys.scanWifi()
        else Sys.scanBt()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.network = false
    }

    Glass {
        id: card
        anchors.centerIn: parent
        width: Math.min(440, parent.width - 2 * Theme.margin)
        height: Math.min(520, parent.height - 130)
        rad: 22
        solid: true

        scale: Ui.network ? 1 : 0.95
        opacity: Ui.network ? 1 : 0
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
                spacing: 6

                Repeater {
                    model: ["Wi-Fi", "Bluetooth"]

                    Rectangle {
                        id: tab
                        required property int index
                        required property string modelData
                        width: tabTxt.width + 22
                        height: 28
                        radius: 14
                        color: Ui.networkTab === tab.index
                             ? Qt.rgba(1, 1, 1, 0.18)
                             : (tabMa.containsMouse ? Qt.rgba(1, 1, 1, 0.10)
                                                    : Qt.rgba(1, 1, 1, 0.05))
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }
                        Text {
                            id: tabTxt
                            anchors.centerIn: parent
                            text: tab.modelData
                            font.family: Theme.font
                            font.pixelSize: 11
                            color: Ui.networkTab === tab.index ? Theme.txt : Theme.dim
                        }
                        MouseArea {
                            id: tabMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                Ui.networkTab = tab.index
                                root.pendingSsid = ""
                                if (tab.index === 0) Sys.scanWifi(); else Sys.scanBt()
                            }
                        }
                    }
                }

                Item { width: Math.max(0, parent.width - 230); height: 1 }

                WinBtn {
                    glyph: "⟳"
                    onClicked: Ui.networkTab === 0 ? Sys.scanWifi() : Sys.scanBt()
                }
                WinBtn { glyph: "×"; hot: "#e5534b"; onClicked: Ui.network = false }
            }

            Glass {
                width: parent.width
                height: 44
                rad: 14
                tint: 0.07
                shadow: false

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 9

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Ui.networkTab === 0
                            ? (Sys.wifi === "Déconnecté" ? "Non connecté" : "Connecté à " + Sys.wifi)
                            : (Sys.btPowered ? "Adaptateur allumé" : "Adaptateur éteint")
                        font.family: Theme.font
                        font.pixelSize: 11
                        color: Theme.txt
                    }
                    Item { width: Math.max(0, parent.width - 230); height: 1 }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 72; height: 26; radius: 13
                        visible: Ui.networkTab === 1
                        color: Sys.btPowered ? Theme.a1 : Qt.rgba(1, 1, 1, 0.10)
                        Behavior on color { ColorAnimation { duration: Theme.durFade } }
                        Text {
                            anchors.centerIn: parent
                            text: Sys.btPowered ? "Allumé" : "Éteint"
                            font.family: Theme.font
                            font.pixelSize: 10
                            color: Sys.btPowered ? "white" : Theme.dim
                        }
                        MouseArea { anchors.fill: parent; onClicked: Sys.toggleBt() }
                    }
                }
            }

            Glass {
                width: parent.width
                height: 44
                rad: 14
                tint: 0.07
                shadow: false
                visible: root.pendingSsid.length > 0

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 8

                    TextField {
                        id: pw
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 96
                        echoMode: TextInput.Password
                        placeholderText: "Mot de passe de " + root.pendingSsid
                        color: Theme.txt
                        placeholderTextColor: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 11
                        background: Item {}
                        onAccepted: {
                            Sys.connectWifi(root.pendingSsid, pw.text)
                            root.pendingSsid = ""
                            pw.text = ""
                            Ui.network = false
                        }
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 76; height: 28; radius: 14
                        color: Theme.a1
                        Text {
                            anchors.centerIn: parent
                            text: "Connecter"
                            font.family: Theme.font
                            font.pixelSize: 10
                            color: "white"
                        }
                        MouseArea { anchors.fill: parent; onClicked: pw.accepted() }
                    }
                }
            }

            Flickable {
                id: list
                width: parent.width
                height: parent.height - (root.pendingSsid.length > 0 ? 150 : 95)
                contentHeight: inner.height
                contentWidth: width
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: inner
                    width: list.width
                    spacing: 3

                    Repeater {
                        model: Ui.networkTab === 0 ? Sys.wifiList : []

                        NetRow {
                            id: wrow
                            required property var modelData
                            width: inner.width
                            title: wrow.modelData.ssid
                            sub: wrow.modelData.signal + " %"
                               + (wrow.modelData.secure ? "  ·  protégé" : "  ·  ouvert")
                            glyph: ""
                            connected: wrow.modelData.active
                            onPicked: {
                                if (wrow.modelData.active) return
                                if (wrow.modelData.secure) root.pendingSsid = wrow.modelData.ssid
                                else { Sys.connectWifi(wrow.modelData.ssid, ""); Ui.network = false }
                            }
                            onSecondary: Sys.forgetWifi(wrow.modelData.ssid)
                        }
                    }

                    Repeater {
                        model: Ui.networkTab === 1 ? Sys.btList : []

                        NetRow {
                            id: brow
                            required property var modelData
                            width: inner.width
                            title: brow.modelData.name
                            sub: brow.modelData.connected ? "Connecté" : brow.modelData.mac
                            glyph: ""
                            connected: brow.modelData.connected
                            onPicked: brow.modelData.connected
                                    ? Sys.btDisconnect(brow.modelData.mac)
                                    : Sys.btConnect(brow.modelData.mac)
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: Ui.networkTab === 0
                           ? (Sys.wifiList.length === 0)
                           : (Sys.btList.length === 0)
                    text: (Ui.networkTab === 0 ? Sys.wifiScanning : Sys.btScanning)
                        ? "Recherche en cours…"
                        : "Rien trouvé — appuie sur ⟳"
                    font.family: Theme.font
                    font.pixelSize: 11
                    color: Theme.dim
                }
            }
        }
    }
}
