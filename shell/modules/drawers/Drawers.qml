pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

Variants {
    // No primeiro boot a barra/painéis só nascem depois que o bloqueio cobre a tela
    // (ShellExtras.bootHold), pra não piscarem antes da intro
    model: ShellExtras.bootHold ? [] : Screens.screens

    Scope {
        id: scope

        required property ShellScreen modelData

        Exclusions {
            screen: scope.modelData
            bar: content.bar
        }

        ContentWindow {
            id: content

            screen: scope.modelData
        }
    }
}
