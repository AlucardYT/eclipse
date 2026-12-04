pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtMultimedia
import Quickshell
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n

StyledFlickable {
    id: root

    required property ShellScreen screen

    readonly property var optional: Features.registry.filter(f => !f.core)
    readonly property int onCount: optional.filter(f => Features.on(f.id)).length
    readonly property int widgetCount: Features.on("widgets") ? Widgets.instancias.filter(i => Widgets.localDe(i) === "mesa").length : 0
    readonly property int panelCount: [Config.dashboard.showDashboard, Config.dashboard.showMedia, Config.dashboard.showPerformance, ShellExtras.dashElo, Config.dashboard.showWeather, Config.dashboard.showTerminal].filter(x => x).length
    readonly property string wall: Wallpapers.actualCurrent
    readonly property bool video: Wallpapers.isVideo(wall)
    readonly property bool wide: width > 1250
    readonly property var presets: Presets.visibleList.filter(p => p.id === Presets.atual).concat(Presets.visibleList.filter(p => p.id !== Presets.atual))

    readonly property string eyebrow: {
        const s = Time.date.toLocaleDateString(Tr.locale, "dddd, d MMMM");
        return s.charAt(0).toUpperCase() + s.slice(1);
    }
    readonly property string title: Tr.tr("Your Eclipse")

    function side(position: string): string {
        return {
            left: Tr.tr("left"),
            right: Tr.tr("right"),
            top: Tr.tr("top"),
            bottom: Tr.tr("bottom")
        }[position] ?? position;
    }

    function relative(time: real): string {
        const minutes = Math.floor((Date.now() - time) / 60000);
        if (minutes < 1)
            return Tr.tr("now");
        if (minutes < 60)
            return Tr.tr("%1 min").arg(minutes);
        return Tr.tr("%1 h").arg(Math.floor(minutes / 60));
    }

    contentHeight: content.implicitHeight + Tokens.padding.extraLarge * 2
    flickableDirection: Flickable.VerticalFlick

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.extraLarge
        anchors.topMargin: Tokens.padding.small
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        spacing: Tokens.spacing.large

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.large

            StyledClippingRect {
                id: wallCard

                Layout.fillWidth: true
                Layout.preferredWidth: 2
                implicitHeight: Math.round(width * 9 / 16)
                radius: Tokens.rounding.extraLarge
                color: Colours.tPalette.m3surfaceContainer

                Image {
                    anchors.fill: parent
                    source: root.wall ? `file://${Wallpapers.getThumbnailPath(root.wall)}` : ""
                    sourceSize.width: 1280
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                MediaPlayer {
                    id: player

                    source: root.video ? `file://${root.wall}` : ""
                    loops: MediaPlayer.Infinite
                    videoOutput: videoOut
                    autoPlay: true
                    onSourceChanged: if (source != "")
                        play()
                    onMediaStatusChanged: if (mediaStatus === MediaPlayer.LoadedMedia && playbackState !== MediaPlayer.PlayingState)
                        play()
                }

                VideoOutput {
                    id: videoOut

                    anchors.fill: parent
                    visible: root.video && player.playbackState === MediaPlayer.PlayingState && player.position > 0
                    fillMode: VideoOutput.PreserveAspectCrop
                }

                Pin {
                    readonly property string pos: Config.bar.position

                    icon: "side_navigation"
                    text: Tr.tr("Bar · %1").arg(root.side(pos))
                    x: pos === "right" ? wallCard.width - width - Tokens.padding.large : Tokens.padding.large
                    y: pos === "bottom" ? wallCard.height - height - Tokens.padding.large : pos === "top" ? Tokens.padding.large : (wallCard.height - height) / 2
                    onClicked: SettingsUi.go("bar")
                }

                Pin {
                    readonly property string pos: ShellExtras.dashEdge

                    icon: "dashboard"
                    text: Tr.tr("Panel · %1").arg(root.side(pos))
                    x: pos === "left" ? Tokens.padding.large : pos === "right" ? wallCard.width - width - Tokens.padding.large : (wallCard.width - width) / 2
                    y: pos === "top" ? Tokens.padding.large : pos === "bottom" ? wallCard.height - height - Tokens.padding.large * 2 - 32 : wallCard.height * 0.3
                    onClicked: SettingsUi.go("panels")
                }

                Pin {
                    readonly property string pos: ShellExtras.dockEdge

                    visible: Features.on("dock")
                    icon: "dock_to_bottom"
                    text: Tr.tr("Dock · %1").arg(root.side(pos))
                    x: pos === "left" ? Tokens.padding.large : pos === "right" ? wallCard.width - width - Tokens.padding.large : (wallCard.width - width) / 2
                    y: pos === "top" ? Tokens.padding.large * 2 + 32 : pos === "bottom" ? wallCard.height - height - Tokens.padding.large : wallCard.height * 0.6
                    onClicked: SettingsUi.go("panels")
                }

                Pin {
                    icon: "right_panel_open"
                    text: Tr.tr("Sidebar · right")
                    x: wallCard.width - width - Tokens.padding.large
                    y: (wallCard.height - height) / 2
                    onClicked: SettingsUi.go("panels")
                }

                Pin {
                    visible: Config.bar.position !== "bottom"
                    icon: root.video ? "movie" : "image"
                    text: root.wall.split("/").pop()
                    maxWidth: wallCard.width * 0.3
                    x: Tokens.padding.large
                    y: wallCard.height - height - Tokens.padding.large
                    onClicked: SettingsUi.go("desktop")
                }

                StyledRect {
                    id: palettePin

                    x: wallCard.width - width - Tokens.padding.large
                    y: wallCard.height - height - Tokens.padding.large
                    implicitWidth: swatchRow.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: 40
                    radius: Tokens.rounding.full
                    color: paletteArea.containsMouse ? Colours.palette.m3primaryContainer : Qt.alpha(Colours.palette.m3surface, 0.86)

                    Behavior on color {
                        CAnim {}
                    }

                    Row {
                        id: swatchRow

                        anchors.centerIn: parent
                        spacing: 4

                        Repeater {
                            model: [
                                {
                                    c: Colours.palette.m3primary,
                                    s: MaterialShape.Cookie9Sided
                                },
                                {
                                    c: Colours.palette.m3secondary,
                                    s: MaterialShape.Clover4Leaf
                                },
                                {
                                    c: Colours.palette.m3tertiary,
                                    s: MaterialShape.Flower
                                },
                                {
                                    c: Colours.palette.m3primaryContainer,
                                    s: MaterialShape.SoftBurst
                                },
                                {
                                    c: Colours.palette.m3surfaceContainerHighest,
                                    s: MaterialShape.Puffy
                                }
                            ]

                            MaterialShape {
                                required property var modelData

                                implicitSize: 28
                                shape: modelData.s
                                color: modelData.c
                            }
                        }
                    }

                    MouseArea {
                        id: paletteArea

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SettingsUi.go("appearance")
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                spacing: Tokens.spacing.large

                StatTile {
                    Layout.fillHeight: true
                    icon: "widgets"
                    label: Tr.tr("Widgets")
                    value: root.widgetCount
                    shape: MaterialShape.Cookie12Sided
                    target: "desktop"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.large

                    StatTile {
                        compact: true
                        icon: "dashboard"
                        label: Tr.tr("Panel tabs")
                        value: root.panelCount
                        suffix: "/ 6"
                        shape: MaterialShape.Clover4Leaf
                        target: "panels"
                    }

                    StatTile {
                        compact: true
                        icon: "extension"
                        label: Tr.tr("Modules on")
                        value: root.onCount
                        suffix: `/ ${root.optional.length}`
                        shape: MaterialShape.Flower
                        target: "modules"
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.large

            Card {
                Layout.preferredWidth: 1
                Layout.alignment: Qt.AlignTop
                title: Tr.tr("This computer")

                StyledText {
                    text: SysInfo.hostname || SysInfo.user
                    font.family: Tokens.font.headline.medium.family
                    font.pointSize: Tokens.font.headline.medium.pointSize * 1.1
                }

                Repeater {
                    model: [
                        {
                            k: Tr.tr("System"),
                            v: SysInfo.osPrettyName
                        },
                        {
                            k: Tr.tr("Kernel"),
                            v: SysInfo.kernel
                        },
                        {
                            k: Tr.tr("Session"),
                            v: SysInfo.wm
                        },
                        {
                            k: Tr.tr("Up for"),
                            v: SysInfo.uptimeShort || SysInfo.uptime
                        }
                    ]

                    RowLayout {
                        id: info

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: Tokens.spacing.large

                        StyledText {
                            text: info.modelData.k
                            font: Tokens.font.body.small
                            color: Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignRight
                            text: info.modelData.v ?? ""
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            Card {
                Layout.preferredWidth: 1
                Layout.alignment: Qt.AlignTop
                visible: root.presets.length > 0
                title: Tr.tr("Presets · %1").arg(Presets.visibleList.length)

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: Tokens.spacing.medium
                    rowSpacing: Tokens.spacing.medium

                    Repeater {
                        model: root.presets.slice(0, 4)

                        StyledClippingRect {
                            id: preset

                            required property var modelData

                            readonly property bool current: Presets.atual === modelData.id

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: Math.round(width * 9 / 16)
                            radius: Tokens.rounding.large
                            color: Colours.tPalette.m3surfaceContainerHigh

                            Image {
                                anchors.fill: parent
                                source: preset.modelData.previa
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                sourceSize.width: 320
                            }

                            StyledRect {
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                anchors.margins: Tokens.padding.small
                                implicitWidth: presetName.width + Tokens.padding.medium * 2
                                implicitHeight: presetName.implicitHeight + Tokens.padding.small
                                radius: Tokens.rounding.full
                                color: preset.current ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3surface, 0.85)

                                StyledText {
                                    id: presetName

                                    anchors.centerIn: parent
                                    width: Math.min(implicitWidth, preset.width - Tokens.padding.medium * 4)
                                    text: preset.modelData.nome ?? preset.modelData.id
                                    font: Tokens.font.label.medium
                                    color: preset.current ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                    elide: Text.ElideRight
                                }
                            }

                            StyledRect {
                                anchors.fill: parent
                                radius: preset.radius
                                color: "transparent"
                                border.width: preset.current ? 2 : 0
                                border.color: Colours.palette.m3primary
                            }

                            StateLayer {
                                radius: preset.radius
                                color: Colours.palette.m3onSurface
                                onClicked: Presets.aplicar(preset.modelData.id, true)
                            }
                        }
                    }
                }
            }

            Card {
                Layout.preferredWidth: 1
                Layout.alignment: Qt.AlignTop
                visible: SettingsUi.recent.length > 0
                title: Tr.tr("Recent changes")

                Repeater {
                    model: SettingsUi.recent.slice(0, 3)

                    RowLayout {
                        id: change

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: change.modelData.icon
                            color: Colours.palette.m3primary
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: change.modelData.label
                                font: Tokens.font.body.medium
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: change.modelData.detail
                                font: Tokens.font.body.small
                                color: Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideRight
                            }
                        }

                        StyledText {
                            text: root.relative(change.modelData.time)
                            font: Tokens.font.label.small
                            color: Colours.palette.m3outline
                        }
                    }
                }

                TextButton {
                    Layout.alignment: Qt.AlignRight
                    text: Tr.tr("Undo")
                    type: TextButton.Tonal
                    onClicked: SettingsUi.undo()
                }
            }
        }
    }

    component Pin: StyledRect {
        id: pin

        property string icon
        property string text
        property real maxWidth: 260

        signal clicked

        implicitWidth: Math.min(pinRow.implicitWidth + Tokens.padding.medium * 2, maxWidth)
        implicitHeight: 32
        radius: Tokens.rounding.full
        color: pinArea.containsMouse ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3surface, 0.86)

        Behavior on color {
            CAnim {}
        }

        Row {
            id: pinRow

            anchors.verticalCenter: parent.verticalCenter
            x: Tokens.padding.medium
            spacing: 6

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: pin.icon
                fontStyle: Tokens.font.icon.small
                color: pinArea.containsMouse ? Colours.palette.m3onPrimary : Colours.palette.m3primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, pin.maxWidth - Tokens.padding.medium * 2 - 26)
                text: pin.text
                font: Tokens.font.label.large
                elide: Text.ElideMiddle
                color: pinArea.containsMouse ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            }
        }

        MouseArea {
            id: pinArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pin.clicked()
        }
    }

    component Card: StyledRect {
        id: card

        property string title
        default property alias items: body.data

        Layout.fillWidth: true
        implicitHeight: body.implicitHeight + Tokens.padding.largeIncreased * 2
        radius: Tokens.rounding.extraLarge
        color: Colours.tPalette.m3surfaceContainer

        ColumnLayout {
            id: body

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.medium

            StyledText {
                text: card.title
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }
        }
    }
}
