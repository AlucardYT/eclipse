pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n
import qs.modules.widgets.ii as Pre0
import qs.modules.widgets.types.clock.dateIndicator as Pre1
import qs.modules.widgets.types.clock.minuteMarks as Pre2

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: janela

        required property ShellScreen modelData

        function widgetEm(p: point): bool {
            for (const o of mesa.children) {
                if (o.instanceId === undefined || !o.visible)
                    continue;
                const l = mesa.mapToItem(o, p.x, p.y);
                if (o.contains(l) || o.childAt(l.x, l.y))
                    return true;
            }
            return false;
        }
        readonly property bool editando: Widgets.editando && Widgets.monitorEditando === modelData.name
        readonly property bool bloqueio: editando && Editor.camada === "bloqueio"
        readonly property var instancias: Widgets.instancias.filter(i => i.monitor === modelData.name && Widgets.byType[i.tipo] && Widgets.localDe(i) === (bloqueio ? "bloqueio" : "mesa"))
        readonly property bool pausado: WallpaperPauser.paused || GameMode.enabled
        readonly property var ids: instancias.map(i => i.id)

        readonly property bool paraOn: Parallax.enabled && Parallax.widgets && !editando
        readonly property var paraView: Parallax.view(modelData)
        property real paraX: paraOn ? paraView[0] : 0
        property real paraY: paraOn ? paraView[1] : 0
        readonly property real paraDx: -paraX * (Parallax.zoom - 1) * width / 2 * Parallax.widgetsFactor
        readonly property real paraDy: -paraY * (Parallax.zoom - 1) * height / 2 * Parallax.widgetsFactor

        Behavior on paraX {
            NumberAnimation {
                duration: Parallax.duration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on paraY {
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
            regions: janela.editando ? [wholeCard] : [wholeCard, ...areas.instances]
        }

        Region {
            id: wholeCard

            item: cartao.area
        }

        Variants {
            id: areas

            model: [...Array(repetidor.count).keys()]

            Region {
                required property int modelData

                item: repetidor.itemAt(modelData)?.areaClique ?? null
            }
        }

        EditorCard {
            id: cartao

            tela: janela.modelData.name
            ocultarNoBloqueio: false

            TapHandler {
                enabled: !janela.editando
                acceptedButtons: Qt.RightButton
                onTapped: ev => MenuDesktop.abrir(janela.modelData.name, ev.position.x, ev.position.y)
            }

            TapHandler {
                id: tapBg

                function inBackground(pos: point): bool {
                    const p = tapBg.parent.mapToItem(mesa, pos.x, pos.y);
                    return !janela.widgetEm(p) && !barShortcut.pairado && !dockShortcut.pairado;
                }

                enabled: janela.editando
                onTapped: ev => {
                    if (inBackground(ev.position))
                        Widgets.selectedId = "";
                }
                onDoubleTapped: ev => {
                    if (inBackground(ev.position) && !janela.bloqueio)
                        Editor.secao = "papel";
                }
            }

            DragHandler {
                id: lasso

                property bool armedOn: false
                property point de
                property point ate
                property var antes: []
                property bool accumulate: false

                function inBackground(p: point): bool {
                    return !janela.widgetEm(p) && !barShortcut.pairado && !dockShortcut.pairado;
                }

                function mark(): void {
                    const x1 = Math.min(de.x, ate.x), x2 = Math.max(de.x, ate.x);
                    const y1 = Math.min(de.y, ate.y), y2 = Math.max(de.y, ate.y);
                    const ids = [];
                    for (const o of mesa.children) {
                        if (o.instanceId === undefined || !o.visible || o.width <= 0)
                            continue;
                        if (o.x < x2 && o.x + o.width > x1 && o.y < y2 && o.y + o.height > y1)
                            ids.push(o.instanceId);
                    }
                    const tudo = accumulate ? [...antes, ...ids.filter(i => !antes.includes(i))] : ids;
                    Widgets.selecionar(tudo, Widgets.selectedId);
                }

                enabled: janela.editando
                target: null
                dragThreshold: 16
                grabPermissions: PointerHandler.CanTakeOverFromItems | PointerHandler.CanTakeOverFromHandlersOfDifferentType | PointerHandler.ApprovesTakeOverByAnything
                onActiveChanged: {
                    if (active) {
                        const p = parent.mapToItem(mesa, centroid.pressPosition.x, centroid.pressPosition.y);
                        armedOn = inBackground(p);
                        if (!armedOn)
                            return;
                        accumulate = (centroid.modifiers & (Qt.ShiftModifier | Qt.ControlModifier)) !== 0;
                        antes = accumulate ? Widgets.selecao : [];
                        de = p;
                        ate = parent.mapToItem(mesa, centroid.position.x, centroid.position.y);
                        mark();
                        Editor.secao = "widgets";
                    } else {
                        armedOn = false;
                    }
                }
                onCentroidChanged: {
                    if (!active || !armedOn)
                        return;
                    ate = parent.mapToItem(mesa, centroid.position.x, centroid.position.y);
                    mark();
                }
            }

            CardShortcut {
                id: barShortcut

                readonly property string pos: GlobalConfig.forScreen(janela.modelData.name).bar.position
                readonly property real zona: Editor.barZone(janela.modelData.name)

                secao: "barra"
                caption: Tr.tr("Bar")
                visible: Widgets.editando && !janela.bloqueio
                escala: cartao.g.s
                x: pos === "right" ? parent.width - zona : 0
                y: pos === "bottom" ? parent.height - zona : 0
                width: pos === "left" || pos === "right" ? zona : parent.width
                height: pos === "left" || pos === "right" ? parent.height : zona
            }

            CardShortcut {
                id: dockShortcut

                secao: "dock"
                caption: Tr.tr("Dock")
                escala: cartao.g.s
                visible: janela.editando && DockSettings.enabled && !janela.bloqueio
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: Math.min(parent.width * 0.5, DockSettings.pinnedApps.length * 84 + 160)
                height: 110
            }

            Item {
                id: mesa

                anchors.fill: parent

                Repeater {
                    id: repetidor

                    model: ScriptModel {
                        values: janela.ids
                    }

                    WidgetFrame {
                        required property string modelData

                        instanceId: modelData
                        paraDx: janela.paraDx
                        paraDy: janela.paraDy
                        editando: janela.editando
                        pausado: janela.pausado
                        larguraTela: mesa.width
                        alturaTela: mesa.height
                        cardScale: cartao.g.s
                    }
                }

                Canvas {
                    id: pontos

                    readonly property real celula: mesa.width / Math.max(4, Widgets.gridColumns)
                    readonly property real dotRadius: (Widgets.gridActive ? 2.2 : 1.6) / Math.max(0.2, cartao.g.s)
                    readonly property color dotColor: Qt.alpha(Colours.palette.m3onSurface, Widgets.gridActive ? 0.55 : 0.22)

                    anchors.fill: parent
                    visible: janela.editando
                    z: -1
                    renderStrategy: Canvas.Cooperative

                    onCelulaChanged: requestPaint()
                    onDotRadiusChanged: requestPaint()
                    onDotColorChanged: requestPaint()
                    onVisibleChanged: if (visible)
                        requestPaint()

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.fillStyle = dotColor;
                        const c = celula;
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
                    x: Math.min(lasso.de.x, lasso.ate.x)
                    y: Math.min(lasso.de.y, lasso.ate.y)
                    width: Math.abs(lasso.ate.x - lasso.de.x)
                    height: Math.abs(lasso.ate.y - lasso.de.y)
                    z: 20
                    radius: Tokens.rounding.small / Math.max(0.2, cartao.g.s)
                    color: Qt.alpha(Colours.palette.m3primary, 0.14)
                    border.width: 2 / Math.max(0.2, cartao.g.s)
                    border.color: Colours.palette.m3primary
                }

                Repeater {
                    model: janela.editando ? Widgets.reguas : []

                    Item {
                        id: ruler

                        required property var modelData
                        readonly property bool vertical: modelData.x1 === modelData.x2
                        readonly property real esp: 2 / Math.max(0.2, cartao.g.s)
                        readonly property real tip: 10 / Math.max(0.2, cartao.g.s)

                        x: vertical ? modelData.x1 - esp / 2 : modelData.x1
                        y: vertical ? modelData.y1 : modelData.y1 - esp / 2
                        width: vertical ? esp : modelData.x2 - modelData.x1
                        height: vertical ? modelData.y2 - modelData.y1 : esp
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
                                width: ruler.vertical ? ruler.tip : ruler.esp
                                height: ruler.vertical ? ruler.esp : ruler.tip
                                x: ruler.vertical ? (ruler.esp - width) / 2 : (index ? ruler.width - width : 0)
                                y: ruler.vertical ? (index ? ruler.height - height : 0) : (ruler.esp - height) / 2
                            }
                        }

                        StyledRect {
                            visible: ruler.modelData.slack > 0
                            anchors.centerIn: parent
                            scale: 1 / Math.max(0.2, cartao.g.s)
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
                    visible: janela.editando && Widgets.guideX >= 0
                    x: Widgets.guideX * mesa.width - width / 2
                    width: 2 / cartao.g.s
                    height: mesa.height
                    color: Colours.palette.m3primary
                    opacity: 0.8
                }

                Rectangle {
                    visible: janela.editando && Widgets.guideY >= 0
                    y: Widgets.guideY * mesa.height - height / 2
                    width: mesa.width
                    height: 2 / cartao.g.s
                    color: Colours.palette.m3primary
                    opacity: 0.8
                }
            }
        }
    }

    component CardShortcut: Item {
        id: atalho

        required property string secao
        property string caption
        property real escala: 1
        readonly property bool pairado: pairar.hovered

        visible: Widgets.editando
        z: -1

        HoverHandler {
            id: pairar

            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: Editor.secao = atalho.secao
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 6
            visible: pairar.hovered || Editor.secao === atalho.secao
            radius: 20
            color: Qt.alpha(Colours.palette.m3primary, pairar.hovered ? 0.12 : 0.05)
            border.width: 3
            border.color: Qt.alpha(Colours.palette.m3primary, pairar.hovered ? 0.9 : 0.45)
        }

        StyledRect {
            anchors.centerIn: parent
            visible: pairar.hovered
            scale: 1 / Math.max(0.2, atalho.escala)
            implicitWidth: shortcutText.implicitWidth + 24
            implicitHeight: 32
            radius: 16
            color: Colours.palette.m3primary

            StyledText {
                id: shortcutText

                anchors.centerIn: parent
                text: Tr.tr("%1 · click to edit").arg(atalho.caption)
                color: Colours.palette.m3onPrimary
                font.pointSize: 10
            }
        }
    }
}
