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

// Conteúdo da gaveta do cheatsheet (o fundo é o blob das drawers).
// O tamanho segue o conteúdo: as colunas do masonry decidem a largura, e a altura
// para no limite da tela (aí rola).
Item {
    id: panel

    required property ShellScreen screen
    required property bool active

    readonly property real padding: Tokens.padding.large
    readonly property real maxContentWidth: screen.width * 0.94 - padding * 2
    readonly property real maxContentHeight: screen.height * 0.92 - header.implicitHeight - padding * 2 - Tokens.spacing.medium

    readonly property var tabs: [
        { icon: "keyboard", text: Tr.tr("Atalhos") },
        { icon: "terminal", text: Tr.tr("Comandos") }
    ]

    function setTab(i: int): void {
        Cheatsheet.tab = (i + tabs.length) % tabs.length;
    }

    // A largura vem dos atalhos; os comandos se arrumam dentro dela, pra gaveta não pular ao trocar
    implicitWidth: Math.max(560, keybinds.shownWidth) + padding * 2
    implicitHeight: header.implicitHeight + Tokens.spacing.medium + pages.implicitHeight + padding * 2

    onActiveChanged: if (active) search.forceActiveFocus()
    Component.onCompleted: if (active) search.forceActiveFocus()

    RowLayout {
        id: header

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: panel.padding
        spacing: Tokens.spacing.small

        // Abas como botão segmentado
        StyledRect {
            visible: ShellExtras.cheatsheetCommands
            implicitWidth: tabRow.implicitWidth + Tokens.padding.extraSmall * 2
            implicitHeight: 40
            radius: Tokens.rounding.full
            color: Colours.tPalette.m3surfaceContainerHighest

            StyledRect {
                // itemAt não é reativo: count força reavaliar quando as abas são criadas
                readonly property Item current: tabRepeater.count, tabRepeater.itemAt(Cheatsheet.currentTab)

                x: tabRow.x + (current?.x ?? 0)
                y: tabRow.y
                implicitWidth: current?.width ?? 0
                implicitHeight: tabRow.height
                radius: Tokens.rounding.full
                color: Colours.palette.m3secondaryContainer

                Behavior on x {
                    Anim {}
                }
                Behavior on implicitWidth {
                    Anim {}
                }
            }

            Row {
                id: tabRow

                anchors.centerIn: parent
                height: parent.height - Tokens.padding.extraSmall * 2

                Repeater {
                    id: tabRepeater

                    model: panel.tabs

                    Item {
                        id: tab

                        required property var modelData
                        required property int index
                        readonly property bool current: Cheatsheet.currentTab === index

                        implicitWidth: tabContent.implicitWidth + Tokens.padding.large * 2
                        height: tabRow.height

                        StateLayer {
                            radius: Tokens.rounding.full
                            color: tab.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            onClicked: panel.setTab(tab.index)
                        }

                        Row {
                            id: tabContent

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: tab.modelData.icon
                                color: tab.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                fill: tab.current ? 1 : 0
                                fontStyle: Tokens.font.icon.small

                                Behavior on fill {
                                    Anim {
                                        type: Anim.DefaultEffects
                                    }
                                }
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: tab.modelData.text
                                color: tab.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.label.large
                            }
                        }
                    }
                }
            }
        }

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
                            panel.setTab(Cheatsheet.currentTab + 1);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_PageUp || event.key === Qt.Key_Backtab) {
                            panel.setTab(Cheatsheet.currentTab - 1);
                            event.accepted = true;
                        }
                    } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                        panel.setTab(Cheatsheet.currentTab + 1);
                        event.accepted = true;
                    }
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !search.text
                    text: Cheatsheet.currentTab === 0 ? Tr.tr("Pesquisar atalhos") : Tr.tr("Pesquisar comandos")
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

    Item {
        id: pages

        anchors.top: header.bottom
        anchors.topMargin: Tokens.spacing.medium
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: panel.padding
        anchors.rightMargin: panel.padding

        implicitHeight: Math.max(120, Math.min(panel.maxContentHeight, Cheatsheet.currentTab === 0 ? keybinds.shownHeight : commands.shownHeight))

        Behavior on implicitHeight {
            Anim {}
        }

        Page {
            id: keybindsPage

            shown: Cheatsheet.currentTab === 0
            contentHeight: keybinds.shownHeight

            Masonry {
                id: keybinds

                x: (keybindsPage.width - shownWidth) / 2
                maxWidth: panel.maxContentWidth
                maxHeight: panel.maxContentHeight

                Repeater {
                    model: Cheatsheet.shownCategories

                    CategoryCard {}
                }
            }
        }

        Page {
            id: commandsPage

            shown: Cheatsheet.currentTab === 1
            contentHeight: commands.shownHeight

            Masonry {
                id: commands

                x: (commandsPage.width - shownWidth) / 2
                maxWidth: Math.max(560, keybinds.shownWidth)
                maxHeight: panel.maxContentHeight

                Repeater {
                    model: Cheatsheet.shownCommands

                    CommandCard {}
                }
            }
        }

        StyledText {
            anchors.centerIn: parent
            visible: Cheatsheet.currentTab === 0 ? Cheatsheet.shownCategories.length === 0 : Cheatsheet.shownCommands.length === 0
            text: Cheatsheet.query ? Tr.tr("Nada encontrado") : Tr.tr("Nenhum atalho com descrição")
            color: Colours.palette.m3outline
            font: Tokens.font.body.medium
        }
    }

    component Page: StyledFlickable {
        property bool shown

        anchors.fill: parent
        clip: true
        contentWidth: width
        visible: opacity > 0
        opacity: shown ? 1 : 0

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    // Cada cartão vai pra coluna mais curta; cada coluna fica da largura do seu cartão mais largo.
    // Normal: o máximo de colunas que cabe em maxWidth (o resto rola).
    // "Ajustar à tela" (Nexus): escolhe as colunas que precisam encolher menos pra caber
    // tudo em maxWidth × maxHeight, e encolhe com scale.
    component Masonry: Item {
        id: masonry

        property real maxWidth
        property real maxHeight
        readonly property bool fit: ShellExtras.cheatsheetFit
        readonly property real spacing: Tokens.spacing.medium
        property real fitScale: 1
        readonly property real shownWidth: implicitWidth * fitScale
        readonly property real shownHeight: implicitHeight * fitScale

        scale: fitScale
        transformOrigin: Item.TopLeft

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
            for (let i = 0; i < children.length; i++)
                if (children[i].isCard)
                    items.push(children[i]);
            if (!items.length) {
                implicitWidth = 0;
                implicitHeight = 0;
                return;
            }
            let layout = place(items, 1);
            let best = 0;
            for (let cols = items.length; cols >= 1; cols--) {
                const candidate = place(items, cols);
                const height = Math.max(...candidate.heights) - spacing;
                if (fit) {
                    const s = Math.min(1, maxWidth / candidate.totalWidth, maxHeight / height);
                    if (s > best + 0.001) {
                        best = s;
                        layout = candidate;
                    }
                } else if (candidate.totalWidth <= maxWidth) {
                    layout = candidate;
                    break;
                }
            }
            fitScale = fit ? best : 1;
            const offsets = [0];
            for (let c = 1; c < layout.widths.length; c++)
                offsets.push(offsets[c - 1] + layout.widths[c - 1] + spacing);
            for (const slot of layout.slots) {
                slot.item.x = offsets[slot.col];
                slot.item.y = slot.y;
                slot.item.width = layout.widths[slot.col];
            }
            implicitWidth = fit ? layout.totalWidth : Math.min(layout.totalWidth, maxWidth);
            implicitHeight = Math.max(...layout.heights.map(h => h - spacing));
        }

        onMaxWidthChanged: queueLayout()
        onMaxHeightChanged: queueLayout()
        onFitChanged: queueLayout()
        onChildrenChanged: queueLayout()
    }

    component Card: StyledRect {
        id: card

        default property alias content: cardColumn.data
        property alias icon: title.icon
        property alias title: title.text
        readonly property bool isCard: true
        property real contentWidth: cardColumn.implicitWidth

        implicitWidth: Math.max(title.implicitWidth, contentWidth) + Tokens.padding.large * 2
        implicitHeight: cardColumn.implicitHeight + Tokens.padding.medium + Tokens.padding.large
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainer

        onImplicitWidthChanged: parent?.queueLayout?.()
        onImplicitHeightChanged: parent?.queueLayout?.()

        Column {
            id: cardColumn

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: Tokens.padding.large
            anchors.rightMargin: Tokens.padding.large
            anchors.topMargin: Tokens.padding.large
            spacing: Tokens.spacing.extraSmall

            CardTitle {
                id: title

                bottomPadding: Tokens.spacing.small
            }
        }
    }

    component CategoryCard: Card {
        id: card

        required property var modelData
        property real keysWidth

        icon: Cheatsheet.categoryIcons[modelData.name] ?? "keyboard"
        title: modelData.name

        Repeater {
            model: card.modelData.binds

            Row {
                id: bindRow

                required property var modelData

                spacing: Tokens.spacing.medium

                Item {
                    implicitWidth: card.keysWidth
                    implicitHeight: keys.implicitHeight

                    Row {
                        id: keys

                        spacing: 3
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

    component CommandCard: Card {
        id: card

        required property var modelData
        property real itemsWidth

        icon: modelData.icon
        title: modelData.title
        contentWidth: itemsWidth

        Repeater {
            model: card.modelData.items

            CommandItem {
                width: card.width - Tokens.padding.large * 2
                onImplicitWidthChanged: card.itemsWidth = Math.max(card.itemsWidth, implicitWidth)
            }
        }
    }

    component CommandItem: Item {
        id: item

        required property var modelData
        readonly property bool copied: copiedTimer.running

        implicitWidth: Math.max(cmdPill.implicitWidth, descText.implicitWidth) + Tokens.padding.small * 2 + Tokens.spacing.medium + copyIcon.implicitWidth
        implicitHeight: itemColumn.implicitHeight + Tokens.padding.small * 2

        StateLayer {
            anchors.leftMargin: -Tokens.padding.small
            anchors.rightMargin: -Tokens.padding.small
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
            anchors.rightMargin: Tokens.spacing.medium
            spacing: 3

            StyledRect {
                id: cmdPill

                implicitWidth: cmdText.implicitWidth + Tokens.padding.small * 2
                implicitHeight: cmdText.implicitHeight + 6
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
                id: descText

                leftPadding: 2
                text: item.modelData.desc
                color: Colours.palette.m3outline
                font: Tokens.font.body.small
            }
        }

        MaterialIcon {
            id: copyIcon

            anchors.right: parent.right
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

    // Tecla: modificadores discretos, a tecla principal em secondaryContainer
    component KeyCap: StyledRect {
        property alias text: keyText.text
        property bool main

        implicitWidth: Math.max(implicitHeight, keyText.implicitWidth + Tokens.padding.small * 2)
        implicitHeight: keyText.implicitHeight + 4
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
