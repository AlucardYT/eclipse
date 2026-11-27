pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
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

            SearchBar {
                id: search

                Layout.fillWidth: true
                topPadding: Tokens.padding.medium
                bottomPadding: Tokens.padding.medium

                placeholderText: Tr.tr("Pesquisar emojis")
                font: Tokens.font.body.medium
                bg.color: Colours.tPalette.m3surfaceContainerHighest
                searchIcon.fontStyle: Tokens.font.icon.medium

                text: EmojiKb.query
                onTextChanged: EmojiKb.query = text
                onFocusChanged: if (focus) EmojiKb.searchFocus = true
                onPressed: EmojiKb.searchFocus = true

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

    Surface {
        id: skinPopup

        property var entry: null
        property var shownEntry: null
        property point at

        onEntryChanged: if (entry)
            shownEntry = entry

        level: Surface.Highest
        layered: false
        opacity: entry !== null ? 1 : 0
        scale: entry !== null ? 1 : 0.9
        visible: opacity > 0
        x: Math.max(Tokens.padding.small, Math.min(panel.width - width - Tokens.padding.small, at.x - width / 2))
        y: Math.max(Tokens.padding.small, at.y - height - Tokens.spacing.extraSmall)
        implicitWidth: skinRow.implicitWidth + Tokens.padding.small * 2
        implicitHeight: skinRow.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.large

        Behavior on opacity {
            Anim {
                type: Anim.FastEffects
            }
        }

        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }

        Row {
            id: skinRow

            anchors.centerIn: parent

            Repeater {
                model: skinPopup.shownEntry ? [skinPopup.shownEntry.c, ...skinPopup.shownEntry.s] : []

                Item {
                    id: skin

                    required property string modelData

                    implicitWidth: 44
                    implicitHeight: 44

                    StateLayer {
                        radius: Tokens.rounding.medium
                        onClicked: {
                            EmojiKb.setTone(skinPopup.shownEntry.c, skin.modelData);
                            skinPopup.entry = null;
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: skin.modelData
                        font.family: "Noto Color Emoji"
                        font.pointSize: Tokens.font.title.large.pointSize * 0.9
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
            anchors.margins: Tokens.spacing.extraSmall / 2
            radius: Tokens.rounding.medium

            StateLayer {
                id: area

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

        Text {
            anchors.centerIn: parent
            text: cell.glyph
            font.family: "Noto Color Emoji"
            font.pointSize: Tokens.font.title.large.pointSize * 0.9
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
            anchors.margins: Tokens.spacing.extraSmall
            implicitWidth: Tokens.spacing.extraSmall
            implicitHeight: Tokens.spacing.extraSmall
            radius: Tokens.rounding.full
            color: Colours.palette.m3outline
        }
    }
}
