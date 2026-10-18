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

// Conteúdo da gaveta do teclado de emojis (o fundo é o blob das drawers)
Item {
    id: panel

    implicitWidth: 460
    implicitHeight: 430

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.medium
        anchors.bottomMargin: Tokens.padding.large
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            StyledRect {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: Tokens.rounding.full
                color: Colours.tPalette.m3surfaceContainerHighest
                border.width: EmojiKb.searchFocus ? 2 : 0
                border.color: Colours.palette.m3primary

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
                    text: EmojiKb.query
                    onTextEdited: EmojiKb.query = text

                    Keys.onEscapePressed: {
                        if (EmojiKb.query)
                            EmojiKb.query = "";
                        else
                            EmojiKb.open = false;
                    }
                    Keys.onReturnPressed: {
                        if (EmojiKb.results.length)
                            EmojiKb.pick(EmojiKb.shown(EmojiKb.results[0]));
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !search.text
                        text: Tr.tr("Pesquisar emojis")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.medium
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    onClicked: {
                        EmojiKb.searchFocus = true;
                        search.forceActiveFocus();
                    }
                }
            }

            IconButton {
                icon: "close"
                type: IconButton.Text
                onClicked: EmojiKb.open = false
            }
        }

        // Lista de seções (ou resultados da busca)
        StyledListView {
            id: list

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: Tokens.spacing.small
            cacheBuffer: 600

            model: EmojiKb.query.trim() ? [{ name: EmojiKb.results.length ? Tr.tr("Resultados") : Tr.tr("Nenhum emoji encontrado"), items: EmojiKb.results }] : EmojiKb.sections

            readonly property int currentSection: {
                contentY;
                const i = indexAt(10, contentY + 10);
                return i < 0 ? 0 : i;
            }

            delegate: Column {
                id: section

                required property var modelData
                required property int index

                width: list.width
                spacing: Tokens.spacing.extraSmall

                StyledText {
                    leftPadding: Tokens.padding.small
                    text: section.modelData.name
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                }

                StyledText {
                    visible: section.modelData.items.length === 0 && !EmojiKb.query
                    leftPadding: Tokens.padding.small
                    bottomPadding: Tokens.padding.small
                    text: Tr.tr("Os emojis que você usar aparecem aqui")
                    color: Colours.palette.m3outline
                    font: Tokens.font.body.small
                }

                Flow {
                    width: parent.width

                    Repeater {
                        model: section.modelData.items

                        EmojiCell {
                            id: emojiCell

                            required property var modelData

                            width: Math.floor(list.width / 9)
                            glyph: EmojiKb.shown(modelData)
                            hasSkins: !!modelData.s
                            onActivated: EmojiKb.pick(glyph)
                            onSkinsRequested: {
                                skinPopup.at = emojiCell.mapToItem(panel, emojiCell.width / 2, 0);
                                skinPopup.entry = emojiCell.modelData;
                            }
                        }
                    }
                }
            }
        }

        // Abas de categoria
        RowLayout {
            Layout.fillWidth: true
            visible: !EmojiKb.query.trim()
            spacing: 0

            Repeater {
                model: EmojiKb.groups

                Item {
                    id: tab

                    required property var modelData
                    required property int index
                    readonly property bool active: list.currentSection === index

                    Layout.fillWidth: true
                    implicitHeight: 38

                    StateLayer {
                        radius: Tokens.rounding.full
                        onClicked: list.positionViewAtIndex(tab.index, ListView.Beginning)
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: tab.modelData.icon
                        fill: tab.active ? 1 : 0
                        color: tab.active ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledRect {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        implicitWidth: tab.active ? 18 : 0
                        implicitHeight: 3
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3primary

                        Behavior on implicitWidth {
                            Anim {}
                        }
                    }
                }
            }
        }
    }

    // Escolha de tom de pele (clique direito ou segurar)
    MouseArea {
        anchors.fill: parent
        visible: skinPopup.entry !== null
        onClicked: skinPopup.entry = null
    }

    StyledRect {
        id: skinPopup

        property var entry: null
        property point at

        visible: entry !== null
        x: Math.max(Tokens.padding.small, Math.min(panel.width - width - Tokens.padding.small, at.x - width / 2))
        y: Math.max(Tokens.padding.small, at.y - height - 4)
        implicitWidth: skinRow.implicitWidth + Tokens.padding.small * 2
        implicitHeight: skinRow.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.large
        color: Colours.palette.m3surfaceContainerHighest
        border.width: 1
        border.color: Colours.palette.m3outlineVariant

        Row {
            id: skinRow

            anchors.centerIn: parent

            Repeater {
                model: skinPopup.entry ? [skinPopup.entry.c, ...skinPopup.entry.s] : []

                Item {
                    id: skin

                    required property string modelData

                    implicitWidth: 44
                    implicitHeight: 44

                    StateLayer {
                        radius: Tokens.rounding.medium
                        onClicked: {
                            EmojiKb.setTone(skinPopup.entry.c, skin.modelData);
                            skinPopup.entry = null;
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: skin.modelData
                        font.family: "Noto Color Emoji"
                        font.pixelSize: 26
                    }
                }
            }
        }
    }

    component EmojiCell: Item {
        id: cell

        property string glyph
        property bool hasSkins

        signal activated
        signal skinsRequested

        implicitHeight: 44

        StyledRect {
            anchors.fill: parent
            anchors.margins: 2
            radius: Tokens.rounding.medium
            color: Colours.palette.m3onSurface
            opacity: area.pressed ? 0.14 : area.containsMouse ? 0.08 : 0

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: cell.glyph
            font.family: "Noto Color Emoji"
            font.pixelSize: 26
            scale: area.pressed ? 0.85 : 1

            Behavior on scale {
                Anim {
                    type: Anim.FastEffects
                }
            }
        }

        // Cantinho indicando que tem tons de pele
        StyledRect {
            visible: cell.hasSkins
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 5
            implicitWidth: 4
            implicitHeight: 4
            radius: 2
            color: Colours.palette.m3outline
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            pressAndHoldInterval: 400

            property bool held

            onPressed: held = false
            onPressAndHold: {
                if (cell.hasSkins) {
                    held = true;
                    cell.skinsRequested();
                }
            }
            onClicked: mouse => {
                if (held)
                    return;
                if (mouse.button === Qt.RightButton) {
                    if (cell.hasSkins)
                        cell.skinsRequested();
                    return;
                }
                cell.activated();
            }
        }
    }
}
