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

    readonly property int time: Ii.TimerService.stopwatchTime
    readonly property bool running: Ii.TimerService.stopwatchRunning
    readonly property var laps: Array.from(Ii.TimerService.stopwatchLaps ?? [])

    function format(t: int): string {
        const s = Math.floor(t / 100);
        const h = Math.floor(s / 3600);
        const tail = `${String(Math.floor(s % 3600 / 60)).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
        return h > 0 ? `${h}:${tail}` : tail;
    }

    function cents(t: int): string {
        return String(Math.floor(t % 100)).padStart(2, "0");
    }

    implicitWidth: 840
    implicitHeight: 400

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.large

        PanelCard {
            Layout.preferredWidth: 3

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 4

                StyledText {
                    text: root.format(root.time)
                    font.family: Tokens.font.headline.medium.family
                    font.pointSize: Tokens.font.headline.medium.pointSize * 2.8
                    font.weight: root.running ? Font.DemiBold : Font.Normal
                    color: root.time > 0 ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    Layout.alignment: Qt.AlignBaseline
                    text: root.cents(root.time)
                    font.family: Tokens.font.title.large.family
                    font.pointSize: Tokens.font.title.large.pointSize * 1.3
                    color: Colours.palette.m3primary
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.spacing.medium
                spacing: Tokens.spacing.large

                IconButton {
                    icon: "restart_alt"
                    type: IconButton.Tonal
                    font: Tokens.font.icon.large
                    enabled: root.time > 0
                    onClicked: Ii.TimerService.stopwatchReset()
                }

                IconButton {
                    icon: root.running ? "pause" : "play_arrow"
                    type: IconButton.Filled
                    font: Tokens.font.icon.extraLarge
                    onClicked: Ii.TimerService.toggleStopwatch()
                }

                IconButton {
                    icon: "flag"
                    type: IconButton.Tonal
                    font: Tokens.font.icon.large
                    enabled: root.running
                    onClicked: Ii.TimerService.stopwatchRecordLap()
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }

        PanelCard {
            Layout.preferredWidth: 2
            title: Tr.tr("Laps")
            detail: root.laps.length ? String(root.laps.length) : ""

            EmptyState {
                visible: root.laps.length === 0
                icon: "flag"
                text: Tr.tr("No laps yet")
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.laps.length > 0
                clip: true
                spacing: Tokens.spacing.extraSmall
                model: root.laps.slice().reverse()

                delegate: RowLayout {
                    id: lap

                    required property var modelData
                    required property int index
                    readonly property int number: root.laps.length - index
                    readonly property int split: modelData - (root.laps[number - 2] ?? 0)

                    width: ListView.view.width
                    spacing: Tokens.spacing.small

                    StyledText {
                        Layout.preferredWidth: 72
                        text: Tr.tr("Lap %1").arg(lap.number)
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: `+${root.format(lap.split)}.${root.cents(lap.split)}`
                        font: Tokens.font.body.small
                        color: Colours.palette.m3outline
                    }

                    StyledText {
                        text: `${root.format(lap.modelData)}.${root.cents(lap.modelData)}`
                        font: Tokens.font.label.large
                    }
                }
            }
        }
    }
}
