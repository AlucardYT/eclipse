pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.dashboard as Dash

FloatingWindow {
    id: win

    signal dismissed

    title: "Elo"
    color: Colours.tPalette.m3surface
    surfaceFormat.opaque: false
    implicitWidth: 1080
    implicitHeight: 720
    minimumSize.width: 900
    minimumSize.height: 560

    contentItem.Config.screen: screen?.name ?? ""
    contentItem.Tokens.screen: screen?.name ?? ""

    onVisibleChanged: if (!visible)
        dismissed()

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.dismissed()
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.extraLarge

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tokens.spacing.large

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                MaterialIcon {
                    text: "phonelink"
                    color: Colours.palette.m3primary
                    fontStyle: Tokens.font.icon.large
                }

                StyledText {
                    text: "Elo"
                    font: Tokens.font.headline.small
                }

                StyledRect {
                    implicitWidth: stateRow.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: stateRow.implicitHeight + Tokens.padding.small
                    radius: Tokens.rounding.full
                    color: Elo.connected ? Colours.palette.m3primaryContainer : Colours.tPalette.m3surfaceContainerHigh

                    Row {
                        id: stateRow

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.extraSmall

                        StyledRect {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 8
                            height: 8
                            radius: 4
                            color: Elo.connected ? Colours.palette.m3primary : Elo.running ? Colours.palette.m3tertiary : Colours.palette.m3outline
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Elo.connected ? Tr.tr("Connected") : Elo.running ? Tr.tr("Waiting for phone") : Tr.tr("Elo is off")
                            color: Elo.connected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.medium
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    visible: !Elo.running
                    type: IconButton.Text
                    icon: "play_arrow"
                    onClicked: Elo.start()
                }
            }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentHeight: tab.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Dash.EloTab {
                    id: tab

                    width: parent.width
                }
            }
        }

        ColumnLayout {
            Layout.preferredWidth: 340
            Layout.maximumWidth: 340
            Layout.fillHeight: true
            spacing: Tokens.spacing.large

            StyledText {
                Layout.topMargin: Tokens.padding.small
                text: Tr.tr("Controls")
                font: Tokens.font.title.medium
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Tokens.spacing.small
                rowSpacing: Tokens.spacing.small

                Tile {
                    icon: Elo.mirroring ? "cast_connected" : "cast"
                    title: Tr.tr("Display")
                    subtitle: Elo.mirroring ? Tr.tr("Mirroring") : Tr.tr("Mirror")
                    checked: Elo.mirroring
                    dimmed: !Elo.connected
                    onPressed: Elo.mirroring ? Elo.mirrorStop() : Elo.mirror()
                }

                Tile {
                    icon: Elo.cameraOn ? "videocam" : "videocam_off"
                    title: Tr.tr("Camera")
                    subtitle: Elo.camera?.error ? Elo.camera.error : Elo.cameraStarting ? Tr.tr("Starting…") : Elo.cameraOn ? Tr.tr("Webcam on") : Tr.tr("Off")
                    checked: Elo.cameraOn || Elo.cameraStarting
                    dimmed: !Elo.connected && !Elo.cameraOn
                    onPressed: Elo.setCamera(!(Elo.cameraOn || Elo.cameraStarting))
                }

                Tile {
                    icon: Elo.micOn ? "mic" : "mic_off"
                    title: Tr.tr("Microphone")
                    subtitle: Elo.mic?.error ? Elo.mic.error : Elo.micStarting ? Tr.tr("Starting…") : Elo.micOn ? Tr.tr("From phone") : Tr.tr("Off")
                    checked: Elo.micOn || Elo.micStarting
                    dimmed: !Elo.connected && !Elo.micOn
                    onPressed: Elo.setMic(!(Elo.micOn || Elo.micStarting))
                }

                Tile {
                    icon: "ring_volume"
                    title: Tr.tr("Ring")
                    subtitle: Tr.tr("Find phone")
                    dimmed: !Elo.connected
                    onPressed: Elo.ring()
                }

                Tile {
                    icon: "upload_file"
                    title: Tr.tr("File")
                    subtitle: Tr.tr("Send to phone")
                    dimmed: !Elo.connected
                    onPressed: Elo.pickFiles()
                }

                Tile {
                    icon: "content_paste_go"
                    title: Tr.tr("Clipboard")
                    subtitle: Tr.tr("Send clipboard")
                    dimmed: !Elo.connected
                    onPressed: Elo.sendClip()
                }

                Tile {
                    icon: "wallpaper"
                    title: Tr.tr("Wallpaper")
                    subtitle: Tr.tr("Set as phone wallpaper")
                    dimmed: !Elo.connected
                    onPressed: Elo.wallToPhone()
                }

                Tile {
                    icon: "qr_code_2"
                    title: Tr.tr("Pair")
                    subtitle: Tr.tr("New phone")
                    dimmed: !Elo.running
                    onPressed: Elo.open()
                }
            }

            Surface {
                Layout.fillWidth: true
                implicitHeight: camCol.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large

                ColumnLayout {
                    id: camCol

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.small

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: "photo_camera"
                            color: Colours.palette.m3primary
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: Tr.tr("Webcam")
                            font: Tokens.font.label.large
                        }

                        StyledText {
                            text: `${Elo.camera?.res ?? ""} · ${Elo.camera?.fps ?? ""} fps`
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: [
                                { id: "front", label: Tr.tr("Front"), icon: "face" },
                                { id: "back", label: Tr.tr("Rear"), icon: "landscape" }
                            ]

                            StyledRect {
                                id: option

                                required property var modelData
                                readonly property bool selected: (Elo.camera?.facing ?? "front") === modelData.id

                                Layout.fillWidth: true
                                implicitHeight: 40
                                radius: Tokens.rounding.full
                                color: selected ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHigh

                                StateLayer {
                                    radius: option.radius
                                    color: Colours.palette.m3onSurface
                                    onClicked: Elo.cameraFacing(option.modelData.id)
                                }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: Tokens.spacing.extraSmall

                                    MaterialIcon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: option.modelData.icon
                                        fill: option.selected ? 1 : 0
                                        color: option.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                    }

                                    StyledText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: option.modelData.label
                                        color: option.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                        font: Tokens.font.label.large
                                    }
                                }
                            }
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Shows up in apps as %1").arg(Elo.camera?.device ?? "/dev/video42")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Item {
                    Layout.fillWidth: true
                }

                IconTextButton {
                    type: IconTextButton.Text
                    icon: "open_in_new"
                    text: Tr.tr("Classic Elo")
                    onClicked: Elo.open()
                }
            }
        }
    }

    component Tile: StyledRect {
        id: tile

        property string icon
        property string title
        property string subtitle
        property bool checked
        property bool dimmed
        signal pressed

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: row.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.large
        color: checked ? Colours.palette.m3secondary : Colours.tPalette.m3surfaceContainerHigh
        opacity: dimmed ? 0.5 : 1

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            radius: tile.radius
            disabled: tile.dimmed
            color: tile.checked ? Colours.palette.m3onSecondary : Colours.palette.m3onSurface
            onClicked: tile.pressed()
        }

        RowLayout {
            id: row

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Tokens.padding.large
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: tile.icon
                fill: tile.checked ? 1 : 0
                color: tile.checked ? Colours.palette.m3onSecondary : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: tile.title
                    color: tile.checked ? Colours.palette.m3onSecondary : Colours.palette.m3onSurface
                    font: Tokens.font.label.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: tile.subtitle
                    color: tile.checked ? Qt.alpha(Colours.palette.m3onSecondary, 0.75) : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }
        }
    }
}
