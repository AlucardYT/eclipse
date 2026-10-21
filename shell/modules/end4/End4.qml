import QtQuick
import Quickshell
import qs.services as C
import qs.modules.end4.common
import qs.modules.end4.services
import qs.modules.end4.ii.background
import qs.modules.end4.ii.cheatsheet

// Relógio do fundo e cheatsheet (Super + /) do end-4, portados de ~/.config/quickshell/end4.
// Config continua em ~/.config/illogical-impulse/config.json (página "Relógio end-4" do Nexus).
// Cores vêm de ~/.local/state/caelestia/scheme.json (ver services/MaterialThemeLoader.qml)
Scope {
    Component.onCompleted: MaterialThemeLoader.reapplyTheme()

    // A Google Sans Flex já vem do GSFLoader do Caelestia; carregar outra cópia embaralha o texto
    Instantiator {
        model: ["Nunito.ttf", "Nunito-Italic.ttf", "SpaceGrotesk.ttf"]
        delegate: FontLoader {
            required property string modelData
            source: Quickshell.shellPath(`modules/end4/assets/fonts/${modelData}`)
        }
    }

    // Espera o Lock decidir se é o primeiro boot, pra o relógio não aparecer antes da intro
    LazyLoader {
        active: Config.ready && !C.ShellExtras.bootHold
        component: Background {}
    }
    LazyLoader {
        active: Config.ready
        component: Cheatsheet {}
    }
}
