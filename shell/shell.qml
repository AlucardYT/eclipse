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
import qs.components.misc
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
import qs.modules.settings as SettingsMod
import qs.modules.end4 as End4
import qs.modules.gamepanel as PainelMod
import qs.modules.osk as OskMod
import qs.modules.alerts as AvisosMod
import qs.modules.widgets as WidgetsMod
import qs.modules.editor as EditorMod
import qs.modules.desktopmenu as MenuMod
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
    SettingsMod.SettingsWindow {}

    Background {}
    FeatureLoader {
        feature: "lyrics"
        DesktopLyricsOverlay {}
    }
    FeatureLoader {
        feature: "end4clock"
        End4.End4 {}
    }
    FeatureLoader {
        feature: "widgets"
        WidgetsMod.Layer {}
    }
    LazyLoader {
        active: MenuDesktop.aberto
        MenuMod.DesktopMenuWindow {}
    }
    LazyLoader {
        active: Editor.shown
        EditorMod.EditorRoot {}
    }
    FeatureLoader {
        feature: "gamepanel"
        PainelMod.GamePanelRoot {}
    }
    FeatureLoader {
        feature: "osk"
        OskMod.OskWindow {}
    }

    Drawers {}
    FeatureLoader {
        feature: "overview"
        Overview {}
    }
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

    property var _arpcInit: Features.on("discordrpc") ? DiscordRPC : null
    property var _gameModeInit: GameMode
    property var _pipInit: Features.on("pip") ? PipManager : null
    property var _systemTrayInit: SystemTray
    property var _emojiKbInit: Features.on("emojikb") ? EmojiKb : null
    property var _cheatsheetInit: Features.on("cheatsheet") ? Cheatsheet : null
    property var _oskInit: Features.on("osk") ? OskMod.Osk : null
    property var _alertsInit: Features.on("alerts") ? AvisosMod.Alerts : null
    property var _panelInit: Features.on("gamepanel") ? PainelMod.GamePanel : null
    property var _widgetsInit: Features.on("widgets") ? Widgets : null
    property var _editorInit: Editor
    property var _menuInit: MenuDesktop
}
