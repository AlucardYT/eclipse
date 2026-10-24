pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

// Conteúdo da gaveta do cheatsheet (o fundo é o blob das drawers)
Item {
    id: panel

    required property ShellScreen screen
    required property bool active

    readonly property var tabs: [
        { icon: "keyboard", text: Tr.tr("Atalhos") },
        { icon: "terminal", text: Tr.tr("Comandos") }
    ]

    function setTab(i: int): void {
        Cheatsheet.tab = (i + tabs.length) % tabs.length;
    }

    implicitWidth: Math.round(screen.width * 0.68)
    implicitHeight: Math.round(screen.height * 0.72)

    onActiveChanged: if (active) search.forceActiveFocus()
    Component.onCompleted: if (active) search.forceActiveFocus()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        anchors.bottomMargin: Tokens.padding.extraLarge
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            StyledRect {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: Tokens.rounding.full
                color: Colours.tPalette.m3surfaceContainerHighest

                MaterialIcon {
                    id: searchIcon

                    anchors.left: parent.left
                    anchors.leftMargin: Tokens.padding.medium
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    color: Colours.palette.m3onSurfaceVariant
                    fontStyle: Tokens.font.icon.medium
                }

                TextInput {
                    id: search

                    anchors.left: searchIcon.right
                    anchors.right: parent.right
                    anchors.leftMargin: Tokens.spacing.small
                    anchors.rightMargin: Tokens.padding.medium
                    anchors.verticalCenter: parent.verticalCenter
                    color: Colours.palette.m3onSurface
                    selectionColor: Colours.palette.m3primary
                    font: Tokens.font.body.medium
                    clip: true
                    text: Cheatsheet.query
                    onTextEdited: Cheatsheet.query = text

                    Keys.onEscapePressed: {
                        if (Cheatsheet.query)
                            Cheatsheet.query = "";
                        else
                            Cheatsheet.open = false;
                    }
                    Keys.onPressed: event => {
                        if (event.modifiers & Qt.ControlModifier) {
                            if (event.key === Qt.Key_PageDown || event.key === Qt.Key_Tab) {
                                panel.setTab(Cheatsheet.tab + 1);
                                event.accepted = true;
                            } else if (event.key === Qt.Key_PageUp || event.key === Qt.Key_Backtab) {
                                panel.setTab(Cheatsheet.tab - 1);
                                event.accepted = true;
                            }
                        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                            panel.setTab(Cheatsheet.tab + 1);
                            event.accepted = true;
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !search.text
                        text: Cheatsheet.tab === 0 ? Tr.tr("Pesquisar atalhos") : Tr.tr("Pesquisar comandos")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.medium
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    onClicked: search.forceActiveFocus()
                }
            }

            IconButton {
                icon: "close"
                type: IconButton.Text
                onClicked: Cheatsheet.open = false
            }
        }

        // Abas no estilo das do dashboard
        Item {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            implicitHeight: tabRow.implicitHeight + indicator.implicitHeight + Tokens.spacing.small + separator.implicitHeight

            RowLayout {
                id: tabRow

                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 0

                Repeater {
                    model: panel.tabs

                    Item {
                        id: tab

                        required property var modelData
                        required property int index
                        readonly property bool current: Cheatsheet.tab === index

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        implicitHeight: tabIcon.implicitHeight + tabLabel.implicitHeight + Tokens.padding.small * 2

                        StateLayer {
                            radius: Tokens.rounding.medium
                            color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurface
                            onClicked: panel.setTab(tab.index)
                        }

                        MaterialIcon {
                            id: tabIcon

                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: tabLabel.top
                            text: tab.modelData.icon
                            color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                            fill: tab.current ? 1 : 0
                            fontStyle: Tokens.font.icon.medium

                            Behavior on fill {
                                Anim {
                                    type: Anim.DefaultEffects
                                }
                            }
                        }

                        StyledText {
                            id: tabLabel

                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: Tokens.padding.small
                            text: tab.modelData.text
                            color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                        }
                    }
                }
            }

            Item {
                id: indicator

                readonly property real tabWidth: tabRow.width / panel.tabs.length

                anchors.top: tabRow.bottom
                anchors.topMargin: Tokens.spacing.small
                x: tabWidth * Cheatsheet.tab + (tabWidth - implicitWidth) / 2
                implicitWidth: Math.min(tabWidth, 96)
                implicitHeight: 3
                clip: true

                StyledRect {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    implicitHeight: parent.implicitHeight * 2
                    color: Colours.palette.m3primary
                    radius: Tokens.rounding.full
                }

                Behavior on x {
                    Anim {}
                }
            }

            StyledRect {
                id: separator

                anchors.top: indicator.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                implicitHeight: 1
                color: Colours.palette.m3outlineVariant
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Tokens.spacing.small

            KeybindsPage {
                anchors.fill: parent
                visible: opacity > 0
                opacity: Cheatsheet.tab === 0 ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            CommandsPage {
                anchors.fill: parent
                visible: opacity > 0
                opacity: Cheatsheet.tab === 1 ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: Cheatsheet.tab === 0 ? Cheatsheet.shownCategories.length === 0 : Cheatsheet.shownCommands.length === 0
                text: Cheatsheet.query ? Tr.tr("Nada encontrado") : Tr.tr("Nenhum atalho com descrição")
                color: Colours.palette.m3outline
                font: Tokens.font.body.medium
            }
        }
    }

    // Masonry: cada categoria vai pra coluna mais curta; as colunas ficam centralizadas
    component KeybindsPage: StyledFlickable {
        id: flick

        clip: true
        contentWidth: width
        contentHeight: masonry.implicitHeight
        onWidthChanged: masonry.queueLayout()

        Item {
            id: masonry

            readonly property real spacing: Tokens.spacing.medium

            function queueLayout(): void {
                Qt.callLater(relayout);
            }

            function place(items: var, cols: int): var {
                const heights = new Array(cols).fill(0);
                const widths = new Array(cols).fill(0);
                const slots = items.map(item => {
                    const col = heights.indexOf(Math.min(...heights));
                    const slot = { item: item, col: col, y: heights[col] };
                    heights[col] += item.implicitHeight + spacing;
                    widths[col] = Math.max(widths[col], item.implicitWidth);
                    return slot;
                });
                const totalWidth = widths.reduce((sum, w) => sum + w, 0) + spacing * (cols - 1);
                return { slots: slots, heights: heights, widths: widths, totalWidth: totalWidth };
            }

            function relayout(): void {
                const items = [];
                for (let i = 0; i < cards.count; i++) {
                    const item = cards.itemAt(i);
                    if (item)
                        items.push(item);
                }
                if (!items.length) {
                    implicitHeight = 0;
                    return;
                }
                let layout = place(items, 1);
                for (let cols = items.length; cols > 1; cols--) {
                    const candidate = place(items, cols);
                    if (candidate.totalWidth <= width) {
                        layout = candidate;
                        break;
                    }
                }
                const offsets = [Math.max(0, (width - layout.totalWidth) / 2)];
                for (let c = 1; c < layout.widths.length; c++)
                    offsets.push(offsets[c - 1] + layout.widths[c - 1] + spacing);
                for (const slot of layout.slots) {
                    slot.item.x = offsets[slot.col];
                    slot.item.y = slot.y;
                    slot.item.width = layout.widths[slot.col];
                }
                implicitHeight = Math.max(...layout.heights.map(h => h - spacing));
            }

            width: flick.width

            Repeater {
                id: cards

                model: Cheatsheet.shownCategories
                onItemAdded: masonry.queueLayout()
                onItemRemoved: masonry.queueLayout()

                CategoryCard {
                    onImplicitWidthChanged: masonry.queueLayout()
                    onImplicitHeightChanged: masonry.queueLayout()
                }
            }
        }
    }

    component CategoryCard: StyledRect {
        id: card

        required property var modelData
        property real keysWidth

        implicitWidth: cardColumn.implicitWidth + Tokens.padding.large * 2
        implicitHeight: cardColumn.implicitHeight + Tokens.padding.large * 2
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainer

        Column {
            id: cardColumn

            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.small

            CardTitle {
                icon: Cheatsheet.categoryIcons[card.modelData.name] ?? "keyboard"
                text: card.modelData.name
                bottomPadding: Tokens.spacing.extraSmall
            }

            Repeater {
                model: card.modelData.binds

                Row {
                    id: bindRow

                    required property var modelData

                    spacing: Tokens.spacing.large

                    Item {
                        implicitWidth: card.keysWidth
                        implicitHeight: keys.implicitHeight

                        Row {
                            id: keys

                            spacing: Tokens.spacing.extraSmall
                            onImplicitWidthChanged: card.keysWidth = Math.max(card.keysWidth, implicitWidth)

                            Repeater {
                                model: bindRow.modelData.mods

                                KeyCap {
                                    required property string modelData

                                    text: modelData
                                }
                            }

                            KeyCap {
                                text: bindRow.modelData.key
                                main: true
                            }
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: bindRow.modelData.desc
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.body.small
                    }
                }
            }
        }
    }

    component CommandsPage: StyledFlickable {
        id: flick

        clip: true
        contentWidth: width
        contentHeight: flow.implicitHeight

        Flow {
            id: flow

            readonly property int cols: width > 900 ? 2 : 1

            width: flick.width
            spacing: Tokens.spacing.medium

            Repeater {
                model: Cheatsheet.shownCommands

                StyledRect {
                    id: group

                    required property var modelData

                    width: (flow.width - flow.spacing * (flow.cols - 1)) / flow.cols
                    implicitHeight: groupColumn.implicitHeight + Tokens.padding.large * 2
                    radius: Tokens.rounding.large
                    color: Colours.tPalette.m3surfaceContainer

                    Column {
                        id: groupColumn

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Tokens.padding.large
                        spacing: Tokens.spacing.extraSmall

                        CardTitle {
                            icon: group.modelData.icon
                            text: group.modelData.title
                            bottomPadding: Tokens.spacing.small
                        }

                        Repeater {
                            model: group.modelData.items

                            CommandItem {
                                width: groupColumn.width
                            }
                        }
                    }
                }
            }
        }
    }

    component CommandItem: Item {
        id: item

        required property var modelData
        readonly property bool copied: copiedTimer.running

        implicitHeight: itemColumn.implicitHeight + Tokens.padding.small * 2

        StateLayer {
            radius: Tokens.rounding.medium
            onClicked: {
                Quickshell.execDetached(["wl-copy", "--", item.modelData.cmd]);
                copiedTimer.restart();
            }
        }

        Timer {
            id: copiedTimer

            interval: 1500
        }

        Column {
            id: itemColumn

            anchors.left: parent.left
            anchors.right: copyIcon.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Tokens.padding.small
            anchors.rightMargin: Tokens.spacing.small
            spacing: Tokens.spacing.extraSmall

            StyledRect {
                implicitWidth: cmdText.implicitWidth + Tokens.padding.small * 2
                implicitHeight: cmdText.implicitHeight + Tokens.padding.extraSmall * 2
                radius: Tokens.rounding.small
                color: Colours.palette.m3surfaceContainerHighest

                StyledText {
                    id: cmdText

                    anchors.centerIn: parent
                    text: item.modelData.cmd
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.mono.small
                }
            }

            StyledText {
                width: parent.width
                wrapMode: Text.Wrap
                text: item.modelData.desc
                color: Colours.palette.m3outline
                font: Tokens.font.body.small
            }
        }

        MaterialIcon {
            id: copyIcon

            anchors.right: parent.right
            anchors.rightMargin: Tokens.padding.small
            anchors.verticalCenter: parent.verticalCenter
            text: item.copied ? "check" : "content_copy"
            color: item.copied ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.small
        }
    }

    component CardTitle: Row {
        property alias icon: titleIcon.text
        property alias text: titleText.text

        spacing: Tokens.spacing.small

        MaterialIcon {
            id: titleIcon

            anchors.verticalCenter: parent.verticalCenter
            color: Colours.palette.m3primary
            fill: 1
            fontStyle: Tokens.font.icon.medium
        }

        StyledText {
            id: titleText

            anchors.verticalCenter: parent.verticalCenter
            color: Colours.palette.m3primary
            font: Tokens.font.title.small
        }
    }

    // Tecla: modificadores em cinza, a tecla principal em secondaryContainer
    component KeyCap: StyledRect {
        property alias text: keyText.text
        property bool main

        implicitWidth: Math.max(implicitHeight, keyText.implicitWidth + Tokens.padding.small * 2)
        implicitHeight: keyText.implicitHeight + Tokens.padding.extraSmall * 2
        radius: Tokens.rounding.small
        color: main ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHighest

        StyledText {
            id: keyText

            anchors.centerIn: parent
            color: parent.main ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }
    }
}
