// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Row {
    id: ctl

    readonly property var win: Winman.activeWindow
    readonly property bool has: ctl.win !== null

    spacing: 5
    visible: ctl.has
    opacity: ctl.has ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durFade } }

    WinBtn {
        glyph: "–"
        enabledWhen: ctl.has
        onClicked: Winman.minimize(ctl.win)
    }
    WinBtn {
        glyph: "▢"
        enabledWhen: ctl.has
        onClicked: Winman.maximize(ctl.win)
    }
    WinBtn {
        glyph: "×"
        hot: "#e5534b"
        enabledWhen: ctl.has
        onClicked: Winman.close(ctl.win)
    }
}
