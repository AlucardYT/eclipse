import QtQuick
import Quickshell
import qs.services
import qs.modules.widgets.ii

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Base dos widgets portados do ii. Mesma API que eles usam, mas sem lógica de posição:
// quem posiciona, arrasta, redimensiona e esconde no bloqueio é modules/widgets/Camada.qml.
MouseArea {
    id: root

    property string configEntryName: ""
    // instância do Widgets.qml: { id, tipo, monitor, x, y, escala, opcoes }
    property var widgetInstance: null
    readonly property string monitorName: widgetInstance?.monitor ?? ""
    readonly property var configEntry: Config.options.background.widgets[configEntryName] ?? null
    property bool isPreview: false
    // a camada liga quando o widget está coberto ou o jogo está rodando: nada de timer então
    property bool paused: false
    readonly property bool live: !paused && visible && opacity > 0
    readonly property bool pinned: false
    // a camada liga enquanto o widget é arrastado no modo de edição
    property bool isDragging: false
    property bool allowMiddleClick: false
    property bool draggable: false
    readonly property bool editModeActive: Widgets.editando
    readonly property bool interactionLocked: !editModeActive
    property string lockBehavior: "hide" // widgets nunca ficam na tela de bloqueio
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
    // texto sobre o wallpaper (widgets sem cartão): claro/escuro conforme o fundo
    property bool needsColText: false
    readonly property color colText: WidgetColorScheme.textColorOnBg ?? Appearance.colors.colOnLayer0
    readonly property color colTextSecondary: Appearance.colors.colSubtext

    acceptedButtons: Qt.NoButton
    antialiasing: true
    smooth: true
}
