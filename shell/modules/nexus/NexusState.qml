import QtQuick
import Quickshell
import Quickshell.Bluetooth

QtObject {
    property ShellScreen screen
    property bool isWindow
    property bool animatingContainer
    // começa no Início (pages/HomePage.qml, índice 16)
    property int currentPageIdx: 16
    property list<int> subPageIdxStack
    property bool searchOpen
    property string searchText
    property bool justUnlockedDevMode: false
    property string targetScreen: ""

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
        subPageIdxStack.push(idx);
        subPageOpened(idx);
    }

    // abre o resultado da busca: página p, subpágina s (0 = raiz da página)
    function openSearchResult(p: int, s: int): void {
        clearSearch();
        if (p !== currentPageIdx) {
            currentPageIdx = p;
            if (s > 0)
                subPageIdxStack = [s];
            return;
        }
        while (subPageIdxStack.length > 0)
            closeSubPage();
        if (s > 0)
            openSubPage(s);
    }

    function closeSubPage(): void {
        subPageClosed();
        subPageIdxStack.pop();
    }

    onCurrentPageIdxChanged: subPageIdxStack.length = 0
}
