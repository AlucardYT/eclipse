pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import "focus"

Item {
    id: root

    property int current: 0
    readonly property var note: Notes.list[current] ?? null

    function open(i: int): void {
        saveNote.stop();
        current = i;
        editor.text = Notes.list[i]?.text ?? "";
    }

    implicitWidth: 840
    implicitHeight: 400

    Component.onCompleted: open(0)

    Connections {
        target: Notes

        function onListChanged(): void {
            if (!editor.activeFocus)
                editor.text = Notes.list[root.current]?.text ?? "";
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.large

        PanelCard {
            Layout.fillWidth: false
            Layout.preferredWidth: 240
            title: Tr.tr("Notes")
            detail: Notes.list.length ? String(Notes.list.length) : ""
            actions: [
                IconButton {
                    icon: "add"
                    type: IconButton.Tonal
                    onClicked: {
                        root.open(Notes.add());
                        editor.forceActiveFocus();
                    }
                }
            ]

            EmptyState {
                visible: Notes.list.length === 0
                icon: "sticky_note_2"
                text: Tr.tr("No notes yet")
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: Notes.list.length > 0
                clip: true
                spacing: Tokens.spacing.extraSmall
                model: Notes.list

                delegate: StyledRect {
                    id: item

                    required property var modelData
                    required property int index
                    readonly property bool selected: index === root.current

                    width: ListView.view.width
                    implicitHeight: 44
                    radius: Tokens.rounding.medium
                    color: selected ? Colours.palette.m3secondaryContainer : "transparent"

                    StateLayer {
                        radius: Tokens.rounding.medium
                        color: Colours.palette.m3onSurface
                        onClicked: root.open(item.index)
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: Tokens.padding.medium
                        anchors.rightMargin: Tokens.padding.medium
                        text: Notes.title(item.modelData) || Tr.tr("Empty note")
                        elide: Text.ElideRight
                        font: Tokens.font.body.medium
                        color: item.selected ? Colours.palette.m3onSecondaryContainer : Notes.title(item.modelData) ? Colours.palette.m3onSurface : Colours.palette.m3outline
                    }
                }
            }
        }

        PanelCard {
            title: root.note ? (Notes.title(root.note) || Tr.tr("Empty note")) : ""
            actions: [
                IconButton {
                    visible: root.note !== null
                    icon: "delete"
                    type: IconButton.Text
                    onClicked: {
                        saveNote.stop();
                        Notes.remove(root.current);
                        root.open(Math.max(0, Math.min(root.current, Notes.list.length - 1)));
                    }
                }
            ]

            EmptyState {
                visible: root.note === null
                icon: "edit_note"
                text: Tr.tr("Create a note to start writing")
            }

            StyledRect {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.note !== null
                radius: Tokens.rounding.medium
                color: Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.5)

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.small

                    TextArea {
                        id: editor

                        placeholderText: Tr.tr("Write something")
                        color: Colours.palette.m3onSurface
                        placeholderTextColor: Colours.palette.m3outline
                        font: Tokens.font.body.medium
                        wrapMode: Text.Wrap
                        selectByMouse: true
                        background: null
                        onTextChanged: if (activeFocus)
                            saveNote.restart()
                    }
                }

                Timer {
                    id: saveNote

                    interval: 500
                    onTriggered: Notes.update(root.current, editor.text)
                }
            }
        }
    }
}
