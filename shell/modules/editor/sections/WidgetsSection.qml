pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

ColumnLayout {
    id: root

    required property Item panel

    property string category: ""
    readonly property string filterText: searchField.text.trim().toLowerCase()
    readonly property var entries: Widgets.catalog.filter(t => {
        if (filterText)
            return Tr.tr(t.nome).toLowerCase().includes(filterText) || t.nome.toLowerCase().includes(filterText) || (t.descricao ?? "").toLowerCase().includes(filterText) || (names[t.categoria] ?? "").toLowerCase().includes(filterText);
        return !category || t.categoria === category;
    })
    readonly property int isOnScreen: Widgets.doMonitor(panel.monitor).length

    readonly property var names: ({
            Clock: Tr.tr("Clocks"),
            Date: Tr.tr("Calendar"),
            Weather: Tr.tr("Weather"),
            Media: Tr.tr("Media"),
            System: Tr.tr("Quick toggles"),
            Resources: Tr.tr("Resources"),
            Utility: Tr.tr("Utilities"),
            Photo: Tr.tr("Photos"),
            Devices: Tr.tr("Devices"),
            People: Tr.tr("People")
        })
    readonly property var icons: ({
            Clock: "schedule",
            Date: "calendar_month",
            Weather: "partly_cloudy_day",
            Media: "music_note",
            System: "toggle_on",
            Resources: "memory",
            Utility: "construction",
            Photo: "image",
            Devices: "devices",
            People: "group"
        })

    property var dragged: null
    property Item dragSourceItem: null
    property point dragPos
    property size naturalSize
    readonly property bool dragging: dragged !== null
    readonly property bool overPanel: dragging && dragPos.x > panel.x

    function addCentered(entry: var, w: real, h: real): void {
        const W = panel.screenWidth, H = panel.screenHeight;
        const n = isOnScreen % 6;
        Widgets.adicionar(entry.id, panel.monitor, 0.5 - w / 2 / W + n * 0.02, 0.45 - h / 2 / H + n * 0.02);
    }

    function drop(entry: var, px: real, py: real): void {
        const W = panel.screenWidth, H = panel.screenHeight;
        const f = Editor.toCard(panel.monitor, W, H, px, py);
        Widgets.adicionar(entry.id, panel.monitor, f.x - naturalSize.width / 2 / W, f.y - naturalSize.height / 2 / H);
    }

    spacing: Tokens.spacing.medium

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        SearchBar {
            id: searchField

            Layout.fillWidth: true
            placeholderText: Tr.tr("Search %1 widgets").arg(Widgets.catalog.length)
        }

        StyledRect {
            implicitHeight: searchField.implicitHeight
            implicitWidth: counter.implicitWidth + Tokens.padding.large * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHigh

            StyledText {
                id: counter

                anchors.centerIn: parent
                text: Tr.tr("%1 on screen").arg(root.isOnScreen)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.large
            }
        }
    }

    // What is already on this screen: a chip per widget, to pick it on the desktop.
    Flickable {
        id: placedStrip

        readonly property var placed: Widgets.doMonitor(root.panel.monitor)

        Layout.fillWidth: true
        implicitHeight: 40
        visible: placed.length > 0
        contentWidth: placedRow.implicitWidth
        flickableDirection: Flickable.HorizontalFlick
        clip: true

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse
            onWheel: e => placedStrip.contentX = Math.max(0, Math.min(placedStrip.contentWidth - placedStrip.width, placedStrip.contentX - e.angleDelta.y / 2))
        }

        Row {
            id: placedRow

            spacing: Tokens.spacing.small

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                rightPadding: Tokens.spacing.extraSmall
                text: Tr.tr("On this screen")
                color: Editor.accent
                font: Tokens.font.label.large
            }

            Repeater {
                model: placedStrip.placed

                StyledRect {
                    id: placedChip

                    required property var modelData
                    readonly property var entry: Widgets.byType[modelData.tipo]

                    implicitHeight: 40
                    implicitWidth: placedChipRow.implicitWidth + Tokens.padding.large * 2
                    radius: Tokens.rounding.full
                    color: Colours.tPalette.m3surfaceContainerHigh

                    StateLayer {
                        onClicked: Widgets.selecionar([placedChip.modelData.id], placedChip.modelData.id)
                    }

                    Row {
                        id: placedChipRow

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: placedChip.entry?.icone ?? "widgets"
                            color: Editor.accent
                            fontStyle: Tokens.font.icon.small
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: placedChip.entry ? Tr.tr(placedChip.entry.nome) : placedChip.modelData.tipo
                            font: Tokens.font.label.large
                        }
                    }
                }
            }
        }
    }

    Flickable {
        id: categoryStrip

        Layout.fillWidth: true
        implicitHeight: 34
        opacity: root.filterText ? 0.4 : 1
        enabled: !root.filterText
        contentWidth: categoryRow.implicitWidth
        flickableDirection: Flickable.HorizontalFlick
        clip: true

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse
            onWheel: e => categoryStrip.contentX = Math.max(0, Math.min(categoryStrip.contentWidth - categoryStrip.width, categoryStrip.contentX - e.angleDelta.y / 2))
        }

        Row {
            id: categoryRow

            spacing: Tokens.spacing.small

        Repeater {
            model: ["", ...Widgets.categories]

            StyledRect {
                id: chip

                required property string modelData
                readonly property bool selected: root.category === modelData

                implicitHeight: 34
                implicitWidth: chipRow.implicitWidth + Tokens.padding.medium * 2
                radius: Tokens.rounding.full
                color: selected ? Colours.palette.m3secondaryContainer : "transparent"
                border.width: selected ? 0 : 1
                border.color: Colours.palette.m3outlineVariant

                StateLayer {
                    onClicked: {
                        root.category = chip.modelData;
                        grid.scrollTo(grid.originY, false);
                    }
                }

                Row {
                    id: chipRow

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: chip.modelData ? root.icons[chip.modelData] ?? "widgets" : "apps"
                        color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.small
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: chip.modelData ? (root.names[chip.modelData] ?? chip.modelData) : Tr.tr("All")
                        color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                    }
                }
            }
        }
        }
    }

    GridView {
        id: grid

        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        cellWidth: Math.floor(width / 2)
        cellHeight: Math.round(cellWidth * 0.95)
        interactive: false
        cacheBuffer: Math.max(0, height)
        model: Editor.active ? root.entries : []
        bottomMargin: Tokens.padding.large

        property real targetY: 0
        readonly property real maxY: Math.max(originY, contentHeight - height + originY + bottomMargin)

        function scrollTo(y: real, animate: bool): void {
            targetY = Math.max(originY, Math.min(maxY, y));
            if (animate) {
                scrollAnim.to = targetY;
                scrollAnim.restart();
            } else {
                scrollAnim.stop();
                contentY = targetY;
            }
        }

        NumberAnimation {
            id: scrollAnim

            target: grid
            property: "contentY"
            duration: Math.round(220 * Sunrice.motion.spatialScale)
            easing.type: Easing.OutCubic
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                const notch = event.angleDelta.y !== 0 && event.angleDelta.y % 120 === 0;
                if (!notch && event.pixelDelta.y !== 0)
                    return grid.scrollTo(grid.contentY - event.pixelDelta.y, false);
                const base = scrollAnim.running ? grid.targetY : grid.contentY;
                grid.scrollTo(base - event.angleDelta.y / 120 * grid.cellHeight, true);
            }
        }

        delegate: Item {
            id: card

            required property var modelData

            width: grid.cellWidth
            height: grid.cellHeight

            StyledRect {
                anchors.fill: parent
                anchors.margins: Tokens.spacing.extraSmall
                radius: Tokens.rounding.large
                color: hover.hovered ? Colours.palette.m3surfaceContainerHighest : Colours.palette.m3surfaceContainerHigh
                scale: tap.pressed ? 0.97 : 1
                opacity: root.dragSourceItem === stage ? 0.4 : 1

                Behavior on color {
                    CAnim {}
                }

                Behavior on scale {
                    Anim {}
                }

                StyledClippingRect {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: captions.top
                    anchors.margins: Tokens.padding.small
                    radius: Tokens.rounding.medium
                    color: Colours.palette.m3surfaceContainerLowest

                    Item {
                        id: stage

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.small

                        Loader {
                            id: preview

                            readonly property var cell: card.modelData.celula ?? null
                            readonly property real adjust: cell && item ? Math.min(1, cell[0] / Math.max(1, item.implicitWidth), cell[1] / Math.max(1, item.implicitHeight)) : 1
                            readonly property real baseW: cell ? cell[0] : (item?.implicitWidth ?? 0)
                            readonly property real baseH: cell ? cell[1] : (item?.implicitHeight ?? 0)
                            readonly property real fit: item ? Math.min(1, stage.width / Math.max(1, baseW), stage.height / Math.max(1, baseH)) : 1

                            anchors.centerIn: parent
                            width: baseW / adjust
                            height: baseH / adjust
                            scale: fit * adjust
                            asynchronous: true
                            enabled: false

                            Component.onCompleted: setSource(Qt.resolvedUrl(`../../widgets/types/${card.modelData.arquivo}`), {
                                isPreview: true
                            })
                        }

                        ShaderEffectSource {
                            id: photo

                            anchors.centerIn: parent
                            width: preview.width
                            height: preview.height
                            scale: preview.scale
                            sourceItem: preview.status === Loader.Ready ? preview : null
                            hideSource: true
                            live: hover.hovered
                            smooth: true
                            textureSize: Qt.size(Math.ceil(preview.width * preview.scale * 2), Math.ceil(preview.height * preview.scale * 2))

                            Timer {
                                running: preview.status === Loader.Ready
                                interval: 450
                                onTriggered: photo.scheduleUpdate()
                            }
                        }

                        LoadingIndicator {
                            anchors.centerIn: parent
                            visible: preview.status === Loader.Loading
                            implicitSize: 28
                        }
                    }
                }

                RowLayout {
                    id: captions

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: Tokens.padding.small
                    anchors.leftMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.extraSmall

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr(card.modelData.nome)
                        font: Tokens.font.label.medium
                        elide: Text.ElideRight
                    }

                    StyledRect {
                        readonly property int n: Widgets.doMonitor(root.panel.monitor).filter(i => i.tipo === card.modelData.id).length

                        visible: n > 0 && !hover.hovered
                        implicitHeight: 20
                        implicitWidth: captionN.implicitWidth + 12
                        radius: 10
                        color: Colours.palette.m3primaryContainer

                        StyledText {
                            id: captionN

                            anchors.centerIn: parent
                            text: "×" + parent.n
                            color: Colours.palette.m3onPrimaryContainer
                            font: Tokens.font.label.small
                        }
                    }

                    MaterialIcon {
                        visible: hover.hovered
                        text: "add_circle"
                        fill: 1
                        color: Colours.palette.m3primary
                        opacity: hover.hovered ? 1 : 0

                        Behavior on opacity {
                            Anim {}
                        }
                    }
                }
            }

            HoverHandler {
                id: hover

                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                id: tap

                gesturePolicy: TapHandler.ReleaseWithinBounds
                onTapped: root.addCentered(card.modelData, preview.item ? preview.baseW : 200, preview.item ? preview.baseH : 200)
            }

            DragHandler {
                id: pull

                readonly property Item goal: root.panel.ghostParent

                target: null
                dragThreshold: 8
                onActiveChanged: {
                    if (active) {
                        root.dragPos = goal.mapFromItem(null, centroid.scenePosition.x, centroid.scenePosition.y);
                        root.naturalSize = Qt.size(preview.item ? preview.baseW : 200, preview.item ? preview.baseH : 200);
                        root.dragSourceItem = stage;
                        root.dragged = card.modelData;
                    } else if (root.dragged) {
                        const entry = root.dragged;
                        const cancel = root.overPanel;
                        const p = root.dragPos;
                        root.dragged = null;
                        root.dragSourceItem = null;
                        if (!cancel)
                            root.drop(entry, p.x, p.y);
                    }
                }
                onCentroidChanged: {
                    if (active)
                        root.dragPos = goal.mapFromItem(null, centroid.scenePosition.x, centroid.scenePosition.y);
                }
            }
        }
    }

    Item {
        id: ghost

        readonly property real scaleFactor: root.panel.card.s

        parent: root.panel.ghostParent
        visible: root.dragging
        width: root.naturalSize.width * scaleFactor
        height: root.naturalSize.height * scaleFactor
        x: root.dragPos.x - width / 2
        y: root.dragPos.y - height / 2
        opacity: root.overPanel ? 0.45 : 0.95
        z: 100

        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: root.dragSourceItem?.children[0] ?? null
            hideSource: false
            live: true
            smooth: true
        }

        StyledRect {
            anchors.fill: parent
            anchors.margins: -5
            color: "transparent"
            radius: Tokens.rounding.medium
            border.width: 2
            border.color: Colours.palette.m3primary
        }
    }
}
