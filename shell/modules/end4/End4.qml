import QtQuick
import Quickshell
import Quickshell.Io
import qs.services as C
import qs.modules.end4.common
import qs.modules.end4.services
import qs.modules.end4.ii.background

// Relógio do fundo do end-4, portados de ~/.config/quickshell/end4.
// Config continua em ~/.config/illogical-impulse/config.json (página "Relógio end-4" do Nexus).
// Cores vêm de ~/.local/state/caelestia/scheme.json (ver services/MaterialThemeLoader.qml)
Scope {
    Component.onCompleted: MaterialThemeLoader.reapplyTheme()

    // Instalações antigas rodavam o end-4 separado (end4-start / qs -c end4): com ele vivo,
    // aparecem dois relógios em cada tela. Encerra essa instância velha se ainda existir.
    Process {
        running: true
        command: ["sh", "-c", "qs -c end4 kill >/dev/null 2>&1; pkill -f '^qs -c end4( |$)' 2>/dev/null; true"]
    }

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
}
