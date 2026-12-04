pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.widgets.ii as Ii

Item {
    id: root

    implicitWidth: 840
    implicitHeight: 400

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.large

        Card {
            id: watch

            readonly property int time: Ii.TimerService.stopwatchTime
            readonly property bool running: Ii.TimerService.stopwatchRunning
            readonly property var laps: Array.from(Ii.TimerService.stopwatchLaps ?? [])

            function format(t: int): string {
                const s = Math.floor(t / 100);
                const h = Math.floor(s / 3600);
                const tail = `${String(Math.floor(s % 3600 / 60)).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
                return h > 0 ? `${h}:${tail}` : tail;
            }

            title: Tr.tr("Stopwatch")

            Item {
                Layout.fillHeight: true
                visible: watch.laps.length === 0
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 2

                StyledText {
                    id: digits

                    text: watch.format(watch.time)
                    font.family: Tokens.font.headline.medium.family
                    font.pointSize: Tokens.font.headline.medium.pointSize * 1.9
                    font.weight: watch.running ? Font.DemiBold : Font.Normal
                    color: watch.time > 0 ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    Layout.alignment: Qt.AlignBaseline
                    text: String(Math.floor(watch.time % 100)).padStart(2, "0")
                    font: Tokens.font.title.medium
                    color: Colours.palette.m3primary
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Tokens.spacing.medium

                IconButton {
                    icon: "restart_alt"
                    type: IconButton.Tonal
                    enabled: watch.time > 0
                    onClicked: Ii.TimerService.stopwatchReset()
                }

                IconButton {
                    icon: watch.running ? "pause" : "play_arrow"
                    type: IconButton.Filled
                    font: Tokens.font.icon.large
                    onClicked: Ii.TimerService.toggleStopwatch()
                }

                IconButton {
                    icon: "flag"
                    type: IconButton.Tonal
                    enabled: watch.running
                    onClicked: Ii.TimerService.stopwatchRecordLap()
                }
            }

            Item {
                Layout.fillHeight: true
                visible: watch.laps.length === 0
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: Tokens.spacing.small
                visible: watch.laps.length > 0
                clip: true
                spacing: Tokens.spacing.extraSmall
                model: watch.laps.slice().reverse()

                delegate: RowLayout {
                    id: lap

                    required property var modelData
                    required property int index

                    width: ListView.view.width

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Lap %1").arg(watch.laps.length - lap.index)
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        text: `${watch.format(lap.modelData)}.${String(Math.floor(lap.modelData % 100)).padStart(2, "0")}`
                        font: Tokens.font.label.large
                    }
                }
            }
        }

        Card {
            id: todo

            readonly property var tasks: Array.from(Ii.Todo.list ?? []).map((t, i) => ({
                        task: t,
                        index: i
                    })).sort((a, b) => (a.task.done === true) - (b.task.done === true))
            readonly property int doneCount: tasks.filter(t => t.task.done).length

            title: Tr.tr("To-do")
            detail: tasks.length ? `${doneCount}/${tasks.length}` : ""

            StyledTextField {
                id: newTask

                Layout.fillWidth: true
                placeholderText: Tr.tr("New task")
                onAccepted: {
                    const t = text.trim();
                    if (t)
                        Ii.Todo.addTask(t);
                    text = "";
                }
            }

            Empty {
                visible: todo.tasks.length === 0
                icon: "checklist"
                text: Tr.tr("Nothing to do")
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: todo.tasks.length > 0
                clip: true
                spacing: Tokens.spacing.extraSmall
                model: todo.tasks

                delegate: RowLayout {
                    id: task

                    required property var modelData

                    width: ListView.view.width
                    spacing: Tokens.spacing.small

                    IconButton {
                        icon: task.modelData.task.done ? "check_circle" : "radio_button_unchecked"
                        type: IconButton.Text
                        onClicked: Ii.Todo.toggle(task.modelData.index)
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: task.modelData.task.content ?? ""
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.family: Tokens.font.body.medium.family
                        font.pointSize: Tokens.font.body.medium.pointSize
                        font.strikeout: task.modelData.task.done === true
                        color: task.modelData.task.done ? Colours.palette.m3outline : Colours.palette.m3onSurface
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        font: Tokens.font.icon.small
                        onClicked: Ii.Todo.remove(task.modelData.index)
                    }
                }
            }

            TextButton {
                Layout.alignment: Qt.AlignRight
                visible: todo.doneCount > 0
                text: Tr.tr("Clear done")
                onClicked: Ii.Todo.clearDone()
            }
        }

        Card {
            id: notes

            property int current: 0
            readonly property var note: Notes.list[current] ?? null

            function open(i: int): void {
                current = i;
                editor.text = Notes.list[i]?.text ?? "";
            }

            title: Tr.tr("Notes")
            Component.onCompleted: open(0)
            actions: [
                IconButton {
                    icon: "add"
                    type: IconButton.Tonal
                    onClicked: notes.open(Notes.add())
                }
            ]

            Connections {
                target: Notes

                function onListChanged(): void {
                    if (!editor.activeFocus)
                        editor.text = Notes.list[notes.current]?.text ?? "";
                }
            }

            ListView {
                Layout.fillWidth: true
                implicitHeight: 32
                visible: count > 0
                orientation: ListView.Horizontal
                spacing: Tokens.spacing.small
                clip: true
                model: Notes.list

                delegate: StyledRect {
                    id: chip

                    required property var modelData
                    required property int index
                    readonly property bool selected: index === notes.current

                    implicitWidth: Math.min(chipText.implicitWidth, 120) + Tokens.padding.large * 2
                    implicitHeight: 32
                    radius: Tokens.rounding.full
                    color: selected ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.7)

                    StateLayer {
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3onSurface
                    onClicked: notes.open(chip.index)
                    }

                    StyledText {
                        id: chipText

                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 120)
                        text: Notes.title(chip.modelData) || Tr.tr("Empty note")
                        elide: Text.ElideRight
                        font: Tokens.font.label.large
                        color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    }
                }
            }

            StyledRect {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tokens.rounding.medium
                color: Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.5)
                visible: notes.note !== null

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
                    onTriggered: Notes.update(notes.current, editor.text)
                }
            }

            Empty {
                visible: notes.note === null
                icon: "sticky_note_2"
                text: Tr.tr("No notes yet")
            }

            TextButton {
                Layout.alignment: Qt.AlignRight
                visible: notes.note !== null
                text: Tr.tr("Delete note")
                onClicked: {
                    saveNote.stop();
                    Notes.remove(notes.current);
                    notes.open(Math.max(0, Math.min(notes.current, Notes.list.length - 1)));
                }
            }
        }
    }

    component Card: Surface {
        id: card

        property string title
        property string detail
        property alias actions: head.data
        default property alias items: body.data

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        radius: Tokens.rounding.large
        level: Surface.High

        ColumnLayout {
            id: body

            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.medium

            RowLayout {
                id: head

                Layout.fillWidth: true
                Layout.preferredHeight: 48
                Layout.maximumHeight: 48

                StyledText {
                    Layout.fillWidth: true
                    text: card.title
                    font: Tokens.font.title.small
                }

                StyledText {
                    visible: !!card.detail
                    text: card.detail
                    font: Tokens.font.label.large
                    color: Colours.palette.m3primary
                }
            }
        }
    }

    component Empty: ColumnLayout {
        id: empty

        property string icon
        property string text

        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Tokens.spacing.small

        Item {
            Layout.fillHeight: true
        }

        MaterialIcon {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: empty.icon
            fontStyle: Tokens.font.icon.extraLarge
            color: Colours.palette.m3outline
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: empty.text
            font: Tokens.font.body.medium
            color: Colours.palette.m3onSurfaceVariant
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
