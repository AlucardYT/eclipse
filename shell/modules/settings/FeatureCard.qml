pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property var feature
    property bool showSettings: true
    property bool compact
    property Item viewport
    readonly property var sections: Settings.sections.filter(s => s.feature === feature.id && s.category === feature.category).sort((a, b) => a.order - b.order)

    readonly property bool on: Features.on(feature.id)
    readonly property bool wanted: Features.wanted(feature.id)
    readonly property bool blocked: wanted && !on
    readonly property var entries: Settings.schema.filter(s => s.feature === feature.id && !s.section)
    readonly property bool empty: !!feature.core && entries.length === 0 && sections.length === 0 && feature.id !== "dashboard"
    readonly property var groups: {
        const out = [];
        for (const e of entries) {
            let g = out.find(x => x.name === e.group);
            if (!g) {
                g = {
                    name: e.group,
                    entries: []
                };
                out.push(g);
            }
            g.entries.push(e);
        }
        return out;
    }
    readonly property bool hasPreview: ["bar", "dock", "dashboard", "lyrics", "parallax", "wallbeat"].includes(feature.id)
    // The bar preview is a long strip: it goes under the header, across the card.
    readonly property bool sidePreview: hasPreview && width > 760 && feature.id !== "bar"
    readonly property bool confirming: SettingsUi.confirmFeature === feature.id
    readonly property var dependents: Features.dependents(feature.id).filter(d => Features.on(d))
    readonly property bool lit: SettingsUi.highlight === `feature:${feature.id}` || sections.some(s => SettingsUi.highlight === `section:${s.category}/${s.id}`)
    readonly property var tags: {
        const out = [];
        for (const r of feature.requires ?? [])
            if (!Features.byId[r]?.core)
                out.push({
                    icon: "link",
                    text: Tr.tr("needs %1").arg(Tr.tr(Features.byId[r]?.name ?? r))
                });
        if (feature.keybinds?.length)
            out.push({
                icon: "keyboard",
                text: feature.keybinds.length > 1 ? Tr.tr("%1 shortcuts").arg(feature.keybinds.length) : feature.keybinds[0].startsWith("var:") ? Tr.tr("1 shortcut") : feature.keybinds[0].replace(/ \+ /g, "+")
            });
        if (feature.units?.length)
            out.push({
                icon: "bolt",
                text: feature.units[0].replace(/\.service$/, "")
            });
        if (feature.obsolete)
            out.push({
                icon: "schedule",
                text: Tr.tr("leaving soon")
            });
        if (root.blocked)
            out.push({
                icon: "error",
                text: Tr.tr("waiting for a requirement")
            });
        return out;
    }

    signal focusMe(item: Item)

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    radius: Tokens.rounding.extraLarge
    color: SettingsUi.cardFill(!(on || feature.core))
    border.width: lit ? 2 : 1
    border.color: SettingsUi.cardBorder(lit, !(on || feature.core))
    clip: true

    onLitChanged: if (lit)
        focusMe(root)
    Component.onCompleted: if (lit)
        Qt.callLater(() => focusMe(root))

    Behavior on implicitHeight {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on color {
        CAnim {}
    }

    HoverHandler {
        id: cardHover
    }

    CornerShape {
        key: root.feature.id
        corner: "tr"
        radius: root.radius
        size: 300
        peek: 0.5
        hovered: cardHover.hovered
        tint: root.on || root.feature.core ? Qt.alpha(SettingsUi.accent, 0.12) : Qt.alpha(Colours.palette.m3outline, 0.07)
    }

    ColumnLayout {
        id: column

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: SettingsUi.d(Tokens.padding.largeIncreased)
            spacing: SettingsUi.d(Tokens.spacing.large)

            Loader {
                Layout.preferredWidth: Math.min(340, root.width * 0.34)
                Layout.alignment: Qt.AlignTop
                active: root.sidePreview
                visible: active

                sourceComponent: preview
            }

            StyledRect {
                Layout.alignment: root.sidePreview ? Qt.AlignTop : Qt.AlignVCenter
                implicitWidth: 44
                implicitHeight: 44
                radius: Tokens.rounding.large
                color: root.on ? SettingsUi.accentContainer : Colours.tPalette.m3surfaceContainerHigh

                MaterialIcon {
                    anchors.centerIn: parent
                    text: root.feature.icon ?? "extension"
                    fill: root.on ? 1 : 0
                    fontStyle: Tokens.font.icon.medium
                    color: root.on ? SettingsUi.onAccentContainer : Colours.palette.m3outline
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: root.sidePreview ? Qt.AlignTop : Qt.AlignVCenter
                spacing: 2

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr(root.feature.name)
                    font: root.hasPreview && !root.compact ? Tokens.font.title.large : Tokens.font.title.small
                    color: root.on ? Colours.palette.m3onSurface : Colours.palette.m3outline
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr(root.feature.description)
                    font: Tokens.font.body.small
                    color: root.on ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3outline
                    wrapMode: Text.WordWrap
                    maximumLineCount: root.compact ? 2 : 3
                    elide: Text.ElideRight
                }

                Flow {
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.small
                    visible: root.tags.length > 0
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: root.tags

                        StyledRect {
                            id: tag

                            required property var modelData

                            implicitWidth: tagRow.implicitWidth + Tokens.padding.medium * 2
                            implicitHeight: 24
                            radius: Tokens.rounding.small
                            color: Colours.tPalette.m3surfaceContainerHigh

                            Row {
                                id: tagRow

                                anchors.centerIn: parent
                                spacing: 4

                                MaterialIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tag.modelData.icon
                                    fontStyle: Tokens.font.icon.small
                                    color: tag.modelData.icon === "error" ? Colours.palette.m3error : Colours.palette.m3onSurfaceVariant
                                }

                                StyledText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tag.modelData.text
                                    font: Tokens.font.label.small
                                    color: Colours.palette.m3onSurfaceVariant
                                }
                            }
                        }
                    }
                }

                TextButton {
                    Layout.topMargin: Tokens.spacing.small
                    visible: !root.feature.core && !root.wanted && !root.compact && root.sidePreview
                    text: Tr.tr("Turn on")
                    onClicked: SettingsUi.toggleFeature(root.feature.id, true)
                }
            }

            StyledSwitch {
                Layout.alignment: Qt.AlignTop
                visible: !root.feature.core
                checked: root.wanted
                onToggled: {
                    SettingsUi.toggleFeature(root.feature.id, checked);
                    checked = Qt.binding(() => root.wanted);
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.large
            Layout.rightMargin: Tokens.padding.large
            Layout.bottomMargin: Tokens.padding.large
            active: root.hasPreview && !root.sidePreview
            visible: active

            sourceComponent: preview
        }

        Component {
            id: preview

            FeaturePreview {
                viewport: root.viewport
                feature: root.feature.id
                still: root.compact && !cardHover.hovered
                active: root.on || !!root.feature.core
                opacity: active ? 1 : 0.45

                Behavior on opacity {
                    Anim {}
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: SettingsUi.d(Tokens.padding.largeIncreased)
            Layout.rightMargin: SettingsUi.d(Tokens.padding.largeIncreased)
            Layout.bottomMargin: SettingsUi.d(Tokens.padding.largeIncreased)
            visible: root.confirming
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("These need it and will be turned off too. Their settings stay saved.")
                font: Tokens.font.body.small
                color: Colours.palette.m3onSurfaceVariant
                wrapMode: Text.WordWrap
            }

            Repeater {
                model: root.confirming ? root.dependents : []

                StyledRect {
                    id: dep

                    required property string modelData

                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: Tokens.rounding.medium
                    color: Colours.tPalette.m3surfaceContainerHigh

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: Tokens.padding.medium
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Features.byId[dep.modelData]?.icon ?? "extension"
                            color: Colours.palette.m3primary
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Tr.tr(Features.byId[dep.modelData]?.name ?? dep.modelData)
                            font: Tokens.font.body.medium
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                spacing: Tokens.spacing.small

                Item {
                    Layout.fillWidth: true
                }

                TextButton {
                    text: Tr.tr("Cancel")
                    type: TextButton.Text
                    onClicked: SettingsUi.confirmFeature = ""
                }

                TextButton {
                    text: Tr.tr("Turn off %1").arg(root.dependents.length + 1)
                    onClicked: {
                        SettingsUi.confirmFeature = "";
                        Features.set(root.feature.id, false);
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.large
            Layout.rightMargin: Tokens.padding.large
            spacing: Tokens.spacing.extraLarge

            Repeater {
                model: root.showSettings && root.on && !root.confirming ? root.groups : []

                ColumnLayout {
                    id: group

                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    GroupHeader {
                        visible: !!group.modelData.name
                        text: group.modelData.name ?? ""
                    }

                    Loader {
                        Layout.fillWidth: true
                        Layout.bottomMargin: Tokens.spacing.small
                        active: root.feature.id === "dock" && group.modelData.name === "Icons"
                        visible: active

                        sourceComponent: IconPreview {}
                    }

                    SettingGrid {
                        entries: group.modelData.entries
                        onFocusMe: item => root.focusMe(item)
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: SettingsUi.d(Tokens.padding.largeIncreased)
            Layout.rightMargin: SettingsUi.d(Tokens.padding.largeIncreased)
            Layout.topMargin: SettingsUi.d(Tokens.padding.medium)
            visible: root.feature.id === "dashboard" && root.showSettings && root.on && !root.confirming
            spacing: Tokens.spacing.small

            StyledText {
                text: Tr.tr("Pages")
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }

            Loader {
                Layout.fillWidth: true
                active: parent.visible

                sourceComponent: DashPagesEditor {}
            }
        }

        Repeater {
            model: root.showSettings && root.on && !root.confirming ? root.sections : []

            ColumnLayout {
                id: extra

                required property var modelData
                required property int index

                Layout.fillWidth: true
                Layout.leftMargin: SettingsUi.d(Tokens.padding.large)
                Layout.rightMargin: SettingsUi.d(Tokens.padding.large)
                Layout.topMargin: root.entries.length > 0 || index > 0 ? SettingsUi.d(Tokens.padding.medium) : 0
                Layout.bottomMargin: SettingsUi.d(Tokens.padding.largeIncreased)
                spacing: Tokens.spacing.small

                GroupHeader {
                    visible: root.sections.length > 1 || root.entries.length > 0
                    text: extra.modelData.title
                    icon: extra.modelData.icon ?? ""
                }

                SettingGrid {
                    entries: Settings.schema.filter(e => e.section === extra.modelData.id && e.category === extra.modelData.category)
                    visible: entries.length > 0
                    onFocusMe: item => root.focusMe(item)
                }

                Loader {
                    Layout.fillWidth: true
                    active: !!extra.modelData.component
                    visible: active

                    sourceComponent: SectionBody {
                        entry: extra.modelData
                        legacy: extra.modelData.legacy[0]
                        viewport: root.viewport
                    }
                }
            }
        }

        Item {
            visible: root.showSettings && root.on && root.entries.length > 0 && !root.confirming && root.sections.length === 0
            implicitHeight: Tokens.padding.large
        }
    }
}
