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

    readonly property var features: Features.registry.filter(f => f.category === category && !(f.core && f.id !== "dashboard" && !Settings.schema.some(e => e.feature === f.id && !e.section) && !Settings.sections.some(s => s.feature === f.id))).sort((a, b) => (b.core ? 1 : 0) - (a.core ? 1 : 0) || weight(b) - weight(a))
    readonly property var sections: Settings.sections.filter(s => s.category === category && !(s.feature && Features.byId[s.feature]?.category === category) && Settings.sectionVisible(s)).sort((a, b) => a.order - b.order)
    readonly property var items: features.map(f => ({
                kind: "feature",
                data: f,
                weight: weight(f)
            })).concat(sections.map(s => ({
                kind: "section",
                data: s,
                weight: s.weight ?? 6
            })))
    readonly property var split: {
        const cols = Array.from({
            length: columns
        }, () => ({
                    height: 0,
                    items: []
                }));
        for (const it of items) {
            const target = cols.reduce((a, b) => b.height < a.height ? b : a);
            target.items.push(it);
            target.height += it.weight;
        }
        return cols.map(c => c.items);
    }
    readonly property bool wide: width > 1300
    readonly property int columns: wide && items.length > 1 ? 2 : 1
    readonly property int onCount: features.filter(f => !f.core && Features.on(f.id)).length
    readonly property int optional: features.filter(f => !f.core).length

    function weight(f: var): int {
        const extra = Settings.sections.filter(s => s.feature === f.id && s.category === f.category).reduce((n, s) => n + (s.weight ?? 6), 0);
        return 2 + (Features.on(f.id) ? Settings.schema.filter(s => s.feature === f.id).length + extra : 0);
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

                        Loader {
                            id: cell

                            required property var modelData

                            Layout.fillWidth: true
                            sourceComponent: modelData.kind === "feature" ? featureCard : sectionCard

                            Component {
                                id: featureCard

                                FeatureCard {
                                    feature: cell.modelData.data
                                    viewport: root
                                    groupColumns: root.columns === 1 && root.wide ? 2 : 1
                                    onFocusMe: item => root.scrollTo(item)
                                }
                            }

                            Component {
                                id: sectionCard

                                SectionCard {
                                    section: cell.modelData.data
                                    bare: root.items.length === 1
                                    viewport: root
                                    onFocusMe: item => root.scrollTo(item)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
