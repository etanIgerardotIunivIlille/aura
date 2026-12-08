// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int     volume: 0
    property bool    muted: false
    property int     brightness: 100
    property int     battery: -1
    property bool    charging: false
    property int     cpu: 0
    property int     ram: 0
    property string  ramText: ""
    property bool    micMuted: false
    property int     cpuTemp: -1
    property bool    nightLight: false
    property string  uptime: "—"
    property string  layout: ""
    property bool    btPowered: false
    property string  btDevice: ""
    property int     wifiSignal: -1
    property bool    idleOn: false
    property bool    airplane: false
    property var     wifiList: []
    property var     btList: []
    property bool    wifiScanning: false
    property bool    btScanning: false
    property string  weather: ""
    property var     clips: []
    property bool    winAnimations: true
    property bool    dimInactive: false
    property int     gapsLevel: 1
    property string  wifi: "Déconnecté"
    property bool    hasBattery: battery >= 0

    property int tickMs: Theme.lite ? 4000 : 2500

    Timer {
        interval: root.tickMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            cpuFile.reload()
            memFile.reload()
            upFile.reload()

            if (!pollProc.running) pollProc.running = true
        }
    }

    Process {
        id: pollProc
        command: ["sh", "-c",
            "wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null; echo ---; " +
            "wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null; echo ---; " +
            "brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d '%'; echo ---; " +
            "cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -1; echo ---; " +
            "hyprctl -j devices 2>/dev/null | grep -m1 '\"active_keymap\"' " +
            "| cut -d'\"' -f4"]
        stdout: StdioCollector {
            id: pollOut
            onStreamFinished: {
                const P = pollOut.text.split("---")

                const sink = (P[0] || "")
                const m = sink.match(/Volume:\s*([0-9.]+)/)
                if (m) root.volume = Math.round(parseFloat(m[1]) * 100)
                root.muted = sink.indexOf("MUTED") !== -1

                root.micMuted = (P[1] || "").indexOf("MUTED") !== -1

                const b = parseInt((P[2] || "").trim())
                if (!isNaN(b)) root.brightness = b

                const t = parseInt((P[3] || "").trim())
                root.cpuTemp = isNaN(t) ? -1 : Math.round(t / 1000)

                const k = (P[4] || "").trim()
                root.layout = k.length ? k.slice(0, 2).toUpperCase() : ""
            }
        }
    }

    Timer {
        interval: Theme.lite ? 20000 : 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!batProc.running) batProc.running = true
    }

    Timer {
        interval: Theme.lite ? 40000 : 25000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            netProc.running = true
            btProc.running = true
            signalProc.running = true
            idleProc.running = true
            rfkillProc.running = true
        }
    }

    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            id: volOut
            onStreamFinished: {
                const t = volOut.text.trim()
                const m = t.match(/Volume:\s*([0-9.]+)/)
                if (m) root.volume = Math.round(parseFloat(m[1]) * 100)
                root.muted = t.indexOf("MUTED") !== -1
            }
        }
    }

    function setVolume(v) {
        v = Math.max(0, Math.min(100, Math.round(v)))
        root.volume = v
        setVolProc.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (v / 100).toFixed(2)]
        setVolProc.running = true
    }
    function toggleMute() {
        setVolProc.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
        setVolProc.running = true
        if (!pollProc.running) pollProc.running = true
    }
    Process { id: setVolProc }

    Process {
        id: briProc
        command: ["sh", "-c", "brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d '%'"]
        stdout: StdioCollector {
            id: briOut
            onStreamFinished: {
                const v = parseInt(briOut.text.trim())
                if (!isNaN(v)) root.brightness = v
            }
        }
    }
    function setBrightness(v) {
        v = Math.max(5, Math.min(100, Math.round(v)))
        root.brightness = v
        setBriProc.command = ["brightnessctl", "set", v + "%"]
        setBriProc.running = true
    }
    Process { id: setBriProc }

    property string batStatusText: ""
    property bool   onAc: false
    property int    batHealth: -1
    property int    batMinutes: -1

    readonly property bool plugged: root.onAc || root.batStatusText === "Charging"
                                             || root.batStatusText === "Full"

    Process {
        id: batProc
        command: ["sh", "-c",
            "ac=0; for a in /sys/class/power_supply/*/; do " +
            "  t=$(cat \"$a/type\" 2>/dev/null); " +
            "  [ \"$t\" = Mains ] && [ \"$(cat \"$a/online\" 2>/dev/null)\" = 1 ] && ac=1; " +
            "done; " +
            "cap=-1; st=''; hea=-1; mins=-1; " +
            "for b in /sys/class/power_supply/*/; do " +
            "  [ \"$(cat \"$b/type\" 2>/dev/null)\" = Battery ] || continue; " +
            "  c=$(cat \"$b/capacity\" 2>/dev/null); " +
            "  en=$(cat \"$b/energy_now\" 2>/dev/null || cat \"$b/charge_now\" 2>/dev/null); " +
            "  ef=$(cat \"$b/energy_full\" 2>/dev/null || cat \"$b/charge_full\" 2>/dev/null); " +
            "  ed=$(cat \"$b/energy_full_design\" 2>/dev/null || cat \"$b/charge_full_design\" 2>/dev/null); " +
            "  pw=$(cat \"$b/power_now\" 2>/dev/null || cat \"$b/current_now\" 2>/dev/null); " +
            "  [ -z \"$c\" ] && [ -n \"$en\" ] && [ -n \"$ef\" ] && [ \"$ef\" -gt 0 ] " +
            "      && c=$(( en * 100 / ef )); " +
            "  [ -z \"$c\" ] && continue; " +
            "  cap=$c; st=$(cat \"$b/status\" 2>/dev/null); " +
            "  [ -n \"$ef\" ] && [ -n \"$ed\" ] && [ \"$ed\" -gt 0 ] && hea=$(( ef * 100 / ed )); " +
            "  if [ -n \"$pw\" ] && [ \"$pw\" -gt 0 ] && [ -n \"$en\" ] && [ -n \"$ef\" ]; then " +
            "    if [ \"$st\" = Charging ]; then mins=$(( (ef - en) * 60 / pw )); " +
            "    else mins=$(( en * 60 / pw )); fi; " +
            "  fi; break; " +
            "done; " +
            "printf '%s\\n%s\\n%s\\n%s\\n%s\\n' \"$cap\" \"$st\" \"$ac\" \"$hea\" \"$mins\""]
        stdout: StdioCollector {
            id: batOut
            onStreamFinished: {
                const L = batOut.text.split("\n")
                const n = i => { const v = parseInt((L[i] || "").trim()); return isNaN(v) ? -1 : v }
                root.battery      = n(0)
                root.batStatusText = (L[1] || "").trim()
                root.onAc         = (L[2] || "").trim() === "1"
                root.batHealth    = n(3)
                root.batMinutes   = n(4)
                root.charging     = root.plugged
            }
        }
    }

    readonly property string batteryText: {
        if (root.battery < 0) return ""
        if (root.battery >= 99 && root.plugged) return "Chargée"
        return root.battery + " %"
    }

    readonly property string batteryDetail: {
        if (root.battery < 0) return "Pas de batterie"
        let s = root.battery + " %"
        if (root.batStatusText === "Charging") s += " · en charge"
        else if (root.plugged) s += " · sur secteur"
        if (root.batMinutes > 0) {
            const h = Math.floor(root.batMinutes / 60)
            const m = root.batMinutes % 60
            s += " · " + (h > 0 ? h + " h " + (m < 10 ? "0" : "") + m : m + " min")
            s += root.batStatusText === "Charging" ? " avant la fin" : " restantes"
        }
        return s
    }

    readonly property string batteryHealthText:
        root.batHealth > 0 ? "Santé " + root.batHealth + " %" : ""

    FileView {
        id: upFile
        path: "/proc/uptime"
        onLoaded: {
            const sec = parseFloat(upFile.text().split(" ")[0])
            const h = Math.floor(sec / 3600)
            const m = Math.floor((sec % 3600) / 60)
            root.uptime = h > 0 ? h + " h " + m + " min" : m + " min"
        }
    }

    Process {
        id: btProc
        command: ["sh", "-c",
            "bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off;"
          + "bluetoothctl devices Connected 2>/dev/null | head -1 | cut -d' ' -f3-"]
        stdout: StdioCollector {
            id: btOut
            onStreamFinished: {
                const lines = btOut.text.split("\n")
                root.btPowered = lines[0].trim() === "on"
                root.btDevice = lines.length > 1 ? lines[1].trim() : ""
            }
        }
    }

    function toggleBt() {
        root.exec("bluetoothctl power " + (root.btPowered ? "off" : "on"))
        btProc.running = true
    }

    Process {
        id: signalProc
        command: ["sh", "-c",
            "nmcli -t -f ACTIVE,SIGNAL dev wifi 2>/dev/null | grep '^yes' | cut -d: -f2 | head -1"]
        stdout: StdioCollector {
            id: signalOut
            onStreamFinished: {
                const v = parseInt(signalOut.text.trim())
                root.wifiSignal = isNaN(v) ? -1 : v
            }
        }
    }

    Process {
        id: idleProc
        command: ["sh", "-c", "pgrep -x hypridle >/dev/null && echo on || echo off"]
        stdout: StdioCollector {
            id: idleOut
            onStreamFinished: root.idleOn = idleOut.text.trim() === "on"
        }
    }

    function toggleIdle() {
        root.exec(root.idleOn ? "pkill -x hypridle" : "hypridle &")
        idleProc.running = true
    }

    Process {
        id: rfkillProc
        command: ["sh", "-c",
            "rfkill list 2>/dev/null | grep -q 'Soft blocked: yes' && echo on || echo off"]
        stdout: StdioCollector {
            id: rfOut
            onStreamFinished: root.airplane = rfOut.text.trim() === "on"
        }
    }

    function toggleAirplane() {
        root.exec(root.airplane ? "rfkill unblock all" : "rfkill block all")
        rfkillProc.running = true
    }

    Process {
        id: wifiScanProc
        command: ["sh", "-c",
            "nmcli -t -f ACTIVE,SSID,SIGNAL,SECURITY dev wifi list --rescan yes 2>/dev/null"]
        stdout: StdioCollector {
            id: wifiScanOut
            onStreamFinished: {
                const seen = {}
                const out = []
                const lines = wifiScanOut.text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const p = lines[i].split(":")
                    if (p.length < 3 || !p[1].length) continue
                    if (seen[p[1]]) continue
                    seen[p[1]] = true
                    out.push({
                        ssid: p[1],
                        signal: parseInt(p[2]) || 0,
                        secure: (p[3] || "").length > 0,
                        active: p[0] === "yes"
                    })
                }
                out.sort(function (a, b) {
                    if (a.active !== b.active) return a.active ? -1 : 1
                    return b.signal - a.signal
                })
                root.wifiList = out
                root.wifiScanning = false
            }
        }
    }

    function scanWifi() {
        root.wifiScanning = true
        wifiScanProc.running = true
    }

    function connectWifi(ssid, pw) {
        const cmd = pw && pw.length
            ? "nmcli dev wifi connect " + JSON.stringify(ssid) + " password " + JSON.stringify(pw)
            : "nmcli con up " + JSON.stringify(ssid)
              + " || nmcli dev wifi connect " + JSON.stringify(ssid)
        root.exec(cmd + " && notify-send 'Wi-Fi' 'Connecté à " + ssid
                  + "' || notify-send -u critical 'Wi-Fi' 'Échec de connexion'")
    }

    function forgetWifi(ssid) {
        root.exec("nmcli con delete " + JSON.stringify(ssid))
    }

    Process {
        id: btScanProc
        command: ["sh", "-c",
            "bluetoothctl --timeout 4 scan on >/dev/null 2>&1;"
          + "C=$(bluetoothctl devices Connected 2>/dev/null | cut -d' ' -f2);"
          + "bluetoothctl devices 2>/dev/null | while read -r _ mac name; do"
          + "  echo \"$mac|$name|$(echo \"$C\" | grep -qx \"$mac\" && echo 1 || echo 0)\";"
          + "done"]
        stdout: StdioCollector {
            id: btScanOut
            onStreamFinished: {
                const out = []
                const lines = btScanOut.text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const p = lines[i].split("|")
                    if (p.length < 3 || !p[0].length) continue
                    out.push({ mac: p[0], name: p[1] || p[0], connected: p[2].trim() === "1" })
                }
                out.sort(function (a, b) {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1
                    return a.name.localeCompare(b.name)
                })
                root.btList = out
                root.btScanning = false
            }
        }
    }

    function scanBt() {
        root.btScanning = true
        btScanProc.running = true
    }

    function btConnect(mac) {
        root.exec("bluetoothctl pair " + mac + " ; bluetoothctl trust " + mac
                  + " ; bluetoothctl connect " + mac)
    }

    function btDisconnect(mac) {
        root.exec("bluetoothctl disconnect " + mac)
    }

    Process {
        id: weatherProc
        running: true
        command: ["sh", "-c",
            "curl -s --max-time 6 'https://wttr.in/?format=%t+%C&lang=fr' " +
            "2>/dev/null | head -1"]
        stdout: StdioCollector {
            id: weatherOut
            onStreamFinished: {
                let t = weatherOut.text.trim()
                if (!t.length || t.indexOf("Unknown") !== -1 || t.indexOf("html") !== -1) {
                    root.weather = ""
                    return
                }

                t = t.replace(/^\+/, "")
                if (t.length > 20) t = t.slice(0, 19) + "…"
                root.weather = t
            }
        }
    }
    Timer {
        interval: 900000
        running: true
        repeat: true
        onTriggered: weatherProc.running = true
    }

    Process {
        id: clipProc
        command: ["sh", "-c", "cliphist list 2>/dev/null | head -40"]
        stdout: StdioCollector {
            id: clipOut
            onStreamFinished: {
                const out = []
                const lines = clipOut.text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const tab = lines[i].indexOf("\t")
                    if (tab < 1) continue
                    out.push({ id: lines[i].slice(0, tab), text: lines[i].slice(tab + 1) })
                }
                root.clips = out
            }
        }
    }

    function loadClips() { clipProc.running = true }

    function pasteClip(id) {
        root.exec("cliphist decode " + JSON.stringify(id) + " | wl-copy")
    }

    function clearClips() {
        root.exec("cliphist wipe")
        root.clips = []
    }

    function hyprSet(lua) {
        root.exec("hyprctl eval '" + lua + "' >/dev/null 2>&1 || true")
    }

    function toggleAnimations() {
        root.winAnimations = !root.winAnimations
        root.hyprSet("hl.config({ animations = { enabled = "
                     + (root.winAnimations ? "true" : "false") + " } })")
    }

    function toggleDimInactive() {
        root.dimInactive = !root.dimInactive
        root.hyprSet("hl.config({ decoration = { dim_inactive = "
                     + (root.dimInactive ? "true" : "false") + ", dim_strength = 0.18 } })")
    }

    function setGaps(level) {
        root.gapsLevel = level
        const inner = [0, 4, 10][level]
        const outer = [0, 8, 18][level]
        root.hyprSet("hl.config({ general = { gaps_in = " + inner
                     + ", gaps_out = " + outer + " } })")
        Settings.set("gaps", level)
    }

    Process {
        id: layoutProc
        command: ["sh", "-c",
            "hyprctl -j devices 2>/dev/null | grep -m1 '\"active_keymap\"' | cut -d'\"' -f4"]
        stdout: StdioCollector {
            id: layoutOut
            onStreamFinished: {
                const t = layoutOut.text.trim()
                root.layout = t.length ? t.slice(0, 2).toUpperCase() : ""
            }
        }
    }

    Process {
        id: micProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SOURCE@"]
        stdout: StdioCollector {
            id: micOut
            onStreamFinished: root.micMuted = micOut.text.indexOf("MUTED") !== -1
        }
    }

    function toggleMic() {
        micSet.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]
        micSet.running = true
    }
    Process { id: micSet }

    Process {
        id: tempProc
        command: ["sh", "-c",
                  "cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -1"]
        stdout: StdioCollector {
            id: tempOut
            onStreamFinished: {
                const v = parseInt(tempOut.text.trim())
                root.cpuTemp = isNaN(v) ? -1 : Math.round(v / 1000)
            }
        }
    }

    function toggleNight() {
        root.nightLight = !root.nightLight
        root.exec(root.nightLight
            ? "pkill hyprsunset 2>/dev/null ; hyprsunset -t 4000 &"
            : "pkill hyprsunset 2>/dev/null")
    }

    property var _prevCpu: null
    FileView {
        id: cpuFile
        path: "/proc/stat"
        onLoaded: {
            const line = cpuFile.text().split("\n")[0].trim().split(/\s+/)
            if (line[0] !== "cpu") return
            const vals = line.slice(1).map(Number)
            const idle = vals[3] + (vals[4] || 0)
            const total = vals.reduce((a, b) => a + b, 0)
            if (root._prevCpu) {
                const dt = total - root._prevCpu.total
                const di = idle - root._prevCpu.idle
                if (dt > 0) root.cpu = Math.round(100 * (dt - di) / dt)
            }
            root._prevCpu = { total: total, idle: idle }
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            const t = memFile.text()
            const get = k => {
                const m = t.match(new RegExp(k + ":\\s*(\\d+)"))
                return m ? parseInt(m[1]) : 0
            }
            const total = get("MemTotal")
            const avail = get("MemAvailable")
            if (total > 0) {
                root.ram = Math.round(100 * (total - avail) / total)
                root.ramText = ((total - avail) / 1048576).toFixed(1) + " / "
                             + (total / 1048576).toFixed(0) + " Gio"
            }
        }
    }

    Process {
        id: netProc
        command: ["sh", "-c", "nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | grep -E 'wireless|ethernet' | head -1 | cut -d: -f1"]
        stdout: StdioCollector {
            id: netOut
            onStreamFinished: {
                const t = netOut.text.trim()
                root.wifi = t.length ? t : "Déconnecté"
            }
        }
    }

    property var execQueue: []

    function exec(cmd) {
        if (runner.running) {
            root.execQueue = root.execQueue.concat([cmd])
            return
        }
        runner.command = ["sh", "-c", cmd]
        runner.running = true
    }

    Process {
        id: runner
        onRunningChanged: if (!runner.running && root.execQueue.length > 0)
            drain.restart()
    }

    Timer {
        id: drain
        interval: 1
        onTriggered: {
            if (runner.running || root.execQueue.length === 0) return
            const next = root.execQueue[0]
            root.execQueue = root.execQueue.slice(1)
            runner.command = ["sh", "-c", next]
            runner.running = true
        }
    }

    property real netDown: 0
    property real netUp:   0
    property var  netPrev: ({ rx: 0, tx: 0, t: 0 })

    readonly property string netText:
        root.fmtRate(root.netDown) + " ↓  " + root.fmtRate(root.netUp) + " ↑"

    function fmtRate(k) {
        if (k >= 1024) return (k / 1024).toFixed(1) + " Mo/s"
        if (k >= 10)   return Math.round(k) + " Ko/s"
        return k.toFixed(1) + " Ko/s"
    }

    Process {
        id: netRate
        command: ["sh", "-c",
            "awk -F'[: ]+' '/:/ && $2 !~ /^lo/ { rx += $3; tx += $11 } " +
            "END { printf \"%d %d\", rx, tx }' /proc/net/dev"]
        stdout: StdioCollector {
            id: netRateOut
            onStreamFinished: {
                const p2 = netRateOut.text.trim().split(/\s+/)
                const rx = parseInt(p2[0]), tx = parseInt(p2[1])
                const now = Date.now()
                if (isNaN(rx) || isNaN(tx)) return
                const pv = root.netPrev
                if (pv.t > 0) {
                    const dt = Math.max(0.5, (now - pv.t) / 1000)
                    root.netDown = Math.max(0, (rx - pv.rx) / 1024 / dt)
                    root.netUp   = Math.max(0, (tx - pv.tx) / 1024 / dt)
                }
                root.netPrev = { rx: rx, tx: tx, t: now }
            }
        }
    }

    property int    diskPct: -1
    property string diskText: ""

    Process {
        id: diskProc
        command: ["sh", "-c",
            "df -h --output=pcent,avail / 2>/dev/null | tail -1"]
        stdout: StdioCollector {
            id: diskOut
            onStreamFinished: {
                const t = diskOut.text.trim().replace(/\s+/g, " ").split(" ")
                const v = parseInt(String(t[0] || "").replace("%", ""))
                root.diskPct  = isNaN(v) ? -1 : v
                root.diskText = (t[1] || "") + " libres"
            }
        }
    }

    property var procs: []

    Process {
        id: procProc
        command: ["sh", "-c",
            "ps -eo pid=,pcpu=,pmem=,comm= --sort=-pcpu 2>/dev/null | head -9"]
        stdout: StdioCollector {
            id: procOut
            onStreamFinished: {
                const out = []
                const lines = procOut.text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const l = lines[i].trim()
                    if (!l.length) continue
                    const f = l.replace(/\s+/g, " ").split(" ")
                    if (f.length < 4) continue
                    out.push({ pid: f[0], cpu: parseFloat(f[1]) || 0,
                               mem: parseFloat(f[2]) || 0,
                               name: f.slice(3).join(" ") })
                }
                root.procs = out
            }
        }
    }

    function loadProcs() { procProc.running = true }
    function kill(pid) {
        root.exec("kill " + pid + " 2>/dev/null || kill -9 " + pid)
        procRefresh.restart()
    }
    Timer { id: procRefresh; interval: 600; onTriggered: procProc.running = true }

    property string powerProfile: ""

    Process {
        id: ppGet
        command: ["sh", "-c", "powerprofilesctl get 2>/dev/null"]
        stdout: StdioCollector {
            id: ppOut
            onStreamFinished: root.powerProfile = ppOut.text.trim()
        }
    }

    readonly property string powerProfileText: {
        if (root.powerProfile === "power-saver")  return "Économie"
        if (root.powerProfile === "balanced")     return "Équilibré"
        if (root.powerProfile === "performance")  return "Performance"
        return ""
    }

    function setPowerProfile(name) {
        root.exec("powerprofilesctl set " + name)
        root.powerProfile = name
        ppRefresh.restart()
    }
    function cyclePowerProfile() {
        const order = ["power-saver", "balanced", "performance"]
        const i = order.indexOf(root.powerProfile)
        root.setPowerProfile(order[(i + 1) % order.length])
    }
    Timer { id: ppRefresh; interval: 700; onTriggered: ppGet.running = true }

    property int screenMinutes: 0

    readonly property string screenTimeText: {
        const h = Math.floor(root.screenMinutes / 60)
        const m = root.screenMinutes % 60
        return h > 0 ? h + " h " + (m < 10 ? "0" : "") + m : m + " min"
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: {
            const today = Qt.formatDate(new Date(), "yyyy-MM-dd")
            if (Settings.get("screenDay", "") !== today) {
                Settings.set("screenDay", today)
                root.screenMinutes = 0
            }
            root.screenMinutes += 1
            Settings.set("screenMinutes", root.screenMinutes)
        }
    }

    property bool recording: false
    property int  recSeconds: 0

    readonly property string recText: {
        const m = Math.floor(root.recSeconds / 60)
        const s2 = root.recSeconds % 60
        return (m < 10 ? "0" : "") + m + ":" + (s2 < 10 ? "0" : "") + s2
    }

    Timer {
        running: root.recording
        interval: 1000
        repeat: true
        onTriggered: root.recSeconds += 1
    }

    function toggleRecord() {
        if (root.recording) {
            root.exec("pkill -INT wf-recorder; " +
                      "notify-send 'Aura' 'Enregistrement terminé · ~/Vidéos'")
            root.recording = false
            return
        }
        root.recSeconds = 0
        root.recording = true
        root.exec("mkdir -p ~/Vidéos && " +
                  "wf-recorder -f ~/Vidéos/aura-$(date +%Y%m%d-%H%M%S).mp4 " +
                  ">/dev/null 2>&1 & " +
                  "notify-send 'Aura' 'Enregistrement démarré'")
    }

    property string lastColor: ""

    function pickColor() {
        colorProc.running = true
    }
    Process {
        id: colorProc
        command: ["sh", "-c", "hyprpicker -a -n 2>/dev/null"]
        stdout: StdioCollector {
            id: colorOut
            onStreamFinished: {
                const c = colorOut.text.trim()
                if (!c.length) return
                root.lastColor = c
                root.exec("printf '%s' " + JSON.stringify(c) + " | wl-copy; " +
                          "notify-send 'Couleur copiée' " + JSON.stringify(c))
            }
        }
    }

    property var wallpapers: []

    Process {
        id: wallProc
        command: ["sh", "-c",
            "find ~/Images ~/Pictures -maxdepth 3 -type f " +
            "\\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' " +
            "-o -iname '*.webp' \\) 2>/dev/null | head -40"]
        stdout: StdioCollector {
            id: wallOut
            onStreamFinished: {
                const l = wallOut.text.split("\n").filter(x => x.trim().length > 0)
                root.wallpapers = l
            }
        }
    }
    function loadWallpapers() { wallProc.running = true }

    function setWallpaper(path) {
        root.exec(
            "if command -v swww >/dev/null; then " +
            "  swww img " + JSON.stringify(path) + " --transition-type grow; " +
            "elif command -v hyprpaper >/dev/null; then " +
            "  hyprctl hyprpaper preload " + JSON.stringify(path) + "; " +
            "  hyprctl hyprpaper wallpaper " + JSON.stringify(", " + path) + "; " +
            "else notify-send 'Aura' 'Installe swww pour changer le fond'; fi")
        Settings.set("wallpaper", path)
    }

    function lockSession() {
        root.exec("hyprlock || swaylock || loginctl lock-session")
    }
    function suspend()   { root.exec("systemctl suspend") }
    function reboot()    { root.exec("systemctl reboot") }
    function shutdown()  { root.exec("systemctl poweroff") }
    function logout()    { root.exec("hyprctl dispatch exit") }
    function restartShell() {
        root.exec("~/.config/quickshell/aura-shell/start.sh --restart")
    }

    property string shellLog: ""

    Process {
        id: logProc
        command: ["sh", "-c",
            "tail -n 60 ~/.cache/aura-shell.log 2>/dev/null || " +
            "echo 'Aucun journal pour le moment.'"]
        stdout: StdioCollector {
            id: logOut
            onStreamFinished: root.shellLog = logOut.text
        }
    }
    function loadLog() { logProc.running = true }

    property bool presenting: false

    function togglePresenting() {
        root.presenting = !root.presenting
        if (root.presenting) {
            root.exec("pkill hypridle; makoctl mode -a do-not-disturb 2>/dev/null; " +
                      "notify-send 'Aura' 'Mode présentation activé'")
        } else {
            root.exec("hypridle & makoctl mode -r do-not-disturb 2>/dev/null; " +
                      "notify-send 'Aura' 'Mode présentation désactivé'")
        }
    }

    Timer {
        interval: root.tickMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!netRate.running) netRate.running = true
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: { diskProc.running = true; ppGet.running = true }
    }

    Component.onCompleted: {
        root.screenMinutes = Settings.get("screenMinutes", 0)
        const today = Qt.formatDate(new Date(), "yyyy-MM-dd")
        if (Settings.get("screenDay", "") !== today) {
            Settings.set("screenDay", today)
            root.screenMinutes = 0
        }
    }

    property var forecast: []

    Process {
        id: fcProc
        command: ["sh", "-c",
            "curl -s --max-time 8 " +
            "'https://wttr.in/?format=j1&lang=fr' 2>/dev/null"]
        stdout: StdioCollector {
            id: fcOut
            onStreamFinished: {
                const out = []
                try {
                    const j = JSON.parse(fcOut.text)
                    const days = j.weather || []
                    for (let i = 0; i < Math.min(3, days.length); i++) {
                        const d = days[i]
                        const mid = (d.hourly && d.hourly.length > 4) ? d.hourly[4] : null
                        let desc = ""
                        if (mid) {
                            if (mid.lang_fr && mid.lang_fr.length) desc = mid.lang_fr[0].value
                            else if (mid.weatherDesc && mid.weatherDesc.length)
                                desc = mid.weatherDesc[0].value
                        }
                        out.push({
                            date: d.date,
                            min: d.mintempC + " °",
                            max: d.maxtempC + " °",
                            desc: desc,
                            sun: d.astronomy && d.astronomy.length
                                 ? d.astronomy[0].sunrise : "",
                            set: d.astronomy && d.astronomy.length
                                 ? d.astronomy[0].sunset : ""
                        })
                    }
                } catch (e) {  }
                root.forecast = out
            }
        }
    }
    function loadForecast() { fcProc.running = true }

    function dayName(iso) {
        const p2 = String(iso || "").split("-")
        if (p2.length < 3) return iso
        const d = new Date(Number(p2[0]), Number(p2[1]) - 1, Number(p2[2]))
        const today = new Date()
        if (d.toDateString() === today.toDateString()) return "Aujourd'hui"
        return Qt.locale("fr_FR").toString(d, "dddd")
    }

    property var  sinks: []
    property var  sources: []
    property string defaultSink: ""
    property string defaultSource: ""

    readonly property string sinkName: {
        for (let i = 0; i < root.sinks.length; i++)
            if (root.sinks[i].id === root.defaultSink) return root.sinks[i].label
        return "Sortie par défaut"
    }

    function parseDevices(txt) {
        const out = []
        const lines = txt.split("\n")
        for (let i = 0; i < lines.length; i++) {
            const l = lines[i]
            const t = l.indexOf("\t")
            if (t <= 0) continue
            const id = l.slice(0, t).trim()
            let label = l.slice(t + 1).trim()
            if (!id.length) continue
            if (!label.length) label = id
            out.push({ id: id, label: label })
        }
        return out
    }

    readonly property string devCmd:
        "pactl list %TYPE% 2>/dev/null | awk '" +
        "/^\\tName: /{n=substr($0,8)} " +
        "/^\\tDescription: /{print n \"\\t\" substr($0,15)}'"

    Process {
        id: sinkProc
        command: ["sh", "-c", root.devCmd.replace("%TYPE%", "sinks")]
        stdout: StdioCollector {
            id: sinkOut
            onStreamFinished: root.sinks = root.parseDevices(sinkOut.text)
        }
    }
    Process {
        id: srcProc
        command: ["sh", "-c", root.devCmd.replace("%TYPE%", "sources")]
        stdout: StdioCollector {
            id: srcOut
            onStreamFinished: {
                root.sources = root.parseDevices(srcOut.text)
                    .filter(d => d.id.indexOf(".monitor") === -1)
            }
        }
    }
    Process {
        id: defProc
        command: ["sh", "-c",
            "printf '%s\\n%s\\n' \"$(pactl get-default-sink 2>/dev/null)\" " +
            "\"$(pactl get-default-source 2>/dev/null)\""]
        stdout: StdioCollector {
            id: defOut
            onStreamFinished: {
                const L = defOut.text.split("\n")
                root.defaultSink = (L[0] || "").trim()
                root.defaultSource = (L[1] || "").trim()
            }
        }
    }

    function loadAudio() {
        sinkProc.running = true
        srcProc.running = true
        defProc.running = true
    }

    function setSink(id) {
        root.exec("pactl set-default-sink " + JSON.stringify(id)
                + " && pactl list short sink-inputs 2>/dev/null "
                + "| cut -f1 | while read i; do "
                + "pactl move-sink-input \"$i\" " + JSON.stringify(id) + "; done")
        root.defaultSink = id
        audioRefresh.restart()
    }
    function setSource(id) {
        root.exec("pactl set-default-source " + JSON.stringify(id)
                + " && pactl list short source-outputs 2>/dev/null "
                + "| cut -f1 | while read i; do "
                + "pactl move-source-output \"$i\" " + JSON.stringify(id) + "; done")
        root.defaultSource = id
        audioRefresh.restart()
    }
    Timer { id: audioRefresh; interval: 500; onTriggered: root.loadAudio() }

    property int updates: -1

    Process {
        id: updProc
        command: ["sh", "-c",
            "if command -v checkupdates >/dev/null 2>&1; then " +
            "  checkupdates 2>/dev/null | wc -l; " +
            "else echo -1; fi"]
        stdout: StdioCollector {
            id: updOut
            onStreamFinished: {
                const v = parseInt(updOut.text.trim())
                root.updates = isNaN(v) ? -1 : v
            }
        }
    }
    function checkUpdates() { updProc.running = true }

    property bool warned20: false
    property bool warned10: false

    onBatteryChanged: {
        if (root.battery < 0) return
        if (root.plugged) {
            root.warned20 = false
            root.warned10 = false
            return
        }
        if (root.battery <= 10 && !root.warned10) {
            root.warned10 = true
            root.exec("notify-send -u critical 'Batterie très faible' "
                    + "'" + root.battery + " % — branche le chargeur.'")
            if (Settings.get("batterySaver", true)
                && root.powerProfile !== "power-saver")
                root.setPowerProfile("power-saver")
        } else if (root.battery <= 20 && !root.warned20) {
            root.warned20 = true
            root.exec("notify-send 'Batterie faible' '"
                    + root.battery + " % restants.'")
        }
    }

    function snap(where) {
        const map = {
            left:  "0 0 50% 100%",
            right: "50% 0 50% 100%",
            top:   "0 0 100% 50%",
            bottom:"0 50% 100% 50%",
            tl:    "0 0 50% 50%",
            tr:    "50% 0 50% 50%",
            bl:    "0 50% 50% 50%",
            br:    "50% 50% 50% 50%"
        }
        const v = map[where]
        if (!v) return
        const p2 = v.split(" ")
        root.exec("hyprctl --batch 'dispatch setfloating active ; "
                + "dispatch moveactive exact " + p2[0] + " " + p2[1] + " ; "
                + "dispatch resizeactive exact " + p2[2] + " " + p2[3] + "'")
    }

    Timer {
        interval: 1800000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.checkUpdates()
    }

    property int  idleMinutes: 0
    readonly property int lockAfter: Settings.get("lockAfter", 0)

    function resetIdle() { root.idleMinutes = 0 }

    Timer {
        interval: 60000
        running: root.lockAfter > 0
        repeat: true
        onTriggered: {
            root.idleMinutes += 1
            if (root.idleMinutes >= root.lockAfter) {
                root.idleMinutes = 0
                root.lockSession()
            }
        }
    }

    readonly property bool nightAuto: Settings.get("nightAuto", false)
    readonly property int  nightFrom: Settings.get("nightFrom", 21)
    readonly property int  nightTo:   Settings.get("nightTo", 7)

    function nightShouldBeOn() {
        const h = new Date().getHours()
        return root.nightFrom > root.nightTo
             ? (h >= root.nightFrom || h < root.nightTo)
             : (h >= root.nightFrom && h < root.nightTo)
    }

    Timer {
        interval: 900000
        running: root.nightAuto
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const want = root.nightShouldBeOn()
            if (want !== root.nightLight) root.toggleNight()
        }
    }

    property int shotIn: 0

    Timer {
        id: shotTick
        interval: 1000
        repeat: true
        running: root.shotIn > 0
        onTriggered: {
            root.shotIn -= 1
            if (root.shotIn <= 0)
                root.exec("~/.config/quickshell/aura-shell/screenshot.sh --full")
        }
    }

    function shotAfter(sec) {
        root.shotIn = sec
        root.exec("notify-send 'Capture' 'Dans " + sec + " secondes'")
    }

    function closeClass(cls) {
        if (!cls || !cls.length) return
        root.exec("for i in 1 2 3 4 5 6 7 8; do "
                + "hyprctl dispatch closewindow class:" + JSON.stringify(cls)
                + " >/dev/null 2>&1 || break; sleep 0.15; done")
    }
}
