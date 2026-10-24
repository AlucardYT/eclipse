pragma ComponentBehavior: Bound

//@ pragma Env QS_CRASHREPORT_URL=https://github.com/caelestia-dots/shell/issues/new?template=crash.yml
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma DefaultEnv QS_DROP_EXPENSIVE_FONTS=1
//@ pragma DefaultEnv QSG_RENDER_LOOP=threaded
//@ pragma DefaultEnv QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import QtQml
import Quickshell
import Caelestia.Config
import qs.components.containers
import qs.utils
import qs.services
import "modules"
import "modules/drawers"
import "modules/background"
import "modules/areapicker"
import "modules/overview"
import "modules/lock"
import QtQuick
import "modules/polkit"
import qs.modules.emojikb
import qs.modules.cheatsheet
import qs.modules.end4 as End4
import qs.modules.painel as PainelMod
import Quickshell.Services.SystemTray

ShellRoot {
    id: root

    settings.watchFiles: false

    Binding {
        target: ShellState
        property: "shellRoot"
        value: root
    }

    GSFLoader {}
    ServiceLoader {}

    Background {}
    DesktopLyricsOverlay {}
    End4.End4 {} // relógio do fundo
    PainelMod.PainelRoot {} // painel de jogo (Super + G); fechado = nada carregado

    Drawers {}
    Overview {}
    AreaPicker {}
    Lock {
        id: lock
    }
    PolkitModule {}


    Shortcuts {}

    Component.onCompleted: {
        Qt.callLater(() => {
            Weather.reload();
            GoogleCalendar.reload();
        });
    }
    BatteryMonitor {}
    IdleMonitors {
        lock: lock
    }
    BluetoothReconnect {}
    Autostart {}

    // Force service initialization
    property var _arpcInit: DiscordRPC
    property var _gameModeInit: GameMode
    property var _pipInit: PipManager
    property var _systemTrayInit: SystemTray
    property var _emojiKbInit: EmojiKb // registra o atalho Super+. e o IPC
    property var _cheatsheetInit: Cheatsheet // registra o atalho Super+/ e o IPC
    property var _painelInit: PainelMod.Painel // registra o atalho Super+G e o IPC
}
