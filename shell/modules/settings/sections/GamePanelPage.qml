pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.services
import qs.modules.settings.common
import qs.modules.gamepanel
import qs.i18n

PageBase {
    id: root

    property string daemonState: ""

    title: Tr.tr("Game panel")

    Component.onCompleted: checkDaemon()

    function checkDaemon(): void {
        daemonProc.running = true;
    }

    component Chips: ConnectedRect {
        id: chips

        property string label
        property list<string> values
        property list<string> labels
        property string current
        signal picked(string value)

        Layout.fillWidth: true
        implicitHeight: chipCol.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: chipCol

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                text: chips.label
                font: Tokens.font.body.small
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: chips.labels

                    delegate: StyledRect {
                        id: chip

                        required property string modelData
                        required property int index
                        readonly property bool selected: chips.values[index] === chips.current

                        implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        StateLayer {
                            radius: chip.radius
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: chips.picked(chips.values[chip.index])
                        }

                        StyledText {
                            id: chipText

                            anchors.centerIn: parent
                            text: chip.modelData
                            font: Tokens.font.body.small
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Process {
            id: daemonProc

            command: ["systemctl", "--user", "is-active", "painel-daemon"]
            stdout: StdioCollector {
                onStreamFinished: root.daemonState = text.trim()
            }
        }

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Game panel")
            subtext: GamePanelConfig.enabled ? Tr.tr("Super + G opens and closes; Esc also closes") : Tr.tr("Disabled: the shortcut does nothing")
            checked: GamePanelConfig.enabled
            onToggled: GamePanelConfig.enabled = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Controller Guide button")
            subtext: Tr.tr("Guide/PS/Xbox opens and closes the panel (needs painel-daemon)")
            checked: GamePanelConfig.guideButton
            onToggled: GamePanelConfig.guideButton = checked
        }

        RowButton {
            Layout.fillWidth: true
            icon: root.daemonState === "active" ? "check_circle" : "error"
            text: Tr.tr("painel-daemon")
            subtext: root.daemonState === "active" ? Tr.tr("Running (controller, metrics and end game)") : Tr.tr("Stopped: click to start")
            onClicked: {
                Quickshell.execDetached(["systemctl", "--user", "restart", "painel-daemon"]);
                restartCheck.restart();
            }

            Timer {
                id: restartCheck

                interval: 800
                onTriggered: root.checkDaemon()
            }
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "sports_esports"
            text: Tr.tr("Open the panel now")
            onClicked: GamePanel.show()
        }

        SectionHeader {
            text: Tr.tr("Appearance")
        }

        SliderRow {
            property real live: -1

            first: true
            Layout.fillWidth: true
            icon: "contrast"
            label: Tr.tr("Dim the game")
            value: live >= 0 ? live : GamePanelConfig.dim / 0.9
            valueLabel: Math.round((live >= 0 ? live * 0.9 : GamePanelConfig.dim) * 100) + "%"

            onMoved: v => live = v
            onReleased: {
                GamePanelConfig.dim = Math.round(live * 0.9 * 100) / 100;
                live = -1;
            }
        }

        SliderRow {
            property real live: -1

            last: true
            Layout.fillWidth: true
            icon: "gif_box"
            label: Tr.tr("GIF size")
            value: live >= 0 ? live : (GamePanelConfig.gifScale - 0.1) / 2.9
            valueLabel: Math.round((live >= 0 ? 0.1 + live * 2.9 : GamePanelConfig.gifScale) * 100) + "%"

            onMoved: v => live = v
            onReleased: {
                GamePanelConfig.gifScale = Math.round((0.1 + live * 2.9) * 100) / 100;
                live = -1;
            }
        }

        SectionHeader {
            text: Tr.tr("Performance")
        }

        Chips {
            first: true
            last: true
            label: Tr.tr("Metrics interval (only while the window is visible)")
            values: ["250", "500", "1000", "2000"]
            labels: ["250 ms", "500 ms", "1 s", "2 s"]
            current: String(GamePanelConfig.metricsInterval)
            onPicked: v => GamePanelConfig.metricsInterval = parseInt(v)
        }

        SectionHeader {
            text: Tr.tr("When a game opens")
        }

        InfoRow {
            first: true
            Layout.fillWidth: true
            icon: GamePanel.gameRunning ? "sports_esports" : "videogame_asset_off"
            label: Tr.tr("Game now")
            value: GamePanel.gameRunning ? (GamePanel.gameName || Tr.tr("registered in gamemode")) : Tr.tr("none")
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Automatic do not disturb")
            subtext: Tr.tr("Turns on when the game opens and off when it closes")
            checked: GamePanelConfig.autoDnd
            onToggled: GamePanelConfig.autoDnd = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Automatic clips (Vice)")
            subtext: Tr.tr("Starts Vice's replay when the game opens")
            checked: GamePanelConfig.autoClips
            onToggled: GamePanelConfig.autoClips = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            enabled: GamePanelConfig.autoClips
            text: Tr.tr("Stop Vice when the game closes")
            subtext: Tr.tr("Only if the panel started it")
            checked: GamePanelConfig.stopClipsOnExit
            onToggled: GamePanelConfig.stopClipsOnExit = checked
        }

        Repeater {
            model: GamePanelConfig.games ?? []

            delegate: TextFieldRow {
                id: gameRow

                required property string modelData
                required property int index

                Layout.fillWidth: true
                label: Tr.tr("Game %1").arg(index + 1)
                subtext: Tr.tr("Window class (regex); empty removes")
                value: modelData
                onEditingFinished: v => {
                    const g = (GamePanelConfig.games ?? []).slice();
                    if (v.trim() === "")
                        g.splice(gameRow.index, 1);
                    else
                        g[gameRow.index] = v.trim();
                    GamePanelConfig.games = g;
                }
            }
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "add"
            text: Tr.tr("Add the focused app now")
            subtext: GamePanel.lastClass ? GamePanel.lastClass : Tr.tr("Focus the game and come back here")
            disabled: !GamePanel.lastClass
            onClicked: {
                const re = "^" + GamePanel.lastClass.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + "$";
                if (!(GamePanelConfig.games ?? []).includes(re))
                    GamePanelConfig.games = [...(GamePanelConfig.games ?? []), re];
            }
        }

        SectionHeader {
            text: Tr.tr("Windows")
        }

        Repeater {
            model: Object.keys(GamePanel.windowDefs)

            delegate: ToggleRow {
                required property string modelData
                required property int index

                first: index === 0
                Layout.fillWidth: true
                text: GamePanel.windowDefs[modelData].title
                subtext: GamePanelConfig.win(modelData).pinned ? Tr.tr("Open and pinned") : Tr.tr("Open in the panel")
                checked: GamePanel.winOpen(modelData)
                onToggled: GamePanelConfig.setWin(modelData, { open: checked })
            }
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "restart_alt"
            text: Tr.tr("Reset positions")
            subtext: Tr.tr("Moves every window back to its default place")
            onClicked: GamePanelConfig.resetPositions()
        }
    }
}
