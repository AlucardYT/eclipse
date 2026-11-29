pragma ComponentBehavior: Bound

//@ pragma Env QS_CRASHREPORT_URL=https://github.com/AlucardYT/eclipse/issues/new
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma DefaultEnv QS_DROP_EXPENSIVE_FONTS=1
//@ pragma DefaultEnv QSG_RENDER_LOOP=threaded
//@ pragma DefaultEnv QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import QtQml
import Quickshell
import Eclipse.Config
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
import qs.modules.gamepanel as PainelMod
import qs.modules.osk as OskMod
import qs.modules.avisos as AvisosMod
import qs.modules.widgets as WidgetsMod
import qs.modules.editor as EditorMod
import qs.modules.menudesktop as MenuMod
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
    LazyLoader {
        active: Plugins.ativo("letras")
        DesktopLyricsOverlay {}
    }
    LazyLoader {
        active: Plugins.ativo("end4")
        End4.End4 {}
    }
    LazyLoader {
        active: Plugins.ativo("widgets")
        WidgetsMod.Layer {}
    }
    LazyLoader {
        active: MenuDesktop.aberto
        MenuMod.JanelaMenuDesktop {}
    }
    LazyLoader {
        active: Editor.visivel
        EditorMod.EditorRoot {}
    }
    LazyLoader {
        active: Plugins.ativo("painel")
        PainelMod.GamePanelRoot {}
    }
    LazyLoader {
        active: Plugins.ativo("osk")
        OskMod.OskWindow {}
    }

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

    property var _arpcInit: DiscordRPC
    property var _gameModeInit: GameMode
    property var _pipInit: PipManager
    property var _systemTrayInit: SystemTray
    property var _emojiKbInit: Plugins.ativo("emojikb") ? EmojiKb : null
    property var _cheatsheetInit: Plugins.ativo("cheatsheet") ? Cheatsheet : null
    property var _oskInit: Plugins.ativo("osk") ? OskMod.Osk : null
    property var _avisosInit: Plugins.ativo("avisos") ? AvisosMod.Avisos : null
    property var _painelInit: Plugins.ativo("painel") ? PainelMod.GamePanel : null
    property var _widgetsInit: Plugins.ativo("widgets") ? Widgets : null
    property var _editorInit: Editor
    property var _menuInit: MenuDesktop
}
