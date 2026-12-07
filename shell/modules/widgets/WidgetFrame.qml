pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.widgets.ii as IIWCS

Item {
    id: root

    required property string instanceId
    readonly property var current: Widgets.instancias.find(i => i.id === instanceId) ?? null
    property var last: current ?? ({
            id: instanceId,
            tipo: ""
        })
    readonly property var instance: current ?? last
    property real prevScale: 1
    onCurrentChanged: {
        const scaleOnly = current && (current.escala ?? 1) !== prevScale;
        if (current) {
            last = current;
            prevScale = current.escala ?? 1;
        }
        if (ready && !scaleOnly)
            slide();
    }
    property real shiftX: 0
    property real shiftY: 0
    readonly property real offX: shiftX === 0 ? 0 : Math.max(16 - baseX, Math.min(screenWidth - 16 - baseX - width, shiftX))
    readonly property real offY: shiftY === 0 ? 0 : Math.max(16 - baseY, Math.min(screenHeight - 16 - baseY - height, shiftY))
    readonly property real baseX: instance.x * screenWidth
    readonly property real baseY: instance.y * screenHeight
    property bool editing
    property bool paused
    property bool interactive: true
    property real screenWidth
    property real screenHeight
    property real cardScale: 1

    readonly property var entry: Widgets.byType[instance.tipo]
    readonly property bool selected: editing && Widgets.selectedId === instance.id
    readonly property bool inSelection: editing && Widgets.selecao.includes(instance.id)
    readonly property bool carried: inSelection && Widgets.dragSource !== "" && Widgets.dragSource !== instance.id
    readonly property bool sized: entry?.sized ?? false
    property rect liveBox
    readonly property rect box: resizing && sized ? liveBox : Qt.rect(instance.x, instance.y, instance.w ?? entry?.tamanho?.[0] ?? 0.5, instance.h ?? entry?.tamanho?.[1] ?? 0.25)
    readonly property real zoom: sized ? 1 : resizing ? liveScale : (instance.escala ?? 1)
    readonly property var cell: entry?.celula ?? null
    readonly property real adjust: cell && content.item ? Math.min(1, cell[0] / Math.max(1, content.item.implicitWidth), cell[1] / Math.max(1, content.item.implicitHeight)) : 1
    readonly property real effectiveScale: zoom * adjust
    readonly property real baseWidth: content.width * adjust
    readonly property real baseHeight: content.height * adjust
    readonly property real visibleWidth: baseWidth * zoom
    readonly property real visibleHeight: baseHeight * zoom
    readonly property alias hitArea: area

    property bool resizing: false
    property real liveScale: 1
    property real pivotX: 0.5
    property real pivotY: 0.5
    readonly property real centerDx: !resizing ? 0 : sized ? (liveBox.x - instance.x) * screenWidth : baseWidth * ((instance.escala ?? 1) - liveScale) * pivotX
    readonly property real centerDy: !resizing ? 0 : sized ? (liveBox.y - instance.y) * screenHeight : baseHeight * ((instance.escala ?? 1) - liveScale) * pivotY
    function recordSize(): void {
        if (content.width <= 0 || screenWidth <= 0)
            return;
        Widgets.sizes = Object.assign({}, Widgets.sizes, {
            [instanceId]: {
                w: baseWidth,
                h: baseHeight,
                tw: screenWidth,
                th: screenHeight
            }
        });
    }
    onScreenWidthChanged: recordSize()
    onScreenHeightChanged: recordSize()

    readonly property bool scaled: Math.abs(effectiveScale - 1) > 0.01
    onScaledChanged: sharpener.schedule()
    QtObject {
        id: sharpener

        property var originals: new Map()
        property var watched: []

        function schedule() {
            sharpenTimer.restart();
        }

        function apply(item) {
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
            const kids = item.children;
            for (let i = 0; i < kids.length; i++)
                apply(kids[i]);
        }
    }
    readonly property real dpr: Screen.devicePixelRatio || 1
    Timer {
        id: sharpenTimer

        interval: 50
        onTriggered: if (content.item && (root.scaled || sharpener.originals.size > 0))
            sharpener.apply(content.item)
    }

    readonly property var aparencia: instance.opcoes?.aparencia ?? ({})
    readonly property real lookOpacity: aparencia.opacidade ?? 1
    readonly property bool blurred: aparencia.desfoque ?? false
    readonly property string tint: aparencia.cor ?? ""
    readonly property bool shadowed: aparencia.sombra ?? false
    readonly property bool inverted: aparencia.invertido ?? false
    readonly property bool noBg: aparencia.fundo === "nenhum"
    readonly property bool isCaelestia: (entry?.arquivo ?? "").startsWith("caelestia/")
    readonly property bool locked: aparencia.locked ?? false
    readonly property color pickedColor: {
        switch (tint) {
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

    function snapTo(px: real, py: real): var {
        const reach = 24, slack = Widgets.snapGap;
        const w = width, h = height;
        let bestX = null, distX = reach, melhorY = null, distY = reach, reguaX = null, reguaY = null;
        for (const o of parent.children) {
            if (o === root || o.instanceId === undefined || !o.visible || o.width <= 0)
                continue;
            if (root.inSelection && o.inSelection)
                continue;
            const ox = o.baseX, oy = o.baseY, ow = o.width, oh = o.height;
            const crossesY = py < oy + oh + reach && py + h > oy - reach;
            const crossesX = px < ox + ow + reach && px + w > ox - reach;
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
        if (!dragging.active || dragging.droppedWithShift || Widgets.multiple) {
            if (Widgets.reguas.length)
                Widgets.reguas = [];
            return;
        }
        Widgets.reguas = snapTo(x, y).reguas;
    }

    function gridSnap(v: real): real {
        return Math.round(v / 10) * 10;
    }

    Binding on x {
        when: !dragging.active
        value: Math.round(root.baseX + root.offX + root.centerDx + (root.carried ? Widgets.dragDx : 0))
    }
    Binding on y {
        when: !dragging.active
        value: Math.round(root.baseY + root.offY + root.centerDy + (root.carried ? Widgets.dragDy : 0))
    }

    property bool ready: false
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
        onTriggered: root.ready = true
    }

    Behavior on x {
        enabled: root.sliding && !dragging.active

        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        enabled: root.sliding && !dragging.active

        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    width: visibleWidth
    height: visibleHeight
    z: dragging.active || resizing || carried ? 10 : selected ? 5 : 0

    Item {
        id: area

        anchors.fill: parent
    }

    property real appear: 0
    readonly property int order: Math.max(0, Widgets.instancias.findIndex(i => i.id === instanceId))

    SequentialAnimation {
        id: enterAnim

        PauseAnimation {
            duration: Math.min(1400, 450 + root.order * 80)
        }

        Anim {
            target: root
            property: "appear"
            to: 1
            type: Anim.DefaultSpatial
        }
    }

    Timer {
        running: true
        interval: 1600
        onTriggered: if (root.appear === 0 && !enterAnim.running)
            enterAnim.start()
    }

    Connections {
        target: content

        function onStatusChanged(): void {
            if (content.status === Loader.Ready && root.appear === 0 && !enterAnim.running)
                enterAnim.start();
        }
    }

    Item {
        id: painting

        readonly property real slack: 24

        opacity: Math.min(1, root.appear * 1.6)
        scale: Sunrice.reducedMotion ? 1 : 0.86 + 0.14 * root.appear

        x: -slack
        y: -slack
        width: root.width + slack * 2
        height: root.height + slack * 2
        layer.enabled: root.inverted
        layer.effect: ShaderEffect {
            fragmentShader: Qt.resolvedUrl("shaders/invertLightness.frag.qsb")
        }

        RectangularShadow {
            anchors.fill: parent
            anchors.margins: painting.slack
            visible: root.shadowed
            radius: (root.aparencia.radiusValue ?? Tokens.rounding.extraLarge) * root.zoom
            blur: 18
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Colours.palette.m3shadow, 0.5)
            cached: true
        }

        StyledRect {
            anchors.fill: parent
            anchors.margins: painting.slack
            visible: root.blurred
            radius: (root.aparencia.radiusValue ?? Tokens.rounding.large) * root.zoom
            color: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.tPalette.m3surface
            opacity: GlobalConfig.appearance.pitchBlack ? 1 : (Colours.transparency.enabled ? Colours.transparency.base : 1)
        }

        Item {
            id: crop

            anchors.fill: parent
            layer.enabled: root.noBg && !root.isCaelestia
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
            width: root.sized ? root.box.width * root.screenWidth : root.cell ? root.cell[0] / root.adjust : (item?.implicitWidth ?? 0)
            height: root.sized ? root.box.height * root.screenHeight : root.cell ? root.cell[1] / root.adjust : (item?.implicitHeight ?? 0)
            transformOrigin: Item.TopLeft
            scale: root.effectiveScale
            asynchronous: true
            enabled: !root.editing && root.interactive
            opacity: root.lookOpacity
            layer.enabled: root.tint !== ""
            layer.textureSize: root.scaled ? Qt.size(Math.ceil(width * root.effectiveScale * root.dpr), Math.ceil(height * root.effectiveScale * root.dpr)) : Qt.size(0, 0)
            layer.effect: MultiEffect {
                colorization: root.tint !== "" ? (root.aparencia.intensidade ?? 0.8) : 0
                colorizationColor: root.pickedColor
            }

            Component.onCompleted: setSource(Qt.resolvedUrl(`types/${root.entry.arquivo}`), {
                widgetInstance: root.instance,
                paused: Qt.binding(() => root.paused)
            })

            Binding {
                target: content.item
                when: content.status === Loader.Ready
                property: "widgetInstance"
                value: root.instance
            }

            Binding {
                target: content.item
                when: content.status === Loader.Ready
                property: "isDragging"
                value: dragging.active
            }

            onStatusChanged: {
                if (status === Loader.Error)
                    console.warn("Widgets: failed to load", root.entry.arquivo);
                else if (status === Loader.Ready)
                    sharpener.schedule();
            }
        }
        }
    }

    StyledRect {
        anchors.fill: parent
        anchors.margins: -4
        visible: root.editing
        color: dragging.active || root.carried ? Qt.alpha(Colours.palette.m3primary, 0.12) : root.inSelection ? Qt.alpha(Colours.palette.m3primary, 0.06) : "transparent"
        radius: Tokens.rounding.medium
        border.width: (root.inSelection || dragging.active ? 3 : 2) / root.cardScale
        border.color: dragging.active || root.inSelection ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, hoverFrame.hovered ? 0.7 : 0.35)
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
            running: Widgets.recente === root.instance.id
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
    readonly property bool centeredX: dragging.active && !Widgets.gridActive && Math.abs(x + width / 2 - screenWidth / 2) < guideSlack
    readonly property bool centeredY: dragging.active && !Widgets.gridActive && Math.abs(y + height / 2 - screenHeight / 2) < guideSlack

    onCenteredXChanged: Widgets.guideX = centeredX ? 0.5 : -1
    onCenteredYChanged: Widgets.guideY = centeredY ? 0.5 : -1

    DragHandler {
        id: dragging

        enabled: root.editing && !root.locked
        target: root
        cursorShape: Qt.ClosedHandCursor
        grabPermissions: PointerHandler.CanTakeOverFromAnything
        property bool droppedWithShift: false
        onCentroidChanged: if (active)
            droppedWithShift = (centroid.modifiers & Qt.ShiftModifier) !== 0
        readonly property bool grouped: Widgets.dragSource === root.instance.id
        function endGroup(x: real, y: real): void {
            const dx = (x - root.baseX - root.offX) / root.screenWidth;
            const dy = (y - root.baseY - root.offY) / root.screenHeight;
            const ids = [...Widgets.selecao];
            Widgets.dragSource = "";
            Widgets.dragDx = 0;
            Widgets.dragDy = 0;
            Widgets.moveGroup(ids, dx, dy);
        }
        onActiveChanged: {
            if (active) {
                Widgets.selectedId = root.instance.id;
                if (Widgets.multiple && Widgets.selecao.includes(root.instance.id)) {
                    Widgets.dragDx = 0;
                    Widgets.dragDy = 0;
                    Widgets.dragSource = root.instance.id;
                }
                return;
            }
            Widgets.reguas = [];
            const group = grouped;
            if (dragging.droppedWithShift) {
                Widgets.guideX = -1;
                Widgets.guideY = -1;
                if (group)
                    endGroup(Math.round(root.x), Math.round(root.y));
                else
                    Widgets.mover(root.instance.id, Math.round(root.x) / root.screenWidth, Math.round(root.y) / root.screenHeight);
                return;
            }
            let x = root.centeredX ? root.screenWidth / 2 - root.width / 2 : root.gridSnap(root.x);
            let y = root.centeredY ? root.screenHeight / 2 - root.height / 2 : root.gridSnap(root.y);
            if (Widgets.gridActive) {
                const p = Widgets.snapToGrid(root.x, root.y, root.screenWidth, root.screenHeight);
                x = p.x;
                y = p.y;
            }
            const snap = root.snapTo(root.x, root.y);
            if (snap.x !== null)
                x = snap.x;
            if (snap.y !== null)
                y = snap.y;
            Widgets.guideX = -1;
            Widgets.guideY = -1;
            root.slide();
            if (group)
                endGroup(x, y);
            else
                Widgets.mover(root.instance.id, x / root.screenWidth, y / root.screenHeight);
        }
    }

    onXChanged: {
        if (dragging.active && dragging.grouped)
            Widgets.dragDx = x - root.baseX - root.offX;
        if (dragging.active)
            updateRulers();
    }
    onYChanged: {
        if (dragging.active && dragging.grouped)
            Widgets.dragDy = y - root.baseY - root.offY;
        if (dragging.active)
            updateRulers();
    }

    TapHandler {
        id: tap

        enabled: root.editing
        onTapped: {
            if (tap.point.modifiers & (Qt.ControlModifier | Qt.ShiftModifier))
                Widgets.toggleSelection(root.instance.id);
            else
                Widgets.selecionar([root.instance.id], root.instance.id);
        }
        onDoubleTapped: Widgets.bringToFront(root.instance.id)
    }

    HoverHandler {
        id: hoverFrame

        enabled: root.editing
        cursorShape: root.locked ? Qt.PointingHandCursor : Qt.OpenHandCursor
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.top
        anchors.bottomMargin: Tokens.spacing.small / root.cardScale
        visible: root.editing && (root.selected || hoverFrame.hovered || hoverControls.hovered || root.hoveredCorner)
        transformOrigin: Item.BottomRight
        scale: 1 / root.cardScale
        spacing: Tokens.spacing.extraSmall

        HoverHandler {
            id: hoverControls
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.entry?.nome ?? ""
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
                const ids = Widgets.alvos(root.instance.id);
                Widgets.batched(() => ids.forEach(i => Widgets.duplicate(i)));
            }
        }

        IconButton {
            icon: root.noBg ? "layers_clear" : "layers"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: !root.noBg
            onClicked: {
                const ids = Widgets.alvos(root.instance.id), v = root.noBg ? "padrao" : "nenhum";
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
                const ids = Widgets.alvos(root.instance.id), v = !root.locked;
                Widgets.batched(() => ids.forEach(i => Widgets.setAppearance(i, {
                                locked: v
                            })));
            }
        }

        IconButton {
            icon: "contrast"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: root.inverted
            onClicked: {
                const ids = Widgets.alvos(root.instance.id), v = !root.inverted;
                Widgets.batched(() => ids.forEach(i => Widgets.setAppearance(i, {
                                inverted: v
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
                const ids = Widgets.alvos(root.instance.id);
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
            id: corner

            required property var modelData
            readonly property real handleSize: 28 / root.cardScale

            x: (modelData.sx > 0 ? root.width : 0) - handleSize / 2
            y: (modelData.sy > 0 ? root.height : 0) - handleSize / 2
            width: handleSize
            height: handleSize
            z: 20
            visible: root.editing && !root.locked

            HoverHandler {
                cursorShape: corner.modelData.sx === corner.modelData.sy ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                onHoveredChanged: root.hoveredCorner = hovered
            }

            DragHandler {
                id: pull

                property real initial: 1

                target: null
                grabPermissions: PointerHandler.CanTakeOverFromAnything
                property rect start

                onActiveChanged: {
                    if (root.sized) {
                        if (active) {
                            start = root.box;
                            root.liveBox = start;
                            root.resizing = true;
                        } else {
                            Widgets.resize(root.instance.id, root.liveBox.x, root.liveBox.y, root.liveBox.width, root.liveBox.height);
                            root.resizing = false;
                        }
                        return;
                    }
                    if (active) {
                        initial = root.instance.escala ?? 1;
                        root.pivotX = corner.modelData.sx > 0 ? 0 : 1;
                        root.pivotY = corner.modelData.sy > 0 ? 0 : 1;
                        root.liveScale = initial;
                        root.resizing = true;
                    } else {
                        Widgets.escalar(root.instance.id, Math.round(root.liveScale * 20) / 20, root.pivotX, root.pivotY);
                        root.resizing = false;
                    }
                }
                onTranslationChanged: {
                    if (!active)
                        return;
                    if (root.sized) {
                        const dx = translation.x / root.screenWidth, dy = translation.y / root.screenHeight;
                        const min = 0.04;
                        let x = start.x, y = start.y, w = start.width, h = start.height;
                        if (corner.modelData.sx > 0)
                            w = Math.max(min, Math.min(1 - x, w + dx));
                        else {
                            const nx = Math.max(0, Math.min(x + w - min, x + dx));
                            w += x - nx;
                            x = nx;
                        }
                        if (corner.modelData.sy > 0)
                            h = Math.max(min, Math.min(1 - y, h + dy));
                        else {
                            const ny = Math.max(0, Math.min(y + h - min, y + dy));
                            h += y - ny;
                            y = ny;
                        }
                        root.liveBox = Qt.rect(x, y, w, h);
                        return;
                    }
                    if (content.width <= 0)
                        return;
                    const w0 = Math.max(1, root.baseWidth * initial);
                    const h0 = Math.max(1, root.baseHeight * initial);
                    const f = 1 + (corner.modelData.sx * translation.x / w0 + corner.modelData.sy * translation.y / h0) / 2;
                    root.liveScale = Math.max(0.4, Math.min(3, initial * f));
                }
            }
        }
    }
}
