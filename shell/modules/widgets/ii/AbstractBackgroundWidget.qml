import QtQuick
import Quickshell
import qs.services
import qs.modules.widgets.ii

MouseArea {
    id: root

    property string configEntryName: ""
    property var widgetInstance: null
    readonly property string monitorName: widgetInstance?.monitor ?? ""
    readonly property var configEntry: Config.options.background.widgets[configEntryName] ?? null
    property bool isPreview: false
    property bool paused: false
    readonly property bool live: !paused && visible && opacity > 0
    readonly property bool pinned: false
    property bool isDragging: false
    property bool allowMiddleClick: false
    property bool draggable: false
    readonly property bool editModeActive: Widgets.editando
    readonly property bool interactionLocked: !editModeActive
    property string lockBehavior: "hide"
    property bool visibleWhenLocked: lockBehavior !== "hide"
    readonly property bool lockLookHere: GlobalStates.screenLocked
    readonly property bool lockLayoutActive: false
    property bool forceCenter: false
    property bool selected: false
    property bool _resizeActive: false
    property real resizeMaxScale: 3
    readonly property real effectiveScale: Math.max(0.001, scale)
    readonly property real renderScale: Math.max(1, Math.min(3, widgetInstance?.escala ?? 1))
    readonly property var instanceImagePath: widgetInstance?.opcoes?.imagePath
    readonly property string wallpaperPath: Wallpapers.actualCurrent
    property string styleOverride: ""
    property int screenWidth: Screen.width
    property int screenHeight: Screen.height
    property int scaledScreenWidth: Screen.width
    property int scaledScreenHeight: Screen.height
    property real wallpaperScale: 1
    property var widgetListModel: null
    property var widgetSizes: ({})
    property int widgetSizesVersion: 0
    property string placementStrategy: "free"
    property bool needsColText: false
    readonly property color colText: WidgetColorScheme.textColorOnBg ?? Appearance.colors.colOnLayer0
    readonly property color colTextSecondary: Appearance.colors.colSubtext

    acceptedButtons: Qt.NoButton
    antialiasing: true
    smooth: true
}
