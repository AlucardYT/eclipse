pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import M3Shapes
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

StyledClippingRect {
    id: root

    readonly property var swatches: [
        {
            name: Tr.tr("Primary"),
            colour: Colours.palette.m3primary,
            shape: MaterialShape.Cookie9Sided
        },
        {
            name: Tr.tr("Secondary"),
            colour: Colours.palette.m3secondary,
            shape: MaterialShape.Clover4Leaf
        },
        {
            name: Tr.tr("Tertiary"),
            colour: Colours.palette.m3tertiary,
            shape: MaterialShape.Flower
        },
        {
            name: Tr.tr("Container"),
            colour: Colours.palette.m3primaryContainer,
            shape: MaterialShape.SoftBurst
        },
        {
            name: Tr.tr("Surface"),
            colour: Colours.palette.m3surfaceContainerHighest,
            shape: MaterialShape.Puffy
        },
        {
            name: Tr.tr("Outline"),
            colour: Colours.palette.m3outline,
            shape: MaterialShape.Gem
        }
    ]

    function pretty(text: string): string {
        return text ? text.charAt(0).toUpperCase() + text.slice(1) : "";
    }

    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surfaceContainer

    MaterialShape {
        x: root.width - implicitSize * 0.6
        y: -implicitSize * 0.35
        implicitSize: 260
        shape: MaterialShape.Cookie12Sided
        color: Qt.alpha(Colours.palette.m3primaryContainer, 0.45)
    }

    StateLayer {
        radius: root.radius
        color: Colours.palette.m3onSurface
        onClicked: SettingsUi.go("appearance")
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.small

        StyledText {
            text: Tr.tr("Palette")
            font: Tokens.font.label.large
            color: Colours.palette.m3primary
        }

        StyledText {
            Layout.fillWidth: true
            text: root.pretty(Colours.scheme === "dynamic" ? Tr.tr("From the wallpaper") : Colours.scheme)
            font.family: Tokens.font.headline.medium.family
            font.pointSize: Tokens.font.headline.medium.pointSize * 1.1
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            text: [root.pretty(Colours.variant), Colours.light ? Tr.tr("light") : Tr.tr("dark")].filter(x => x).join(" · ")
            font: Tokens.font.body.small
            color: Colours.palette.m3onSurfaceVariant
        }

        Item {
            Layout.fillHeight: true
        }

        GridLayout {
            Layout.alignment: Qt.AlignHCenter
            columns: 3
            rowSpacing: Tokens.spacing.large
            columnSpacing: Tokens.spacing.medium

            Repeater {
                model: root.swatches

                ColumnLayout {
                    id: swatch

                    required property var modelData

                    Layout.preferredWidth: 92
                    spacing: Tokens.spacing.small

                    MaterialShape {
                        Layout.alignment: Qt.AlignHCenter
                        implicitSize: 58
                        shape: swatch.modelData.shape
                        color: swatch.modelData.colour

                        Behavior on color {
                            CAnim {}
                        }
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: swatch.modelData.name
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }
            }
        }
    }
}
