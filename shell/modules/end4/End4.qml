import QtQuick
import Quickshell
import Quickshell.Io
import qs.services as C
import qs.modules.end4.common
import qs.modules.end4.services
import qs.modules.end4.ii.background

Scope {
    Component.onCompleted: MaterialThemeLoader.reapplyTheme()

    Process {
        running: true
        command: ["sh", "-c", "qs -c end4 kill >/dev/null 2>&1; pkill -f '^qs -c end4( |$)' 2>/dev/null; true"]
    }

    Instantiator {
        model: ["Nunito.ttf", "Nunito-Italic.ttf", "SpaceGrotesk.ttf"]
        delegate: FontLoader {
            required property string modelData
            source: Quickshell.shellPath(`modules/end4/assets/fonts/${modelData}`)
        }
    }

    LazyLoader {
        active: Config.ready && !C.ShellExtras.bootHold
        component: Background {}
    }
}
