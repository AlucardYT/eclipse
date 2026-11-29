

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.modules.widgets.ii

ToolTip {
    id: root
    property bool extraVisibleCondition: true
    property bool alternativeVisibleCondition: false
    property bool requireOverlay: true

    readonly property bool sidebarOpen: !!(!GlobalStates || GlobalStates.sidebarRightOpen || GlobalStates.sidebarLeftOpen || GlobalStates.settingsOpen || GlobalStates.osdVolumeOpen || GlobalStates.wallpaperSelectorOpen || GlobalStates.cheatsheetOpen || GlobalStates.notesAppOpen || GlobalStates.clockAppOpen || GlobalStates.healthAppOpen || GlobalStates.sessionOpen || GlobalStates.usageOpen || GlobalStates.overviewOpen || GlobalStates.modesOpen || GlobalStates.editMode || GlobalStates.islandDashboardOpen || GlobalStates.overlayOpen)
    readonly property bool parentHovered: {
        if (!parent)
            return false;
        if (parent.hovered !== undefined)
            return Boolean(parent.hovered);
        if (parent.containsMouse !== undefined)
            return Boolean(parent.containsMouse);
        return true;
    }

    readonly property bool internalVisibleCondition: Config.options.bar.tooltips.enableTooltips
        && ((extraVisibleCondition && root.parentHovered) || alternativeVisibleCondition)
        && parent?.visible !== false
        && (!requireOverlay || sidebarOpen)
    verticalPadding: 5
    horizontalPadding: 10
    background: null
    font {
        family: Appearance.font.family.main
        variableAxes: Appearance.font.variableAxes.main
        pixelSize: Appearance?.font.pixelSize.smaller ?? 14
        hintingPreference: Font.PreferNoHinting
    }
    

    delay: 0
    enabled: Config.options.bar.tooltips.enableTooltips
    visible: internalVisibleCondition
    
    contentItem: Loader {
        id: contentLoader
        property bool revealed: false
        property bool lingering: false
        active: root.visible || lingering
        onActiveChanged: if (!active) {
            revealed = false;
            lingering = false;
        }
        onLoaded: Qt.callLater(() => contentLoader.revealed = contentLoader.active)
        Connections {
            target: contentLoader.item
            function onIsVisibleChanged() {
                contentLoader.lingering = contentLoader.item?.isVisible ?? false;
            }
        }
        sourceComponent: StyledToolTipContent {
            font: root.font
            text: root.text
            shown: root.visible && contentLoader.revealed
            horizontalPadding: root.horizontalPadding
            verticalPadding: root.verticalPadding
        }
    }
}
