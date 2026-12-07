import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Eclipse.Config

QtObject {
    id: root

    property int legacy: -1
    property ShellScreen screen: Quickshell.screens.find(s => s.name === SettingsUi.screenName) ?? Quickshell.screens[0] ?? null
    property bool embedded: true
    property bool isWindow: true
    property bool animatingContainer
    property int currentPageIdx: legacy
    property list<int> subPageIdxStack
    property bool searchOpen
    property string searchText
    property bool justUnlockedDevMode: false
    property string targetScreen: SettingsUi.targetScreen
    readonly property var targetConfig: targetScreen === "" ? GlobalConfig : GlobalConfig.forScreen(targetScreen)

    property string selectedWallpaperCategory
    property string wallpaperFilterType: "all"
    property BluetoothDevice selectedBtDevice
    property DesktopEntry selectedApp
    property int editingVpnIndex: -1
    property string selectedNetworkSsid
    property string selectedEthernetInterface
    property bool networkDetailsFromSaved

    signal close
    signal clearSearch
    signal subPageOpened(idx: int)
    signal subPageClosed

    function openSubPage(idx: int): void {
        SettingsUi.openLegacy(legacy, idx);
    }

    function closeSubPage(): void {
        SettingsUi.pop();
    }

    function openSearchResult(p: int, s: int): void {
        SettingsUi.openLegacy(p, s);
    }
}
