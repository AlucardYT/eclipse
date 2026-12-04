pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import M3Shapes
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.widgets
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property var popouts

    readonly property bool isHorizontal: Config.bar.position === "top" || Config.bar.position === "bottom"
    readonly property MprisPlayer player: Players.active

    readonly property int maxLen: Config.bar.spotify.maxTitleLength
    readonly property string rawTitle: player?.trackTitle || Tr.tr("Spotify")
    readonly property string rawArtist: player?.trackArtist ?? ""
    readonly property bool isPlaying: player?.isPlaying ?? false
    readonly property real textWidth: Math.min(6 + titleMetrics.width + (rawArtist ? artistMetrics.width + dotMetrics.width + Tokens.spacing.small * 2 : 0), (root.maxLen + 12) * titleFont.averageCharacterWidth)

    readonly property var shapes: ({
            cookie: MaterialShape.Cookie12Sided,
            cookie7: MaterialShape.Cookie7Sided,
            clover: MaterialShape.Clover4Leaf,
            flower: MaterialShape.Clover8Leaf,
            sunny: MaterialShape.Sunny,
            burst: MaterialShape.SoftBurst,
            gem: MaterialShape.Gem,
            ghost: MaterialShape.Ghostish,
            circle: MaterialShape.Circle
        })

    implicitWidth: isHorizontal ? contentLayout.implicitWidth + contentLayout.anchors.leftMargin + Tokens.padding.large * 1.5 : Tokens.sizes.bar.innerWidth
    implicitHeight: isHorizontal ? Tokens.sizes.bar.innerWidth : contentLayout.implicitHeight + Tokens.padding.medium * 2

    color: Config.bar.spotify.background ? Colours.tPalette.m3surfaceContainer : Qt.alpha(Colours.tPalette.m3surfaceContainer, 0)
    radius: Tokens.rounding.full
    border.width: 2
    border.color: root.isPlaying ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3outline, 0.7)

    Behavior on border.color {
        CAnim {}
    }

    FontMetrics {
        id: titleFont

        font: root.Tokens.font.body.medium
    }

    TextMetrics {
        id: titleMetrics

        text: root.rawTitle
        font: titleFont.font
    }

    TextMetrics {
        id: artistMetrics

        text: root.rawArtist
        font: root.Tokens.font.body.medium
    }

    TextMetrics {
        id: dotMetrics

        text: "·"
        font: root.Tokens.font.body.medium
    }

    ServiceRef {
        service: Config.bar.spotify.showVisualiser ? Audio.cava : null
    }

    GridLayout {
        id: contentLayout

        anchors.verticalCenter: root.isHorizontal ? parent.verticalCenter : undefined
        anchors.horizontalCenter: root.isHorizontal ? undefined : parent.horizontalCenter
        anchors.left: root.isHorizontal ? parent.left : undefined
        anchors.top: root.isHorizontal ? undefined : parent.top
        anchors.leftMargin: Math.round((Tokens.sizes.bar.innerWidth - cover.implicitWidth) / 2)
        anchors.topMargin: Tokens.padding.medium
        columns: root.isHorizontal ? 3 : 1
        rows: root.isHorizontal ? 1 : 3
        rowSpacing: Tokens.spacing.small
        columnSpacing: Tokens.spacing.medium

        CoverArt {
            id: cover

            Layout.alignment: Qt.AlignCenter
            Layout.row: 0
            Layout.column: 0
            implicitWidth: Math.round(Tokens.sizes.bar.innerWidth * 0.72)
            implicitHeight: implicitWidth
            rotate: true
            shape.shape: root.shapes[ShellExtras.barMediaShape] ?? MaterialShape.Cookie12Sided
        }

        Item {
            id: textContainer

            Layout.alignment: Qt.AlignCenter
            Layout.row: root.isHorizontal ? 0 : (Config.bar.spotify.inverted ? 2 : 1)
            Layout.column: root.isHorizontal ? 1 : 0

            implicitWidth: root.isHorizontal ? root.textWidth : verticalTitle.implicitHeight
            implicitHeight: root.isHorizontal ? textColumn.implicitHeight : Math.min(verticalTitle.implicitWidth, root.maxLen * titleFont.averageCharacterWidth)

            Row {
                id: textColumn

                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                visible: root.isHorizontal
                spacing: Tokens.spacing.small

                StyledText {
                    id: titleLabel

                    width: Math.min(implicitWidth, parent.width - (artistLabel.visible ? artistLabel.width + dot.width + parent.spacing * 2 : 0))
                    text: root.rawTitle
                    font: Tokens.font.body.medium
                    color: root.isPlaying ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                    animate: true
                }

                StyledText {
                    id: dot

                    visible: artistLabel.visible
                    text: "·"
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3outline
                }

                StyledText {
                    id: artistLabel

                    visible: text.length > 0
                    width: Math.min(implicitWidth, textColumn.width * 0.42)
                    text: root.rawArtist
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3secondary
                    elide: Text.ElideRight
                    animate: true
                }
            }

            StyledText {
                id: verticalTitle

                anchors.centerIn: parent
                visible: !root.isHorizontal
                width: Math.min(implicitWidth, root.maxLen * titleFont.averageCharacterWidth)
                text: root.rawTitle
                font: Tokens.font.body.small
                color: root.isPlaying ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                elide: Text.ElideRight
                rotation: Config.bar.spotify.inverted ? 270 : 90
            }
        }

        Item {
            Layout.alignment: Qt.AlignCenter
            Layout.row: root.isHorizontal ? 0 : (Config.bar.spotify.inverted ? 1 : 2)
            Layout.column: root.isHorizontal ? 2 : 0

            visible: Config.bar.spotify.showVisualiser
            implicitWidth: root.isHorizontal ? (visible ? 24 : 0) : 22
            implicitHeight: root.isHorizontal ? 22 : (visible ? 24 : 0)

            Item {
                anchors.centerIn: parent
                width: 24
                height: 20

                rotation: root.isHorizontal ? 0 : 90

                Repeater {
                    model: 5

                    Rectangle {
                        id: barItem

                        required property int index

                        readonly property real cavaVal: (Audio.cava && Audio.cava.values && Audio.cava.values.length > index * 2) ? Audio.cava.values[index * 2] : 0
                        readonly property real rawHeight: root.isPlaying ? Math.max(3, Math.min(20, 3 + cavaVal * 17)) : 3

                        property real animHeight: 3

                        x: index * 5
                        width: 3
                        height: Math.round(animHeight)
                        y: Math.round((20 - height) / 2)
                        radius: 1.5
                        color: Colours.palette.m3primary

                        Behavior on animHeight {
                            NumberAnimation {
                                duration: 50
                                easing.type: Easing.OutQuad
                            }
                        }

                        Binding {
                            target: barItem
                            property: "animHeight"
                            value: barItem.rawHeight
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton | Qt.BackButton | Qt.ForwardButton
        onClicked: event => {
            if (event.button === Qt.MiddleButton)
                root.player?.togglePlaying();
            else if (event.button === Qt.ForwardButton)
                root.player?.next();
            else if (event.button === Qt.BackButton)
                root.player?.previous();
        }
    }
}
