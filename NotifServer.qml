// SPDX-FileCopyrightText: © 2026 Etan Gerardot
// SPDX-License-Identifier: GPL-3.0-or-later

pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import "."

Item {
    id: root

    NotificationServer {
        id: server

        actionsSupported: true
        imageSupported: true
        bodyMarkupSupported: true

        onNotification: function (n) {
            n.tracked = true

            let u = 1
            try {
                if (n.urgency === NotificationUrgency.Critical) u = 2
                else if (n.urgency === NotificationUrgency.Low) u = 0
            } catch (e) {  }

            Notifs.push(n, u)
        }
    }

    Component.onCompleted: Notifs.serverUp = true
}
