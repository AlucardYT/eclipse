pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property ShellScreen screen

    readonly property real ratio: screen.height > 0 ? screen.width / screen.height : 16 / 9
    readonly property string barSide: Config.bar.position
    readonly property bool barVertical: barSide === "left" || barSide === "right"
    readonly property var widgetBoxes: Features.on("widgets") ? Widgets.doMonitor(screen.name).map(i => {
            const b = Widgets._box(i);
            return {
                x: b.x,
                y: b.y,
                w: b.w > 0 ? b.w : 0.12,
                h: b.h > 0 ? b.h : 0.18
            };
        }) : []

    function count(category: string): int {
        return Settings.schema.filter(s => s.category === category && Features.on(s.feature)).length;
    }

    implicitHeight: column.implicitHeight + Tokens.padding.largeIncreased * 2
    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surfaceContainer
    border.width: 1
    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)

    ColumnLayout {
        id: column

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.large

        RowLayout {
            spacing: Tokens.spacing.medium

            StyledText {
                text: Tr.tr("Shell map")
                font: Tokens.font.title.medium
            }

            StyledText {
                text: Tr.tr("click a part to set it up")
                font: Tokens.font.body.small
                color: Colours.palette.m3onSurfaceVariant
            }
        }

        StyledClippingRect {
            id: map

            Layout.fillWidth: true
            implicitHeight: width / root.ratio
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerHighest

            Image {
                anchors.fill: parent
                source: SettingsUi.mapStamp > 0 ? `file://${SettingsUi.mapPath}?${SettingsUi.mapStamp}` : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                smooth: true
                mipmap: true
            }

            MapZone {
                id: bar

                x: root.barSide === "right" ? map.width - width : 0
                y: root.barSide === "bottom" ? map.height - height : 0
                width: root.barVertical ? map.width * 0.035 : map.width
                height: root.barVertical ? map.height : map.height * 0.06
                label: Tr.tr("Bar · %1 options").arg(root.count("bar"))
                icon: "side_navigation"
                labelX: root.barSide === "right" ? -labelWidth - Tokens.padding.medium : root.barVertical ? width + Tokens.padding.medium : Tokens.padding.large
                labelY: root.barVertical ? Tokens.padding.large * 2 : root.barSide === "bottom" ? -labelHeight - Tokens.padding.medium : height + Tokens.padding.medium
                onPicked: SettingsUi.go("bar")
            }

            MapZone {
                x: map.width * 0.36
                y: 0
                width: map.width * 0.28
                height: map.height * 0.05
                label: Tr.tr("Panels")
                icon: "dashboard"
                labelX: (width - labelWidth) / 2
                labelY: height + Tokens.padding.medium
                onPicked: SettingsUi.go("panels")
            }

            MapZone {
                visible: Features.on("dock")
                x: map.width * 0.33
                y: map.height * 0.9
                width: map.width * 0.34
                height: map.height * 0.08
                label: Tr.tr("Dock")
                icon: "dock_to_bottom"
                labelX: (width - labelWidth) / 2
                labelY: -labelHeight - Tokens.padding.medium
                onPicked: SettingsUi.go("panels")
            }

            Repeater {
                model: root.widgetBoxes

                MapZone {
                    required property var modelData
                    required property int index

                    x: modelData.x * map.width
                    y: modelData.y * map.height
                    width: modelData.w * map.width
                    height: modelData.h * map.height
                    label: index === 0 ? Tr.tr("Widgets · %1").arg(root.widgetBoxes.length) : ""
                    icon: "widgets"
                    labelX: (width - labelWidth) / 2
                    labelY: (height - labelHeight) / 2
                    onPicked: SettingsUi.go("desktop")
                }
            }

            MapZone {
                x: map.width * 0.42
                y: map.height * 0.45
                width: map.width * 0.16
                height: map.height * 0.1
                dashed: false
                label: Tr.tr("Wallpaper and colors")
                icon: "wallpaper"
                labelX: (width - labelWidth) / 2
                labelY: (height - labelHeight) / 2
                onPicked: SettingsUi.go("desktop")
            }
        }

        RowLayout {
            spacing: Tokens.spacing.small

            ChoiceChip {
                text: `${root.screen.name} · ${root.screen.width}×${root.screen.height}`
                icon: "desktop_windows"
                selected: true
            }

            ChoiceChip {
                visible: Features.on("overview")
                text: Tr.tr("Overview")
                icon: "view_cozy"
                onClicked: {
                    SettingsUi.close();
                    Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "overview", "open"]);
                }
            }

            ChoiceChip {
                text: Tr.tr("Edit on the desktop")
                icon: "edit"
                onClicked: {
                    SettingsUi.close();
                    Widgets.editar(root.screen.name);
                }
            }
        }
    }
}
