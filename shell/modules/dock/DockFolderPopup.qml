pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.effects
import qs.services
import qs.modules.drawers
import qs.modules.launcher.services
import qs.i18n

// Popup de uma pasta do dock: apps de uma categoria em ordem alfabética.
// A pasta "*" mostra todos os apps, separados por letra, com uma barra de letras para pular.
MouseArea {
    id: root

    property bool expanded: false
    property real popupX: 0
    property real popupY: 0
    property var folder: null // { id, name, icon }

    readonly property bool isAll: folder?.id === "*"
    readonly property int columns: 5
    readonly property real tileWidth: 92
    readonly property real tileHeight: 96
    readonly property real popupWidth: columns * tileWidth + Tokens.padding.large * 2 + (isAll ? letterBarWidth : 0)
    readonly property real letterBarWidth: 28
    readonly property real popupHeight: popup.implicitHeight

    signal launched
    signal pinRequested(string appId)

    // [{ letter, apps: [entry] }]
    readonly property var sections: {
        if (!folder)
            return [];
        const all = Apps.list.map(a => a.entry).filter(e => e && e.name);
        const apps = isAll ? all : all.filter(e => (e.categories ?? []).includes(folder.id));
        apps.sort((a, b) => a.name.localeCompare(b.name));
        if (!isAll)
            return apps.length ? [{ letter: "", apps }] : [];
        const map = {};
        const order = [];
        for (const e of apps) {
            let l = e.name.charAt(0).normalize("NFD").charAt(0).toUpperCase();
            if (!/[A-Z]/.test(l))
                l = "#";
            if (!map[l]) {
                map[l] = [];
                order.push(l);
            }
            map[l].push(e);
        }
        return order.map(l => ({ letter: l, apps: map[l] }));
    }

    function open(x: real, y: real, f: var): void {
        folder = f;
        popupX = x;
        popupY = y;
        expanded = true;
        flick.contentY = 0;
    }

    function close(): void {
        expanded = false;
    }

    parent: {
        const win = QsWindow.window;
        const contentWin = win as ContentWindow;
        return contentWin ? contentWin.interactionWrapper : (win as QsWindow).contentItem;
    }
    anchors.fill: parent

    enabled: expanded
    hoverEnabled: expanded
    cursorShape: expanded ? Qt.ArrowCursor : undefined
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: expanded = false

    opacity: expanded ? 1 : 0
    visible: opacity > 0
    layer.enabled: opacity < 1

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    Elevation {
        id: popup

        x: Math.min(Math.max(Tokens.padding.medium, root.popupX), (root.parent?.width ?? 0) - width - Tokens.padding.medium)
        y: Math.max(Tokens.padding.medium, root.popupY - height - Tokens.padding.small)

        radius: Tokens.rounding.large
        level: 2

        implicitWidth: root.popupWidth
        implicitHeight: Math.min(content.implicitHeight, (root.parent?.height ?? 1080) * 0.55)

        transform: Scale {
            yScale: root.expanded ? 1 : 0.1
            origin.y: popup.height

            Behavior on yScale {
                Anim {}
            }
        }

        // Não deixa o clique/scroll vazar para o fundo (que fecha)
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onWheel: e => e.accepted = true
        }

        StyledClippingRect {
            anchors.fill: parent
            radius: parent.radius
            color: Colours.palette.m3surfaceContainerLow

            ColumnLayout {
                id: content

                anchors.fill: parent
                spacing: 0
                implicitHeight: header.implicitHeight + flick.contentHeight + Tokens.padding.large * 2 + Tokens.spacing.small

                RowLayout {
                    id: header

                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.padding.large
                    Layout.leftMargin: Tokens.padding.large
                    Layout.rightMargin: Tokens.padding.large
                    Layout.bottomMargin: Tokens.spacing.small
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: root.folder?.icon ?? ""
                        color: Colours.palette.m3primary
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: root.folder?.name ?? ""
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.title.medium
                        elide: Text.ElideRight
                    }

                    StyledText {
                        text: {
                            const n = root.sections.reduce((acc, s) => acc + s.apps.length, 0);
                            return n === 1 ? Tr.tr("1 app") : Tr.tr("%1 apps").arg(n);
                        }
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.bottomMargin: Tokens.padding.large
                    spacing: 0

                    StyledFlickable {
                        id: flick

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.leftMargin: Tokens.padding.large
                        Layout.rightMargin: root.isAll ? 0 : Tokens.padding.large
                        clip: true
                        contentWidth: width
                        contentHeight: sectionsCol.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds

                        Behavior on contentY {
                            enabled: letterBar.jumping

                            Anim {}
                        }

                        Column {
                            id: sectionsCol

                            width: flick.width

                            Repeater {
                                id: sectionRepeater

                                model: root.expanded || root.visible ? root.sections : []

                                Column {
                                    id: section

                                    required property var modelData

                                    width: sectionsCol.width

                                    StyledText {
                                        visible: section.modelData.letter !== ""
                                        leftPadding: Tokens.padding.small
                                        topPadding: Tokens.spacing.small
                                        bottomPadding: Tokens.spacing.small / 2
                                        text: section.modelData.letter
                                        color: Colours.palette.m3primary
                                        font: Tokens.font.title.small
                                    }

                                    Flow {
                                        width: section.width

                                        Repeater {
                                            model: section.modelData.apps

                                            Item {
                                                id: tile

                                                required property var modelData

                                                width: root.tileWidth
                                                height: root.tileHeight

                                                StateLayer {
                                                    anchors.fill: parent
                                                    anchors.margins: 2
                                                    radius: Tokens.rounding.medium
                                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                                    onClicked: mouse => {
                                                        if (mouse.button === Qt.RightButton) {
                                                            root.pinRequested(tile.modelData.id);
                                                            return;
                                                        }
                                                        Apps.launch(tile.modelData);
                                                        root.expanded = false;
                                                        root.launched();
                                                    }
                                                }

                                                IconImage {
                                                    id: icon

                                                    asynchronous: true
                                                    source: Quickshell.iconPath(tile.modelData.icon, "image-missing")
                                                    implicitSize: 44
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    anchors.top: parent.top
                                                    anchors.topMargin: Tokens.padding.medium
                                                }

                                                StyledText {
                                                    anchors.top: icon.bottom
                                                    anchors.topMargin: Tokens.spacing.small
                                                    anchors.left: parent.left
                                                    anchors.right: parent.right
                                                    anchors.leftMargin: Tokens.padding.small
                                                    anchors.rightMargin: Tokens.padding.small
                                                    horizontalAlignment: Text.AlignHCenter
                                                    text: tile.modelData.name
                                                    color: Colours.palette.m3onSurface
                                                    font: Tokens.font.label.small
                                                    wrapMode: Text.Wrap
                                                    maximumLineCount: 2
                                                    elide: Text.ElideRight
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Barra de letras (só na pasta "Todos")
                    Column {
                        id: letterBar

                        property bool jumping

                        visible: root.isAll
                        Layout.preferredWidth: root.letterBarWidth
                        Layout.alignment: Qt.AlignTop
                        Layout.rightMargin: Tokens.padding.small

                        Timer {
                            id: jumpTimer

                            interval: 400
                            onTriggered: letterBar.jumping = false
                        }

                        Repeater {
                            model: root.isAll ? root.sections : []

                            StyledText {
                                id: letter

                                required property var modelData
                                required property int index

                                width: root.letterBarWidth
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData.letter
                                color: letterMa.containsMouse ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.label.small

                                MouseArea {
                                    id: letterMa

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const item = sectionRepeater.itemAt(letter.index);
                                        if (!item)
                                            return;
                                        letterBar.jumping = true;
                                        jumpTimer.restart();
                                        flick.contentY = Math.max(0, Math.min(item.y, flick.contentHeight - flick.height));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
