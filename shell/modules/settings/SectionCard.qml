pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property var section
    property Item viewport
    property bool bare
    readonly property string key: `${section.category}/${section.id}`
    readonly property bool lit: SettingsUi.highlight === `section:${key}`
    // Sections that change something on the desktop get a live picture of it.
    readonly property string preview: !bare && width > 760 && ["deskclock", "visualiser"].includes(section.id) ? section.id : ""
    readonly property bool previewOn: section.id === "deskclock" ? !!Settings.get("wallpaper.desktopClockEnabled") : section.id === "visualiser" ? !!Settings.get("wallpaper.visualiserEnabled") : true
    readonly property var groups: {
        const out = [];
        for (const e of Settings.schema.filter(x => x.section === section.id && x.category === section.category)) {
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

    signal focusMe(item: Item)

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    radius: Tokens.rounding.extraLarge
    color: bare ? "transparent" : SettingsUi.cardFill(false)
    border.width: bare ? 0 : lit ? 2 : 1
    border.color: SettingsUi.cardBorder(lit, false)
    clip: true

    onLitChanged: if (lit)
        focusMe(root)
    Component.onCompleted: if (lit)
        Qt.callLater(() => focusMe(root))

    HoverHandler {
        id: cardHover
    }

    CornerShape {
        visible: !root.bare
        key: root.key
        corner: "tr"
        radius: root.radius
        size: 300
        peek: 0.5
        hovered: cardHover.hovered
    }

    ColumnLayout {
        id: column

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        RowLayout {
            visible: !root.bare
            Layout.fillWidth: true
            Layout.margins: SettingsUi.d(Tokens.padding.largeIncreased)
            spacing: SettingsUi.d(Tokens.spacing.large)

            Loader {
                Layout.preferredWidth: Math.min(340, root.width * 0.34)
                active: root.preview !== ""
                visible: active

                sourceComponent: FeaturePreview {
                    viewport: root.viewport
                    feature: root.preview
                    active: root.previewOn
                    opacity: active ? 1 : 0.45

                    Behavior on opacity {
                        Anim {}
                    }
                }
            }

            StyledRect {
                Layout.alignment: root.preview !== "" ? Qt.AlignTop : Qt.AlignVCenter
                implicitWidth: 44
                implicitHeight: 44
                radius: Tokens.rounding.large
                color: SettingsUi.accentContainer

                MaterialIcon {
                    anchors.centerIn: parent
                    text: root.section.icon ?? "tune"
                    fill: 1
                    fontStyle: Tokens.font.icon.medium
                    color: SettingsUi.onAccentContainer
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: root.preview !== "" ? Qt.AlignTop : Qt.AlignVCenter
                spacing: 2

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr(root.section.title)
                    font: root.preview !== "" ? Tokens.font.title.large : Tokens.font.title.small
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.section.description ? Tr.tr(root.section.description) : ""
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                    wrapMode: Text.WordWrap
                }
            }

        }

        Repeater {
            model: root.groups

            ColumnLayout {
                id: group

                required property var modelData
                required property int index

                Layout.fillWidth: true
                Layout.leftMargin: SettingsUi.d(Tokens.padding.large)
                Layout.rightMargin: SettingsUi.d(Tokens.padding.large)
                Layout.topMargin: group.index === 0 ? 0 : SettingsUi.d(Tokens.padding.medium)
                spacing: Tokens.spacing.small

                GroupHeader {
                    visible: !!group.modelData.name && root.groups.length > 1
                    text: group.modelData.name ?? ""
                }

                SettingGrid {
                    entries: group.modelData.entries
                    onFocusMe: item => root.focusMe(item)
                }
            }
        }

        Item {
            visible: root.groups.length > 0
            implicitHeight: root.section.component ? SettingsUi.d(Tokens.padding.medium) : SettingsUi.d(Tokens.padding.largeIncreased)
        }

        Loader {
            Layout.fillWidth: true
            Layout.leftMargin: root.bare ? 0 : SettingsUi.d(Tokens.padding.largeIncreased)
            Layout.rightMargin: root.bare ? 0 : SettingsUi.d(Tokens.padding.largeIncreased)
            Layout.bottomMargin: root.bare ? 0 : SettingsUi.d(Tokens.padding.largeIncreased)
            active: !!root.section.component
            visible: active

            sourceComponent: SectionBody {
                entry: root.section
                legacy: root.section.legacy[0]
                viewport: root.viewport
            }
        }
    }
}
