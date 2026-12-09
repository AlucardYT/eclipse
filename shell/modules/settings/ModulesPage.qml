pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

StyledFlickable {
    id: root

    property string filter: "all"

    readonly property var optional: Features.shown.filter(f => !f.core)
    readonly property int onCount: optional.filter(f => Features.on(f.id)).length
    readonly property int problems: optional.filter(f => Features.wanted(f.id) && !Features.on(f.id)).length
    readonly property int columns: Math.max(1, Math.floor((width - Tokens.padding.extraLarge * 2) / 380))
    readonly property var visibleFeatures: optional.filter(f => {
        if (filter === "on" && !Features.on(f.id))
            return false;
        if (filter === "off" && Features.wanted(f.id))
            return false;
        if (filter === "problem" && !(Features.wanted(f.id) && !Features.on(f.id)))
            return false;
        if (filter === "obsolete" && !f.obsolete)
            return false;
        return true;
    })
    readonly property var groups: SettingsUi.categories.map(c => ({
                id: c.id,
                label: c.label,
                items: visibleFeatures.filter(f => f.category === c.id)
            })).filter(g => g.items.length > 0)

    readonly property string eyebrow: Tr.tr("Choose what exists in your shell")
    readonly property string title: Tr.tr("Modules")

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
            Layout.bottomMargin: Tokens.spacing.small
            spacing: Tokens.spacing.small

            Repeater {
                model: [
                    {
                        id: "all",
                        label: Tr.tr("All")
                    },
                    {
                        id: "on",
                        label: Tr.tr("Turned on")
                    },
                    {
                        id: "off",
                        label: Tr.tr("Turned off")
                    },
                    {
                        id: "obsolete",
                        label: Tr.tr("Leaving soon")
                    },
                    {
                        id: "problem",
                        label: Tr.tr("With a problem"),
                        icon: "error"
                    }
                ]

                ChoiceChip {
                    required property var modelData

                    visible: modelData.id !== "problem" || root.problems > 0
                    text: modelData.label
                    icon: modelData.icon ?? ""
                    selected: root.filter === modelData.id
                    onClicked: root.filter = modelData.id
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Repeater {
                model: [
                    {
                        value: root.onCount,
                        label: Tr.tr("modules on")
                    },
                    {
                        value: root.optional.length - root.onCount,
                        label: Tr.tr("modules off")
                    }
                ]

                ColumnLayout {
                    required property var modelData

                    Layout.leftMargin: Tokens.padding.large
                    spacing: 0

                    StyledText {
                        Layout.alignment: Qt.AlignRight
                        text: parent.modelData.value
                        font.family: Tokens.font.headline.medium.family
                        font.pointSize: Tokens.font.headline.medium.pointSize
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignRight
                        text: parent.modelData.label
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }
            }
        }

        Repeater {
            model: root.groups

            ColumnLayout {
                id: group

                required property var modelData

                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                spacing: Tokens.spacing.medium

                RowLayout {
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: group.modelData.label
                        font: Tokens.font.title.small
                    }

                    StyledText {
                        text: `· ${group.modelData.items.filter(f => Features.on(f.id)).length} / ${group.modelData.items.length}`
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: root.columns
                    columnSpacing: Tokens.spacing.large
                    rowSpacing: Tokens.spacing.large

                    Repeater {
                        model: group.modelData.items

                        FeatureCard {
                            required property var modelData

                            Layout.preferredWidth: 1
                            Layout.alignment: Qt.AlignTop
                            feature: modelData
                            viewport: root
                            showSettings: false
                            compact: true
                        }
                    }
                }
            }
        }
    }
}
