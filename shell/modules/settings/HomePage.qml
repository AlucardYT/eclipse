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

StyledFlickable {
    id: root

    required property ShellScreen screen

    readonly property var optional: Features.registry.filter(f => !f.core)
    readonly property int onCount: optional.filter(f => Features.on(f.id)).length
    readonly property bool wide: width > 1250

    readonly property string eyebrow: {
        const s = Time.date.toLocaleDateString(Tr.locale, "dddd, d MMMM");
        return s.charAt(0).toUpperCase() + s.slice(1);
    }
    readonly property string title: Tr.tr("Your Eclipse")

    contentHeight: content.implicitHeight + Tokens.padding.extraLarge * 2
    flickableDirection: Flickable.VerticalFlick

    function relative(time: real): string {
        const minutes = Math.floor((Date.now() - time) / 60000);
        if (minutes < 1)
            return Tr.tr("now");
        if (minutes < 60)
            return Tr.tr("%1 min").arg(minutes);
        return Tr.tr("%1 h").arg(Math.floor(minutes / 60));
    }

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.extraLarge
        anchors.topMargin: Tokens.padding.small
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        spacing: Tokens.spacing.extraLarge


        GridLayout {
            Layout.fillWidth: true
            columns: root.wide ? 2 : 1
            columnSpacing: Tokens.spacing.extraLarge
            rowSpacing: Tokens.spacing.extraLarge

            ShellMap {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                screen: root.screen
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: !root.wide
                Layout.preferredWidth: 440
                spacing: Tokens.spacing.large

                StyledText {
                    visible: Presets.visibleList.length > 0
                    text: Tr.tr("Presets")
                    font: Tokens.font.title.small
                }

                RowLayout {
                    visible: Presets.visibleList.length > 0
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    Repeater {
                        model: Presets.visibleList.filter(p => p.id === Presets.atual).concat(Presets.visibleList.filter(p => p.id !== Presets.atual)).slice(0, 3)

                        StyledClippingRect {
                            id: preset

                            required property var modelData

                            readonly property bool current: Presets.atual === modelData.id

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: 100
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
                                implicitWidth: presetName.implicitWidth + Tokens.padding.medium * 2
                                implicitHeight: presetName.implicitHeight + Tokens.padding.small
                                radius: Tokens.rounding.full
                                color: Qt.alpha(Colours.palette.m3surface, 0.8)

                                StyledText {
                                    id: presetName

                                    anchors.centerIn: parent
                                    text: preset.modelData.nome ?? preset.modelData.id
                                    font: Tokens.font.label.medium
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

                StyledText {
                    Layout.topMargin: Tokens.spacing.small
                    text: Tr.tr("Recent changes")
                    font: Tokens.font.title.small
                }

                StyledRect {
                    Layout.fillWidth: true
                    implicitHeight: recentColumn.implicitHeight
                    radius: Tokens.rounding.extraLarge
                    color: Colours.tPalette.m3surfaceContainer
                    border.width: 1
                    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)

                    ColumnLayout {
                        id: recentColumn

                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: 0

                        StyledText {
                            visible: SettingsUi.recent.length === 0
                            Layout.fillWidth: true
                            Layout.margins: Tokens.padding.largeIncreased
                            text: Tr.tr("What you change here shows up in this list, and the last change can be undone.")
                            font: Tokens.font.body.small
                            color: Colours.palette.m3onSurfaceVariant
                            wrapMode: Text.WordWrap
                        }

                        Repeater {
                            model: SettingsUi.recent.slice(0, 4)

                            RowLayout {
                                id: change

                                required property var modelData
                                required property int index

                                Layout.fillWidth: true
                                Layout.margins: Tokens.padding.large
                                Layout.leftMargin: Tokens.padding.largeIncreased
                                Layout.rightMargin: Tokens.padding.largeIncreased
                                spacing: Tokens.spacing.large

                                MaterialIcon {
                                    text: change.modelData.icon
                                    color: Colours.palette.m3onSurfaceVariant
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

                        RowLayout {
                            visible: SettingsUi.recent.length > 0
                            Layout.fillWidth: true
                            Layout.margins: Tokens.padding.medium
                            Layout.topMargin: 0

                            Item {
                                Layout.fillWidth: true
                            }

                            TextButton {
                                text: Tr.tr("Undo")
                                type: TextButton.Tonal
                                onClicked: SettingsUi.undo()
                            }
                        }
                    }
                }

                StyledRect {
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.small
                    implicitHeight: stats.implicitHeight + Tokens.padding.largeIncreased * 2
                    radius: Tokens.rounding.extraLarge
                    color: Colours.tPalette.m3surfaceContainer
                    border.width: 1
                    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)

                    RowLayout {
                        id: stats

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: Tokens.padding.largeIncreased
                        spacing: Tokens.spacing.large

                        ColumnLayout {
                            spacing: 0

                            StyledText {
                                text: root.onCount
                                font.family: Tokens.font.headline.medium.family
                                font.pointSize: Tokens.font.headline.medium.pointSize * 1.2
                            }

                            StyledText {
                                text: Tr.tr("of %1 modules on").arg(root.optional.length)
                                font: Tokens.font.body.small
                                color: Colours.palette.m3onSurfaceVariant
                            }
                        }

                        StyledRect {
                            Layout.fillWidth: true
                            implicitHeight: 6
                            radius: 3
                            color: Colours.tPalette.m3surfaceContainerHighest

                            StyledRect {
                                implicitWidth: parent.width * root.onCount / Math.max(1, root.optional.length)
                                implicitHeight: parent.height
                                radius: 3
                                color: Colours.palette.m3primary

                                Behavior on implicitWidth {
                                    Anim {
                                        type: Anim.DefaultSpatial
                                    }
                                }
                            }
                        }

                        TextButton {
                            text: Tr.tr("Modules")
                            type: TextButton.Tonal
                            onClicked: SettingsUi.go("modules")
                        }
                    }
                }
            }
        }
    }
}
