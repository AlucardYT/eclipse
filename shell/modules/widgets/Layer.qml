pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property ShellScreen modelData

        function hitsWidget(p: point): bool {
            for (const o of desk.children) {
                if (o.instanceId === undefined || !o.visible)
                    continue;
                const l = desk.mapToItem(o, p.x, p.y);
                if (o.contains(l) || o.childAt(l.x, l.y))
                    return true;
            }
            return false;
        }
        readonly property bool editing: Widgets.editando && Widgets.monitorEditando === modelData.name
        readonly property bool lockLayer: editing && Editor.camada === "bloqueio"
        readonly property var instances: Widgets.instancias.filter(i => i.monitor === modelData.name && Widgets.byType[i.tipo] && Widgets.localDe(i) === (lockLayer ? "bloqueio" : "mesa"))
        readonly property bool paused: WallpaperPauser.paused || GameMode.enabled
        readonly property var ids: instances.map(i => i.id)

        readonly property bool parallaxOn: Parallax.enabled && Parallax.widgets && !editing
        readonly property var parallaxView: Parallax.view(modelData)
        property real parallaxX: parallaxOn ? parallaxView[0] : 0
        property real parallaxY: parallaxOn ? parallaxView[1] : 0
        readonly property real shiftX: -parallaxX * (Parallax.zoom - 1) * width / 2 * Parallax.widgetsFactor
        readonly property real shiftY: -parallaxY * (Parallax.zoom - 1) * height / 2 * Parallax.widgetsFactor

        Behavior on parallaxX {
            NumberAnimation {
                duration: Parallax.duration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on parallaxY {
            NumberAnimation {
                duration: Parallax.duration
                easing.type: Easing.OutCubic
            }
        }

        screen: modelData
        visible: true
        color: "transparent"
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "eclipse-widgets"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        mask: Region {
            regions: win.editing ? [wholeCard] : [wholeCard, ...areas.instances]
        }

        Region {
            id: wholeCard

            item: card.area
        }

        Variants {
            id: areas

            model: [...Array(frames.count).keys()]

            Region {
                required property int modelData

                item: frames.itemAt(modelData)?.hitArea ?? null
            }
        }

        EditorCard {
            id: card

            tela: win.modelData.name
            hideOnLock: false

            TapHandler {
                enabled: !win.editing
                acceptedButtons: Qt.RightButton
                onTapped: ev => MenuDesktop.abrir(win.modelData.name, ev.position.x, ev.position.y)
            }

            TapHandler {
                id: tapBg

                function inBackground(pos: point): bool {
                    const p = tapBg.parent.mapToItem(desk, pos.x, pos.y);
                    return !win.hitsWidget(p) && !barShortcut.hovered && !dockShortcut.hovered;
                }

                enabled: win.editing
                onTapped: ev => {
                    if (inBackground(ev.position))
                        Widgets.selectedId = "";
                }
                onDoubleTapped: ev => {
                    if (inBackground(ev.position) && !win.lockLayer)
                        Editor.secao = "papel";
                }
            }

            DragHandler {
                id: lasso

                property bool armedOn: false
                property point dragStart
                property point dragEnd
                property var previous: []
                property bool accumulate: false

                function inBackground(p: point): bool {
                    return !win.hitsWidget(p) && !barShortcut.hovered && !dockShortcut.hovered;
                }

                function mark(): void {
                    const x1 = Math.min(dragStart.x, dragEnd.x), x2 = Math.max(dragStart.x, dragEnd.x);
                    const y1 = Math.min(dragStart.y, dragEnd.y), y2 = Math.max(dragStart.y, dragEnd.y);
                    const ids = [];
                    for (const o of desk.children) {
                        if (o.instanceId === undefined || !o.visible || o.width <= 0)
                            continue;
                        if (o.x < x2 && o.x + o.width > x1 && o.y < y2 && o.y + o.height > y1)
                            ids.push(o.instanceId);
                    }
                    const all = accumulate ? [...previous, ...ids.filter(i => !previous.includes(i))] : ids;
                    Widgets.selecionar(all, Widgets.selectedId);
                }

                enabled: win.editing
                target: null
                dragThreshold: 16
                grabPermissions: PointerHandler.CanTakeOverFromItems | PointerHandler.CanTakeOverFromHandlersOfDifferentType | PointerHandler.ApprovesTakeOverByAnything
                onActiveChanged: {
                    if (active) {
                        const p = parent.mapToItem(desk, centroid.pressPosition.x, centroid.pressPosition.y);
                        armedOn = inBackground(p);
                        if (!armedOn)
                            return;
                        accumulate = (centroid.modifiers & (Qt.ShiftModifier | Qt.ControlModifier)) !== 0;
                        previous = accumulate ? Widgets.selecao : [];
                        dragStart = p;
                        dragEnd = parent.mapToItem(desk, centroid.position.x, centroid.position.y);
                        mark();
                        Editor.secao = "widgets";
                    } else {
                        armedOn = false;
                    }
                }
                onCentroidChanged: {
                    if (!active || !armedOn)
                        return;
                    dragEnd = parent.mapToItem(desk, centroid.position.x, centroid.position.y);
                    mark();
                }
            }

            CardShortcut {
                id: barShortcut

                readonly property string pos: GlobalConfig.forScreen(win.modelData.name).bar.position
                readonly property real zone: Editor.barZone(win.modelData.name)

                section: "barra"
                caption: Tr.tr("Bar")
                visible: Widgets.editando && !win.lockLayer
                zoom: card.g.s
                x: pos === "right" ? parent.width - zone : 0
                y: pos === "bottom" ? parent.height - zone : 0
                width: pos === "left" || pos === "right" ? zone : parent.width
                height: pos === "left" || pos === "right" ? parent.height : zone
            }

            CardShortcut {
                id: dockShortcut

                section: "dock"
                caption: Tr.tr("Dock")
                zoom: card.g.s
                visible: win.editing && DockSettings.enabled && !win.lockLayer
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: Math.min(parent.width * 0.5, DockSettings.pinnedApps.length * 84 + 160)
                height: 110
            }

            Item {
                id: desk

                anchors.fill: parent

                Repeater {
                    id: frames

                    model: ScriptModel {
                        values: win.ids
                    }

                    WidgetFrame {
                        required property string modelData

                        instanceId: modelData
                        shiftX: win.shiftX
                        shiftY: win.shiftY
                        editing: win.editing
                        paused: win.paused
                        screenWidth: desk.width
                        screenHeight: desk.height
                        cardScale: card.g.s
                    }
                }

                Canvas {
                    id: dots

                    readonly property real cell: desk.width / Math.max(4, Widgets.gridColumns)
                    readonly property real dotRadius: (Widgets.gridActive ? 2.2 : 1.6) / Math.max(0.2, card.g.s)
                    readonly property color dotColor: Qt.alpha(Colours.palette.m3onSurface, Widgets.gridActive ? 0.55 : 0.22)

                    anchors.fill: parent
                    visible: win.editing
                    z: -1
                    renderStrategy: Canvas.Cooperative

                    onCellChanged: requestPaint()
                    onDotRadiusChanged: requestPaint()
                    onDotColorChanged: requestPaint()
                    onVisibleChanged: if (visible)
                        requestPaint()

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.fillStyle = dotColor;
                        const c = cell;
                        for (let x = c; x < width; x += c)
                            for (let y = c; y < height; y += c) {
                                ctx.beginPath();
                                ctx.arc(x, y, dotRadius, 0, Math.PI * 2);
                                ctx.fill();
                            }
                    }
                }

                StyledRect {
                    visible: lasso.active && lasso.armedOn
                    x: Math.min(lasso.dragStart.x, lasso.dragEnd.x)
                    y: Math.min(lasso.dragStart.y, lasso.dragEnd.y)
                    width: Math.abs(lasso.dragEnd.x - lasso.dragStart.x)
                    height: Math.abs(lasso.dragEnd.y - lasso.dragStart.y)
                    z: 20
                    radius: Tokens.rounding.small / Math.max(0.2, card.g.s)
                    color: Qt.alpha(Colours.palette.m3primary, 0.14)
                    border.width: 2 / Math.max(0.2, card.g.s)
                    border.color: Colours.palette.m3primary
                }

                Repeater {
                    model: win.editing ? Widgets.reguas : []

                    Item {
                        id: ruler

                        required property var modelData
                        readonly property bool vertical: modelData.x1 === modelData.x2
                        readonly property real lineWidth: 2 / Math.max(0.2, card.g.s)
                        readonly property real tip: 10 / Math.max(0.2, card.g.s)

                        x: vertical ? modelData.x1 - lineWidth / 2 : modelData.x1
                        y: vertical ? modelData.y1 : modelData.y1 - lineWidth / 2
                        width: vertical ? lineWidth : modelData.x2 - modelData.x1
                        height: vertical ? modelData.y2 - modelData.y1 : lineWidth
                        z: 21

                        Rectangle {
                            anchors.fill: parent
                            color: Colours.palette.m3tertiary
                        }

                        Repeater {
                            model: 2

                            Rectangle {
                                required property int index

                                color: Colours.palette.m3tertiary
                                width: ruler.vertical ? ruler.tip : ruler.lineWidth
                                height: ruler.vertical ? ruler.lineWidth : ruler.tip
                                x: ruler.vertical ? (ruler.lineWidth - width) / 2 : (index ? ruler.width - width : 0)
                                y: ruler.vertical ? (index ? ruler.height - height : 0) : (ruler.lineWidth - height) / 2
                            }
                        }

                        StyledRect {
                            visible: ruler.modelData.slack > 0
                            anchors.centerIn: parent
                            scale: 1 / Math.max(0.2, card.g.s)
                            implicitWidth: measure.implicitWidth + 12
                            implicitHeight: 20
                            radius: 10
                            color: Colours.palette.m3tertiary

                            StyledText {
                                id: measure

                                anchors.centerIn: parent
                                text: `${Math.round(ruler.modelData.slack)} px`
                                color: Colours.palette.m3onTertiary
                                font.pointSize: 9
                            }
                        }
                    }
                }

                Rectangle {
                    visible: win.editing && Widgets.guideX >= 0
                    x: Widgets.guideX * desk.width - width / 2
                    width: 2 / card.g.s
                    height: desk.height
                    color: Colours.palette.m3primary
                    opacity: 0.8
                }

                Rectangle {
                    visible: win.editing && Widgets.guideY >= 0
                    y: Widgets.guideY * desk.height - height / 2
                    width: desk.width
                    height: 2 / card.g.s
                    color: Colours.palette.m3primary
                    opacity: 0.8
                }
            }
        }
    }

    component CardShortcut: Item {
        id: shortcut

        required property string section
        property string caption
        property real zoom: 1
        readonly property bool hovered: hover.hovered

        visible: Widgets.editando
        z: -1

        HoverHandler {
            id: hover

            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: Editor.secao = shortcut.section
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 6
            visible: hover.hovered || Editor.secao === shortcut.section
            radius: 20
            color: Qt.alpha(Colours.palette.m3primary, hover.hovered ? 0.12 : 0.05)
            border.width: 3
            border.color: Qt.alpha(Colours.palette.m3primary, hover.hovered ? 0.9 : 0.45)
        }

        StyledRect {
            anchors.centerIn: parent
            visible: hover.hovered
            scale: 1 / Math.max(0.2, shortcut.zoom)
            implicitWidth: shortcutText.implicitWidth + 24
            implicitHeight: 32
            radius: 16
            color: Colours.palette.m3primary

            StyledText {
                id: shortcutText

                anchors.centerIn: parent
                text: Tr.tr("%1 · click to edit").arg(shortcut.caption)
                color: Colours.palette.m3onPrimary
                font.pointSize: 10
            }
        }
    }
}
