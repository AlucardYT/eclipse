pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

// A category: a coloured banner, then every card in one column. The index on the
// right (or the chips, when narrow) follows the scroll and jumps on click, and a
// slim bar stays at the top once the banner has scrolled away.
Item {
    id: root

    required property string category

    readonly property var features: Features.shown.filter(f => f.category === category && !(f.core && f.id !== "dashboard" && !Settings.schema.some(e => e.feature === f.id && !e.section) && !Settings.sections.some(s => s.feature === f.id))).sort((a, b) => (b.core ? 1 : 0) - (a.core ? 1 : 0) || weight(b) - weight(a))
    readonly property var sections: Settings.sections.filter(s => s.category === category && !(s.feature && Features.byId[s.feature]?.category === category) && Settings.sectionVisible(s)).sort((a, b) => a.order - b.order)
    readonly property var items: features.map(f => ({
                kind: "feature",
                data: f,
                label: Tr.tr(f.name),
                icon: f.icon ?? "extension",
                off: !f.core && !Features.on(f.id)
            })).concat(sections.map(s => ({
                kind: "section",
                data: s,
                label: Tr.tr(s.title),
                icon: s.icon ?? "tune",
                off: false
            })))
    readonly property int onCount: features.filter(f => !f.core && Features.on(f.id)).length
    readonly property int optional: features.filter(f => !f.core).length
    readonly property int options: Settings.schema.filter(e => e.category === category).length
    readonly property bool outlined: SettingsUi.outline && width > 1180 && items.length > 1
    readonly property bool stuck: flick.contentY > hero.height - Tokens.padding.large
    readonly property real stickyHeight: 60
    property int current: 0

    // Read by the panel: this page draws its own header.
    readonly property bool ownHeader: true
    readonly property string eyebrow: SettingsUi.category(category).description ?? ""
    readonly property string title: SettingsUi.category(category).label

    // The same page object is reused from one category to the next.
    onCategoryChanged: {
        scrollAnim.stop();
        flick.contentY = 0;
        current = 0;
    }

    function weight(f: var): int {
        const extra = Settings.sections.filter(s => s.feature === f.id && s.category === f.category).reduce((n, s) => n + (s.weight ?? 6), 0);
        return 2 + (Features.on(f.id) ? Settings.schema.filter(s => s.feature === f.id).length + extra : 0);
    }

    function scrollTo(item: Item): void {
        if (!item)
            return;
        const y = item.mapToItem(content, 0, 0).y + content.y - stickyHeight - Tokens.padding.extraLarge * 2;
        scrollAnim.to = Math.max(0, Math.min(y, flick.contentHeight - flick.height));
        scrollAnim.restart();
    }

    function jump(index: int): void {
        scrollTo(cells.itemAt(index));
    }

    // Alt+Up / Alt+Down from the panel.
    function hop(d: int): void {
        if (d < 0 && (current === 0 || flick.contentY <= 0)) {
            scrollAnim.to = 0;
            scrollAnim.restart();
            current = 0;
            return;
        }
        const next = Math.max(0, Math.min(cells.count - 1, current + d));
        current = next;
        jump(next);
    }

    function spy(): void {
        const atEnd = flick.contentY >= flick.contentHeight - flick.height - 4;
        if (atEnd && flick.contentY > 0) {
            current = items.length - 1;
            return;
        }
        const line = flick.contentY + stickyHeight + Tokens.padding.extraLarge * 3;
        let found = 0;
        for (let i = 0; i < cells.count; i++) {
            const c = cells.itemAt(i);
            if (c && c.mapToItem(content, 0, 0).y + content.y <= line)
                found = i;
        }
        current = found;
    }

    StyledFlickable {
        id: flick

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: root.outlined ? outline.left : parent.right
        anchors.rightMargin: root.outlined ? Tokens.padding.large : 0
        contentHeight: content.implicitHeight + Tokens.padding.extraLarge * 2
        flickableDirection: Flickable.VerticalFlick
        clip: true

        onContentYChanged: root.spy()
        onContentHeightChanged: Qt.callLater(root.spy)

        Anim {
            id: scrollAnim

            target: flick
            property: "contentY"
            type: Anim.DefaultSpatial
        }

        ColumnLayout {
            id: content

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.padding.extraLarge
            anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
            anchors.rightMargin: root.outlined ? 0 : Tokens.padding.extraLarge
            spacing: SettingsUi.dense ? Tokens.spacing.medium : Tokens.spacing.large

            CategoryHero {
                id: hero

                category: root.category
                parts: root.items
                current: root.current
                chips: !root.outlined
                stats: {
                    const out = [];
                    if (root.optional > 0)
                        out.push({
                            icon: "extension",
                            text: Tr.tr("%1 of %2 optional modules on").arg(root.onCount).arg(root.optional)
                        });
                    if (root.options > 0)
                        out.push({
                            icon: "tune",
                            text: root.options === 1 ? Tr.tr("1 option") : Tr.tr("%1 options").arg(root.options)
                        });
                    if (root.items.length > 1)
                        out.push({
                            icon: "view_agenda",
                            text: Tr.tr("%1 sections").arg(root.items.length)
                        });
                    return out;
                }
                onJump: index => root.jump(index)
            }

            Loader {
                Layout.fillWidth: true
                active: root.category === "appearance"
                visible: active
                sourceComponent: AppearanceHero {}
            }

            Repeater {
                id: cells

                model: root.items

                Loader {
                    id: cell

                    required property var modelData

                    Layout.fillWidth: true
                    sourceComponent: modelData.kind === "feature" ? featureCard : sectionCard

                    Component {
                        id: featureCard

                        FeatureCard {
                            feature: cell.modelData.data
                            viewport: flick
                            onFocusMe: item => root.scrollTo(item)
                        }
                    }

                    Component {
                        id: sectionCard

                        SectionCard {
                            section: cell.modelData.data
                            bare: root.items.length === 1
                            viewport: flick
                            onFocusMe: item => root.scrollTo(item)
                        }
                    }
                }
            }
        }
    }

    // Slim header that stays once the banner is gone.
    StyledRect {
        id: sticky

        anchors.top: flick.top
        anchors.left: flick.left
        anchors.right: flick.right
        anchors.topMargin: Tokens.padding.small
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        // Without the index the bar reaches the window corner: leave the palette and close buttons free.
        anchors.rightMargin: root.outlined ? 0 : 84
        implicitHeight: root.stickyHeight
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surfaceContainerHigh, 0.94)
        border.width: 1
        border.color: Qt.alpha(SettingsUi.accent, 0.3)
        opacity: root.stuck ? 1 : 0
        visible: opacity > 0
        scale: root.stuck ? 1 : 0.96

        Behavior on opacity {
            Anim {
                type: Anim.FastEffects
            }
        }

        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }

        MouseArea {
            anchors.fill: parent
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.small + 2
            anchors.rightMargin: Tokens.padding.small
            spacing: Tokens.spacing.medium

            ShapeIcon {
                size: 44
                icon: SettingsUi.category(root.category).icon ?? "settings"
                on: true
                accent: SettingsUi.accent
                ink: SettingsUi.onAccent
            }

            StyledText {
                text: root.title
                font: Tokens.font.title.medium
                color: Colours.palette.m3onSurface
            }

            MaterialIcon {
                visible: root.outlined
                text: "chevron_right"
                color: Colours.palette.m3outline
            }

            StyledText {
                Layout.fillWidth: true
                visible: root.outlined
                text: root.items[root.current]?.label ?? ""
                font: Tokens.font.title.small
                color: SettingsUi.accent
                elide: Text.ElideRight
            }

            ListView {
                id: chipList

                Layout.fillWidth: true
                Layout.preferredHeight: 34
                visible: !root.outlined
                orientation: ListView.Horizontal
                spacing: Tokens.spacing.small
                clip: true
                model: root.outlined ? [] : root.items
                boundsBehavior: Flickable.StopAtBounds
                currentIndex: root.current
                highlightFollowsCurrentItem: false
                onCurrentIndexChanged: if (count > 0)
                    positionViewAtIndex(currentIndex, ListView.Contain)

                delegate: JumpChip {
                    required property var modelData
                    required property int index

                    icon: modelData.icon
                    text: modelData.label
                    active: index === root.current
                    onClicked: root.jump(index)
                }
            }

            IconButton {
                icon: "vertical_align_top"
                type: IconButton.Text
                onClicked: {
                    scrollAnim.to = 0;
                    scrollAnim.restart();
                }
            }
        }
    }

    PageOutline {
        id: outline

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.extraLarge * 2 + Tokens.padding.large
        anchors.rightMargin: Tokens.padding.large
        width: 250
        visible: root.outlined
        parts: root.items
        current: root.current
        progress: flick.contentHeight > flick.height ? flick.contentY / (flick.contentHeight - flick.height) : 0
        onJump: index => root.jump(index)
        onToTop: {
            scrollAnim.to = 0;
            scrollAnim.restart();
        }
    }
}
