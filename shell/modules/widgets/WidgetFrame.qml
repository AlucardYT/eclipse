pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.widgets.ii as IIWCS

Item {
    id: root

    required property string instanceId
    readonly property var atual: Widgets.instancias.find(i => i.id === instanceId) ?? null
    property var last: atual ?? ({
            id: instanceId,
            tipo: ""
        })
    readonly property var instancia: atual ?? last
    property real prevScale: 1
    onAtualChanged: {
        const scaleOnly = atual && (atual.escala ?? 1) !== prevScale;
        if (atual) {
            last = atual;
            prevScale = atual.escala ?? 1;
        }
        if (pronto && !scaleOnly)
            slide();
    }
    property real paraDx: 0
    property real paraDy: 0
    readonly property real offX: paraDx === 0 ? 0 : Math.max(16 - baseX, Math.min(larguraTela - 16 - baseX - width, paraDx))
    readonly property real offY: paraDy === 0 ? 0 : Math.max(16 - baseY, Math.min(alturaTela - 16 - baseY - height, paraDy))
    readonly property real baseX: instancia.x * larguraTela
    readonly property real baseY: instancia.y * alturaTela
    property bool editando
    property bool pausado
    property bool interativo: true
    property real larguraTela
    property real alturaTela
    property real cardScale: 1

    readonly property var tipo: Widgets.byType[instancia.tipo]
    readonly property bool selectedId: editando && Widgets.selectedId === instancia.id
    readonly property bool inSelection: editando && Widgets.selecao.includes(instancia.id)
    readonly property bool carried: inSelection && Widgets.dragSource !== "" && Widgets.dragSource !== instancia.id
    readonly property real escala: resizing ? liveScale : (instancia.escala ?? 1)
    readonly property var celula: tipo?.celula ?? null
    readonly property real ajuste: celula && content.item ? Math.min(1, celula[0] / Math.max(1, content.item.implicitWidth), celula[1] / Math.max(1, content.item.implicitHeight)) : 1
    readonly property real effectiveScale: escala * ajuste
    readonly property real baseWidth: content.width * ajuste
    readonly property real baseHeight: content.height * ajuste
    readonly property real visibleWidth: baseWidth * escala
    readonly property real visibleHeight: baseHeight * escala
    readonly property alias areaClique: area

    property bool resizing: false
    property real liveScale: 1
    property real pivoX: 0.5
    property real pivoY: 0.5
    readonly property real centerDx: resizing ? baseWidth * ((instancia.escala ?? 1) - liveScale) * pivoX : 0
    readonly property real centerDy: resizing ? baseHeight * ((instancia.escala ?? 1) - liveScale) * pivoY : 0
    function recordSize(): void {
        if (content.width <= 0 || larguraTela <= 0)
            return;
        Widgets.sizes = Object.assign({}, Widgets.sizes, {
            [instanceId]: {
                w: baseWidth,
                h: baseHeight,
                tw: larguraTela,
                th: alturaTela
            }
        });
    }
    onLarguraTelaChanged: recordSize()
    onAlturaTelaChanged: recordSize()

    readonly property bool scaled: Math.abs(effectiveScale - 1) > 0.01
    onScaledChanged: nitidez.schedule()
    QtObject {
        id: nitidez

        property var originals: new Map()
        property var watched: []

        function schedule() {
            timerNitidez.restart();
        }

        function aplicar(item) {
            if (!item)
                return;
            if (item.renderType !== undefined && (item instanceof Text || item instanceof TextInput || item instanceof TextEdit)) {
                if (root.scaled) {
                    if (!originals.has(item))
                        originals.set(item, {
                            renderType: item.renderType
                        });
                    if (item.renderType !== Text.CurveRendering)
                        item.renderType = Text.CurveRendering;
                } else if (originals.has(item)) {
                    item.renderType = originals.get(item).renderType;
                }
            }
            if (item !== content && item.layer && item.layer.enabled) {
                if (root.scaled) {
                    const it = item;
                    it.layer.textureSize = Qt.binding(() => Qt.size(Math.ceil(it.width * root.effectiveScale * root.dpr), Math.ceil(it.height * root.effectiveScale * root.dpr)));
                } else {
                    item.layer.textureSize = Qt.size(0, 0);
                }
            }
            if (root.scaled && watched.indexOf(item) < 0) {
                watched.push(item);
                item.childrenChanged.connect(schedule);
            }
            const filhos = item.children;
            for (let i = 0; i < filhos.length; i++)
                aplicar(filhos[i]);
        }
    }
    readonly property real dpr: Screen.devicePixelRatio || 1
    Timer {
        id: timerNitidez

        interval: 50
        onTriggered: if (content.item && (root.scaled || nitidez.originals.size > 0))
            nitidez.aplicar(content.item)
    }

    readonly property var aparencia: instancia.opcoes?.aparencia ?? ({})
    readonly property real opacidade: aparencia.opacidade ?? 1
    readonly property bool desfoque: aparencia.desfoque ?? false
    readonly property string cor: aparencia.cor ?? ""
    readonly property bool sombra: aparencia.sombra ?? false
    readonly property bool invertido: aparencia.invertido ?? false
    readonly property bool noBg: aparencia.fundo === "nenhum"
    readonly property bool ehCael: (tipo?.arquivo ?? "").startsWith("caelestia/")
    readonly property bool locked: aparencia.locked ?? false
    readonly property color pickedColor: {
        switch (cor) {
        case "primaria":
            return Colours.palette.m3primary;
        case "secundaria":
            return Colours.palette.m3secondary;
        case "terciaria":
            return Colours.palette.m3tertiary;
        case "branco":
            return "#ffffff";
        case "preto":
            return "#101010";
        }
        return "transparent";
    }

    function imantar(px: real, py: real): var {
        const alcance = 24, slack = Widgets.snapGap;
        const w = width, h = height;
        let bestX = null, distX = alcance, melhorY = null, distY = alcance, reguaX = null, reguaY = null;
        for (const o of parent.children) {
            if (o === root || o.instanceId === undefined || !o.visible || o.width <= 0)
                continue;
            if (root.inSelection && o.inSelection)
                continue;
            const ox = o.baseX, oy = o.baseY, ow = o.width, oh = o.height;
            const crossesY = py < oy + oh + alcance && py + h > oy - alcance;
            const crossesX = px < ox + ow + alcance && px + w > ox - alcance;
            const candX = crossesY ? [[ox + ow + slack, ox + ow, slack], [ox - slack - w, ox, slack], [ox, ox, 0], [ox + ow - w, ox + ow, 0]] : [];
            const candY = crossesX ? [[oy + oh + slack, oy + oh, slack], [oy - slack - h, oy, slack], [oy, oy, 0], [oy + oh - h, oy + oh, 0]] : [];
            for (const c of candX)
                if (Math.abs(c[0] - px) < distX) {
                    distX = Math.abs(c[0] - px);
                    bestX = c[0];
                    reguaX = {
                        x1: c[1],
                        x2: c[1],
                        y1: Math.min(py, oy),
                        y2: Math.max(py + h, oy + oh),
                        slack: c[2]
                    };
                }
            for (const c of candY)
                if (Math.abs(c[0] - py) < distY) {
                    distY = Math.abs(c[0] - py);
                    melhorY = c[0];
                    reguaY = {
                        y1: c[1],
                        y2: c[1],
                        x1: Math.min(px, ox),
                        x2: Math.max(px + w, ox + ow),
                        slack: c[2]
                    };
                }
        }
        return {
            x: bestX,
            y: melhorY,
            reguas: [reguaX, reguaY].filter(r => r)
        };
    }

    function updateRulers(): void {
        if (!arrastando.active || arrastando.droppedWithShift || Widgets.multiple) {
            if (Widgets.reguas.length)
                Widgets.reguas = [];
            return;
        }
        Widgets.reguas = imantar(x, y).reguas;
    }

    function grade(v: real): real {
        return Math.round(v / 10) * 10;
    }

    Binding on x {
        when: !arrastando.active
        value: Math.round(root.baseX + root.offX + root.centerDx + (root.carried ? Widgets.dragDx : 0))
    }
    Binding on y {
        when: !arrastando.active
        value: Math.round(root.baseY + root.offY + root.centerDy + (root.carried ? Widgets.dragDy : 0))
    }

    property bool pronto: false
    property bool sliding: false

    function slide(): void {
        sliding = true;
        slideEnd.restart();
    }

    Timer {
        id: slideEnd

        interval: 320
        onTriggered: root.sliding = false
    }

    Timer {
        running: true
        interval: 600
        onTriggered: root.pronto = true
    }

    Behavior on x {
        enabled: root.sliding && !arrastando.active

        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        enabled: root.sliding && !arrastando.active

        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    width: visibleWidth
    height: visibleHeight
    z: arrastando.active || resizing || carried ? 10 : selectedId ? 5 : 0

    Item {
        id: area

        anchors.fill: parent
    }

    property real entrada: 0
    readonly property int ordem: Math.max(0, Widgets.instancias.findIndex(i => i.id === instanceId))

    SequentialAnimation {
        id: enterAnim

        PauseAnimation {
            duration: Math.min(1400, 450 + root.ordem * 80)
        }

        Anim {
            target: root
            property: "entrada"
            to: 1
            type: Anim.DefaultSpatial
        }
    }

    Timer {
        running: true
        interval: 1600
        onTriggered: if (root.entrada === 0 && !enterAnim.running)
            enterAnim.start()
    }

    Connections {
        target: content

        function onStatusChanged(): void {
            if (content.status === Loader.Ready && root.entrada === 0 && !enterAnim.running)
                enterAnim.start();
        }
    }

    Item {
        id: painting

        readonly property real slack: 24

        opacity: Math.min(1, root.entrada * 1.6)
        scale: Sunrice.reducedMotion ? 1 : 0.86 + 0.14 * root.entrada

        x: -slack
        y: -slack
        width: root.width + slack * 2
        height: root.height + slack * 2
        layer.enabled: root.invertido
        layer.effect: ShaderEffect {
            fragmentShader: Qt.resolvedUrl("shaders/invertLightness.frag.qsb")
        }

        RectangularShadow {
            anchors.fill: parent
            anchors.margins: painting.slack
            visible: root.sombra
            radius: (root.aparencia.radiusValue ?? Tokens.rounding.extraLarge) * root.escala
            blur: 18
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Colours.palette.m3shadow, 0.5)
            cached: true
        }

        StyledRect {
            anchors.fill: parent
            anchors.margins: painting.slack
            visible: root.desfoque
            radius: (root.aparencia.radiusValue ?? Tokens.rounding.large) * root.escala
            color: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.tPalette.m3surface
            opacity: GlobalConfig.appearance.pitchBlack ? 1 : (Colours.transparency.enabled ? Colours.transparency.base : 1)
        }

        Item {
            id: crop

            anchors.fill: parent
            layer.enabled: root.noBg && !root.ehCael
            layer.textureSize: Qt.size(Math.ceil(width * root.dpr), Math.ceil(height * root.dpr))
            layer.effect: ShaderEffect {
                property vector4d fundo: {
                    const c = IIWCS.WidgetColorScheme.cardBgColor;
                    return Qt.vector4d(c.r, c.g, c.b, c.a);
                }
                fragmentShader: Qt.resolvedUrl("shaders/removeBackground.frag.qsb")
            }

        Loader {
            id: content

            x: painting.slack
            y: painting.slack
            onWidthChanged: root.recordSize()
            onHeightChanged: root.recordSize()
            width: root.celula ? root.celula[0] / root.ajuste : (item?.implicitWidth ?? 0)
            height: root.celula ? root.celula[1] / root.ajuste : (item?.implicitHeight ?? 0)
            transformOrigin: Item.TopLeft
            scale: root.effectiveScale
            asynchronous: true
            enabled: !root.editando && root.interativo
            opacity: root.opacidade
            layer.enabled: root.cor !== ""
            layer.textureSize: root.scaled ? Qt.size(Math.ceil(width * root.effectiveScale * root.dpr), Math.ceil(height * root.effectiveScale * root.dpr)) : Qt.size(0, 0)
            layer.effect: MultiEffect {
                colorization: root.cor !== "" ? (root.aparencia.intensidade ?? 0.8) : 0
                colorizationColor: root.pickedColor
            }

            Component.onCompleted: setSource(Qt.resolvedUrl(`types/${root.tipo.arquivo}`), {
                widgetInstance: root.instancia,
                paused: Qt.binding(() => root.pausado)
            })

            Binding {
                target: content.item
                when: content.status === Loader.Ready
                property: "widgetInstance"
                value: root.instancia
            }

            Binding {
                target: content.item
                when: content.status === Loader.Ready
                property: "isDragging"
                value: arrastando.active
            }

            onStatusChanged: {
                if (status === Loader.Error)
                    console.warn("Widgets: não carregou", root.tipo.arquivo);
                else if (status === Loader.Ready)
                    nitidez.schedule();
            }
        }
        }
    }

    StyledRect {
        anchors.fill: parent
        anchors.margins: -4
        visible: root.editando
        color: arrastando.active || root.carried ? Qt.alpha(Colours.palette.m3primary, 0.12) : root.inSelection ? Qt.alpha(Colours.palette.m3primary, 0.06) : "transparent"
        radius: Tokens.rounding.medium
        border.width: (root.inSelection || arrastando.active ? 3 : 2) / root.cardScale
        border.color: arrastando.active || root.inSelection ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, hoverFrame.hovered ? 0.7 : 0.35)
    }

    StyledRect {
        id: newRing

        anchors.fill: parent
        anchors.margins: -8
        visible: opacity > 0
        opacity: 0
        color: "transparent"
        radius: Tokens.rounding.large
        border.width: 3
        border.color: Colours.palette.m3primary

        SequentialAnimation {
            running: Widgets.recente === root.instancia.id
            loops: 2
            alwaysRunToEnd: true
            onStopped: newRing.opacity = 0

            NumberAnimation {
                target: newRing
                property: "opacity"
                to: 1
                duration: 280
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: newRing
                property: "opacity"
                to: 0
                duration: 520
                easing.type: Easing.InQuad
            }
        }
    }

    readonly property real guideSlack: 16
    readonly property bool centeredX: arrastando.active && !Widgets.gridActive && Math.abs(x + width / 2 - larguraTela / 2) < guideSlack
    readonly property bool centeredY: arrastando.active && !Widgets.gridActive && Math.abs(y + height / 2 - alturaTela / 2) < guideSlack

    onCenteredXChanged: Widgets.guideX = centeredX ? 0.5 : -1
    onCenteredYChanged: Widgets.guideY = centeredY ? 0.5 : -1

    DragHandler {
        id: arrastando

        enabled: root.editando && !root.locked
        target: root
        cursorShape: Qt.ClosedHandCursor
        grabPermissions: PointerHandler.CanTakeOverFromAnything
        property bool droppedWithShift: false
        onCentroidChanged: if (active)
            droppedWithShift = (centroid.modifiers & Qt.ShiftModifier) !== 0
        readonly property bool grouped: Widgets.dragSource === root.instancia.id
        function endGroup(x: real, y: real): void {
            const dx = (x - root.baseX - root.offX) / root.larguraTela;
            const dy = (y - root.baseY - root.offY) / root.alturaTela;
            const ids = [...Widgets.selecao];
            Widgets.dragSource = "";
            Widgets.dragDx = 0;
            Widgets.dragDy = 0;
            Widgets.moveGroup(ids, dx, dy);
        }
        onActiveChanged: {
            if (active) {
                Widgets.selectedId = root.instancia.id;
                if (Widgets.multiple && Widgets.selecao.includes(root.instancia.id)) {
                    Widgets.dragDx = 0;
                    Widgets.dragDy = 0;
                    Widgets.dragSource = root.instancia.id;
                }
                return;
            }
            Widgets.reguas = [];
            const group = grouped;
            if (arrastando.droppedWithShift) {
                Widgets.guideX = -1;
                Widgets.guideY = -1;
                if (group)
                    endGroup(Math.round(root.x), Math.round(root.y));
                else
                    Widgets.mover(root.instancia.id, Math.round(root.x) / root.larguraTela, Math.round(root.y) / root.alturaTela);
                return;
            }
            let x = root.centeredX ? root.larguraTela / 2 - root.width / 2 : root.grade(root.x);
            let y = root.centeredY ? root.alturaTela / 2 - root.height / 2 : root.grade(root.y);
            if (Widgets.gridActive) {
                const p = Widgets.snapToGrid(root.x, root.y, root.larguraTela, root.alturaTela);
                x = p.x;
                y = p.y;
            }
            const ima = root.imantar(root.x, root.y);
            if (ima.x !== null)
                x = ima.x;
            if (ima.y !== null)
                y = ima.y;
            Widgets.guideX = -1;
            Widgets.guideY = -1;
            root.slide();
            if (group)
                endGroup(x, y);
            else
                Widgets.mover(root.instancia.id, x / root.larguraTela, y / root.alturaTela);
        }
    }

    onXChanged: {
        if (arrastando.active && arrastando.grouped)
            Widgets.dragDx = x - root.baseX - root.offX;
        if (arrastando.active)
            updateRulers();
    }
    onYChanged: {
        if (arrastando.active && arrastando.grouped)
            Widgets.dragDy = y - root.baseY - root.offY;
        if (arrastando.active)
            updateRulers();
    }

    TapHandler {
        id: tap

        enabled: root.editando
        onTapped: {
            if (tap.point.modifiers & (Qt.ControlModifier | Qt.ShiftModifier))
                Widgets.toggleSelection(root.instancia.id);
            else
                Widgets.selecionar([root.instancia.id], root.instancia.id);
            Editor.secao = "widgets";
        }
        onDoubleTapped: Widgets.bringToFront(root.instancia.id)
    }

    HoverHandler {
        id: hoverFrame

        enabled: root.editando
        cursorShape: root.locked ? Qt.PointingHandCursor : Qt.OpenHandCursor
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.top
        anchors.bottomMargin: Tokens.spacing.small / root.cardScale
        visible: root.editando && (root.selectedId || hoverFrame.hovered || hoverControls.hovered || root.hoveredCorner)
        transformOrigin: Item.BottomRight
        scale: 1 / root.cardScale
        spacing: Tokens.spacing.extraSmall

        HoverHandler {
            id: hoverControls
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.tipo?.nome ?? ""
            color: "white"
            font: Tokens.font.label.medium
            style: Text.Outline
            styleColor: Qt.alpha("black", 0.4)
            rightPadding: Tokens.padding.small
        }

        IconButton {
            icon: "content_copy"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id);
                Widgets.batched(() => ids.forEach(i => Widgets.duplicate(i)));
            }
        }

        IconButton {
            icon: root.noBg ? "layers_clear" : "layers"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: !root.noBg
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id), v = root.noBg ? "padrao" : "nenhum";
                Widgets.batched(() => ids.forEach(i => Widgets.setAppearance(i, {
                                fundo: v
                            })));
            }
        }

        IconButton {
            icon: root.locked ? "lock" : "lock_open"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: root.locked
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id), v = !root.locked;
                Widgets.batched(() => ids.forEach(i => Widgets.setAppearance(i, {
                                locked: v
                            })));
            }
        }

        IconButton {
            icon: "contrast"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: root.invertido
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id), v = !root.invertido;
                Widgets.batched(() => ids.forEach(i => Widgets.setAppearance(i, {
                                invertido: v
                            })));
            }
        }

        IconButton {
            icon: "close"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            inactiveColour: Colours.palette.m3errorContainer
            inactiveOnColour: Colours.palette.m3onErrorContainer
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id);
                Widgets.batched(() => ids.forEach(i => Widgets.remover(i)));
            }
        }
    }

    property bool hoveredCorner: false

    Repeater {
        model: [
            {
                sx: -1,
                sy: -1
            },
            {
                sx: 1,
                sy: -1
            },
            {
                sx: -1,
                sy: 1
            },
            {
                sx: 1,
                sy: 1
            }
        ]

        Item {
            id: quina

            required property var modelData
            readonly property real lado: 28 / root.cardScale

            x: (modelData.sx > 0 ? root.width : 0) - lado / 2
            y: (modelData.sy > 0 ? root.height : 0) - lado / 2
            width: lado
            height: lado
            z: 20
            visible: root.editando && !root.locked

            HoverHandler {
                id: pairarQuina

                cursorShape: quina.modelData.sx === quina.modelData.sy ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                onHoveredChanged: root.hoveredCorner = hovered
            }

            DragHandler {
                id: pull

                property real initial: 1

                target: null
                grabPermissions: PointerHandler.CanTakeOverFromAnything
                onActiveChanged: {
                    if (active) {
                        initial = root.instancia.escala ?? 1;
                        root.pivoX = quina.modelData.sx > 0 ? 0 : 1;
                        root.pivoY = quina.modelData.sy > 0 ? 0 : 1;
                        root.liveScale = initial;
                        root.resizing = true;
                    } else {
                        Widgets.escalar(root.instancia.id, Math.round(root.liveScale * 20) / 20, root.pivoX, root.pivoY);
                        root.resizing = false;
                    }
                }
                onTranslationChanged: {
                    if (!active || content.width <= 0)
                        return;
                    const w0 = Math.max(1, root.baseWidth * initial);
                    const h0 = Math.max(1, root.baseHeight * initial);
                    const f = 1 + (quina.modelData.sx * translation.x / w0 + quina.modelData.sy * translation.y / h0) / 2;
                    root.liveScale = Math.max(0.4, Math.min(3, initial * f));
                }
            }
        }
    }
}
