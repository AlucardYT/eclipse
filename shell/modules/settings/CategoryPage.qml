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

    required property string category

    readonly property var features: Features.registry.filter(f => f.category === category).sort((a, b) => (b.core ? 1 : 0) - (a.core ? 1 : 0) || weight(b) - weight(a))
    readonly property var split: {
        const cols = Array.from({
            length: columns
        }, () => ({
                    height: 0,
                    items: []
                }));
        for (const f of features) {
            const target = cols.reduce((a, b) => b.height < a.height ? b : a);
            target.items.push(f);
            target.height += weight(f);
        }
        return cols.map(c => c.items);
    }
    readonly property bool wide: width > 1300
    readonly property int columns: wide && features.length > 1 ? 2 : 1
    readonly property int onCount: features.filter(f => !f.core && Features.on(f.id)).length
    readonly property int optional: features.filter(f => !f.core).length

    function weight(f: var): int {
        return 2 + (Features.on(f.id) ? Settings.schema.filter(s => s.feature === f.id).length : 0);
    }

    function scrollTo(item: Item): void {
        const y = item.mapToItem(content, 0, 0).y - Tokens.padding.extraLarge * 3;
        scrollAnim.to = Math.max(0, Math.min(y, contentHeight - height));
        scrollAnim.restart();
    }

    readonly property string eyebrow: optional > 0 ? Tr.tr("%1 of %2 optional modules on").arg(onCount).arg(optional) : SettingsUi.category(category).description ?? ""
    readonly property string title: SettingsUi.category(category).label

    contentHeight: content.implicitHeight + Tokens.padding.extraLarge * 2
    flickableDirection: Flickable.VerticalFlick

    Anim {
        id: scrollAnim

        target: root
        property: "contentY"
        type: Anim.DefaultSpatial
    }

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.extraLarge
        anchors.topMargin: Tokens.padding.small
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        spacing: Tokens.spacing.large

        Loader {
            Layout.fillWidth: true
            active: root.category === "appearance"
            visible: active
            sourceComponent: AppearanceHero {}
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.large

            Repeater {
                model: root.columns

                ColumnLayout {
                    id: col

                    required property int index

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.alignment: Qt.AlignTop
                    spacing: Tokens.spacing.large

                    Repeater {
                        model: root.split[col.index]

                        FeatureCard {
                            required property var modelData

                            feature: modelData
                            groupColumns: root.columns === 1 && root.wide ? 2 : 1
                            onFocusMe: item => root.scrollTo(item)
                        }
                    }
                }
            }
        }

        StyledRect {
            visible: SettingsUi.nexusPages[root.category] !== undefined
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            implicitHeight: legacy.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.extraLarge
            color: "transparent"
            border.width: 1
            border.color: Colours.palette.m3outlineVariant

            RowLayout {
                id: legacy

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Tokens.padding.largeIncreased
                spacing: Tokens.spacing.large

                MaterialIcon {
                    text: "move_up"
                    color: Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("The other options of this area are still in Nexus while they move here.")
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                    wrapMode: Text.WordWrap
                }

                TextButton {
                    text: Tr.tr("Open in Nexus")
                    type: TextButton.Text
                    onClicked: SettingsUi.openNexus(root.category)
                }
            }
        }
    }
}
