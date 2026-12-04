pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

Variants {
    model: ShellExtras.bootHold ? [] : Screens.screens

    Scope {
        id: scope

        required property ShellScreen modelData

        Exclusions {
            screen: scope.modelData
            bar: content.bar
            dockReserve: Features.on("dock") ? content.panels.dock.reservedHeight : 0
        }

        ContentWindow {
            id: content

            screen: scope.modelData
        }
    }
}
