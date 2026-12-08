// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import "."

Row {
    id: line

    property string k: ""
    property string v: ""

    spacing: 6
    Text {
        text: line.k
        width: 42
        font.family: Theme.mono
        font.pixelSize: 10
        color: Theme.dim
    }
    Text {
        text: line.v
        font.family: Theme.mono
        font.pixelSize: 10
        color: Theme.txt
    }
}
