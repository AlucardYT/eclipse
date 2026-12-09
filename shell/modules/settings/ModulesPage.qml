pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

// Every optional module on one page: a banner with the numbers, filters by state,
// by area and by name, and the cards packed into columns so nothing leaves holes.
StyledFlickable {
    id: root

    property string filter: "all"
    property string area: ""
    property string words: ""

    readonly property var optional: Features.shown.filter(f => !f.core)
    readonly property int onCount: optional.filter(f => Features.on(f.id)).length
    readonly property int problems: optional.filter(f => Features.wanted(f.id) && !Features.on(f.id)).length
    readonly property int leaving: optional.filter(f => f.obsolete).length
    readonly property int columns: Math.max(1, Math.floor((width - Tokens.padding.extraLarge * 2) / 380))
    readonly property var areas: SettingsUi.categories.filter(c => optional.some(f => f.category === c.id))
    readonly property var visibleFeatures: optional.filter(f => {
        if (filter === "on" && !Features.on(f.id))
            return false;
        if (filter === "off" && Features.wanted(f.id))
            return false;
        if (filter === "problem" && !(Features.wanted(f.id) && !Features.on(f.id)))
            return false;
        if (filter === "obsolete" && !f.obsolete)
            return false;
        if (area !== "" && f.category !== area)
            return false;
        const w = words.trim().toLowerCase();
        if (w !== "") {
            const hay = [f.id, f.name, Tr.tr(f.name ?? ""), f.description, Tr.tr(f.description ?? "")].join(" ").toLowerCase();
            if (!hay.includes(w))
                return false;
        }
        return true;
    })
    readonly property var groups: SettingsUi.categories.map(c => ({
                id: c.id,
                label: c.label,
                icon: c.icon,
                items: visibleFeatures.filter(f => f.category === c.id)
            })).filter(g => g.items.length > 0)

    // Read by the panel: this page draws its own header.
    readonly property bool ownHeader: true
    readonly property string eyebrow: Tr.tr("Choose what exists in your shell")
    readonly property string title: Tr.tr("Modules")

    // Cards with a preview are about three times as tall as the others.
    function weight(f: var): int {
        return ["bar", "dock", "dashboard", "lyrics", "parallax", "wallbeat"].includes(f.id) ? 3 : 1;
    }

    // Greedy packing: each card goes to the shortest column, keeping the order readable.
    function pack(items: var): var {
        const cols = [];
        const h = [];
        for (let i = 0; i < columns; i++) {
            cols.push([]);
            h.push(0);
        }
        for (const f of items) {
            let best = 0;
            for (let i = 1; i < columns; i++)
                if (h[i] < h[best])
                    best = i;
            cols[best].push(f);
            h[best] += weight(f);
        }
        return cols;
    }

    function clear(): void {
        filter = "all";
        area = "";
        words = "";
    }

    contentHeight: content.implicitHeight + Tokens.padding.extraLarge * 2
    flickableDirection: Flickable.VerticalFlick

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.extraLarge
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        spacing: Tokens.spacing.large

        CategoryHero {
            category: "modules"
            eyebrow: Tr.tr("Choose what exists in your shell").toUpperCase()
            blurb: Tr.tr("Turn a module off and the shell stops loading it, shortcuts included.")
            parts: [
                {
                    id: "",
                    icon: "apps",
                    label: Tr.tr("All areas")
                }
            ].concat(root.areas.map(a => ({
                        id: a.id,
                        icon: a.icon,
                        label: a.label
                    })))
            current: Math.max(0, root.areas.findIndex(a => a.id === root.area) + 1)
            stats: {
                const out = [
                    {
                        icon: "toggle_on",
                        text: Tr.tr("%1 on").arg(root.onCount)
                    },
                    {
                        icon: "toggle_off",
                        text: Tr.tr("%1 off").arg(root.optional.length - root.onCount)
                    }
                ];
                if (root.problems > 0)
                    out.push({
                        icon: "error",
                        text: root.problems === 1 ? Tr.tr("1 with a problem") : Tr.tr("%1 with a problem").arg(root.problems)
                    });
                if (root.leaving > 0)
                    out.push({
                        icon: "schedule",
                        text: root.leaving === 1 ? Tr.tr("1 leaving soon") : Tr.tr("%1 leaving soon").arg(root.leaving)
                    });
                return out;
            }
            onJump: index => root.area = index === 0 ? "" : root.areas[index - 1].id
        }

        RowLayout {
            Layout.fillWidth: true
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

                    visible: (modelData.id !== "problem" || root.problems > 0) && (modelData.id !== "obsolete" || root.leaving > 0)
                    text: modelData.label
                    icon: modelData.icon ?? ""
                    selected: root.filter === modelData.id
                    onClicked: root.filter = modelData.id
                }
            }

            Item {
                Layout.fillWidth: true
            }

            SearchBar {
                id: nameFilter

                Layout.preferredWidth: 260
                Layout.preferredHeight: 40
                placeholderText: Tr.tr("Filter by name")
                font: Tokens.font.body.medium
                topPadding: 0
                bottomPadding: 0
                text: root.words
                bg.color: Colours.tPalette.m3surfaceContainerHigh
                onTextChanged: root.words = text
                Keys.onEscapePressed: event => {
                    if (text === "") {
                        event.accepted = false;
                        return;
                    }
                    text = "";
                }
            }
        }

        // Nothing matched: say so and offer the way back.
        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.large
            visible: root.groups.length === 0
            spacing: Tokens.spacing.medium

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: "filter_alt_off"
                fontStyle: Tokens.font.icon.large
                color: Colours.palette.m3outline
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Tr.tr("No module matches these filters.")
                font: Tokens.font.body.large
                color: Colours.palette.m3onSurfaceVariant
            }

            TextButton {
                Layout.alignment: Qt.AlignHCenter
                text: Tr.tr("Clear filters")
                onClicked: {
                    root.clear();
                    nameFilter.text = "";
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
                    spacing: Tokens.spacing.medium

                    ShapeIcon {
                        icon: group.modelData.icon
                        accent: SettingsUi.paint(group.modelData.id, "")
                        ink: SettingsUi.paint(group.modelData.id, "on")
                        on: true
                        size: 32
                    }

                    StyledText {
                        text: group.modelData.label
                        font: Tokens.font.title.small
                    }

                    StyledText {
                        text: `${group.modelData.items.filter(f => Features.on(f.id)).length} / ${group.modelData.items.length}`
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    IconButton {
                        visible: root.area === ""
                        icon: "arrow_forward"
                        type: IconButton.Text
                        onClicked: SettingsUi.go(group.modelData.id)
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.large

                    Repeater {
                        model: root.pack(group.modelData.items)

                        ColumnLayout {
                            id: column

                            required property var modelData

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.alignment: Qt.AlignTop
                            spacing: Tokens.spacing.large

                            Repeater {
                                model: column.modelData

                                FeatureCard {
                                    required property var modelData

                                    Layout.fillWidth: true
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
    }
}
