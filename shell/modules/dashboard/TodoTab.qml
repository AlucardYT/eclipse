pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.widgets.ii as Ii
import "focus"

Item {
    id: root

    readonly property var all: Array.from(Ii.Todo.list ?? []).map((t, i) => ({
                task: t,
                index: i
            }))
    readonly property var pending: all.filter(t => t.task.done !== true)
    readonly property var done: all.filter(t => t.task.done === true)

    implicitWidth: 840
    implicitHeight: 400

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.large

        PanelCard {
            Layout.preferredWidth: 3
            title: Tr.tr("To-do")
            detail: root.pending.length ? String(root.pending.length) : ""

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

            EmptyState {
                visible: root.pending.length === 0
                icon: "checklist"
                text: Tr.tr("Nothing to do")
            }

            TaskList {
                visible: root.pending.length > 0
                model: root.pending
            }
        }

        PanelCard {
            Layout.preferredWidth: 2
            title: Tr.tr("Completed")
            detail: root.done.length ? String(root.done.length) : ""
            actions: [
                TextButton {
                    visible: root.done.length > 0
                    text: Tr.tr("Clear")
                    onClicked: Ii.Todo.clearDone()
                }
            ]

            EmptyState {
                visible: root.done.length === 0
                icon: "task_alt"
                text: Tr.tr("Nothing done yet")
            }

            TaskList {
                visible: root.done.length > 0
                model: root.done
            }
        }
    }

    component TaskList: ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: Tokens.spacing.extraSmall

        delegate: RowLayout {
            id: task

            required property var modelData
            readonly property bool finished: modelData.task.done === true

            width: ListView.view.width
            spacing: Tokens.spacing.small

            IconButton {
                icon: task.finished ? "check_circle" : "radio_button_unchecked"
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
                font.strikeout: task.finished
                color: task.finished ? Colours.palette.m3outline : Colours.palette.m3onSurface
            }

            IconButton {
                icon: "close"
                type: IconButton.Text
                font: Tokens.font.icon.small
                onClicked: Ii.Todo.remove(task.modelData.index)
            }
        }
    }
}
