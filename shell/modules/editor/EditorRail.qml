pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services
import qs.i18n
import qs.modules.settings

// The menu of the editor, made like the one of Configurações: the pages in groups,
// the open one in a pill of its colour with its description, and the keys at the bottom.
StyledRect {
    id: root

    property bool compact

    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surface
    border.width: 1
    border.color: Colours.palette.m3outlineVariant
    clip: true

    ColumnLayout {
        id: head

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.large
        anchors.leftMargin: Tokens.padding.large
        anchors.rightMargin: Tokens.padding.large
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: root.compact ? 0 : Tokens.padding.small
            spacing: Tokens.spacing.medium

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: root.compact
                horizontalAlignment: Text.AlignHCenter
                text: "edit_square"
                fill: 1
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.medium
            }

            ColumnLayout {
                visible: !root.compact
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("Editor")
                    font: Tokens.font.title.medium
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("%1 widgets on this screen").arg(Widgets.doMonitor(Editor.monitor).length)
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                }
            }
        }
    }

    StyledFlickable {
        id: list

        anchors.top: head.bottom
        anchors.bottom: keys.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.spacing.small
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        contentHeight: items.implicitHeight
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        ColumnLayout {
            id: items

            width: list.width
            spacing: 2

            Repeater {
                model: Editor.menu.filter(p => p !== "dock" || Features.on("dock"))

                ColumnLayout {
                    id: item

                    required property string modelData
                    required property int index

                    readonly property var info: Editor.pageInfo[modelData] ?? {}
                    readonly property string group: info.group ?? ""
                    readonly property string previousGroup: index > 0 ? Editor.pageInfo[Editor.menu.filter(p => p !== "dock" || Features.on("dock"))[index - 1]]?.group ?? "" : ""
                    readonly property bool groupStart: group !== "" && group !== previousGroup
                    readonly property bool active: Editor.page === modelData || Editor.parents[Editor.page] === modelData || (Editor.page === "widget" && modelData === "add")
                    readonly property color hue: Editor.paint(modelData, "")

                    Layout.fillWidth: true
                    spacing: 0

                    Item {
                        visible: item.groupStart
                        Layout.fillWidth: true
                        implicitHeight: root.compact ? Tokens.spacing.medium : 34

                        StyledText {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: Tokens.padding.medium
                            anchors.bottomMargin: Tokens.spacing.small
                            visible: !root.compact
                            text: item.group.toUpperCase()
                            font: Tokens.font.label.small
                            color: Colours.palette.m3outline
                            elide: Text.ElideRight
                        }
                    }

                    StyledRect {
                        id: row

                        Layout.fillWidth: true
                        implicitHeight: item.active && !root.compact ? 60 : 46
                        radius: Tokens.rounding.full
                        color: item.active ? Qt.alpha(item.hue, 0.16) : "transparent"

                        Behavior on color {
                            CAnim {}
                        }

                        Behavior on implicitHeight {
                            Anim {
                                type: Anim.DefaultSpatial
                            }
                        }

                        HoverHandler {
                            id: rowHover
                        }

                        StateLayer {
                            radius: row.radius
                            color: item.active ? item.hue : Colours.palette.m3onSurface
                            onClicked: Editor.page === item.modelData && item.modelData !== "home" ? Editor.back() : Editor.show(item.modelData)
                        }

                        ShapeIcon {
                            id: bubble

                            anchors.verticalCenter: parent.verticalCenter
                            x: root.compact ? (row.width - width) / 2 : Tokens.padding.small
                            size: 38
                            bare: true
                            icon: item.info.icon ?? ""
                            on: item.active
                            hovered: rowHover.hovered && !item.active
                            accent: item.hue
                            ink: Editor.paint(item.modelData, "on")
                            restInk: Editor.tinted ? Qt.alpha(item.hue, 0.9) : Colours.palette.m3onSurfaceVariant
                        }

                        ColumnLayout {
                            visible: !root.compact
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: bubble.right
                            anchors.leftMargin: Tokens.spacing.medium
                            anchors.right: parent.right
                            anchors.rightMargin: Tokens.padding.large
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: item.info.label ?? ""
                                font: Tokens.font.body.large
                                color: item.active ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                visible: item.active
                                text: item.info.text ?? ""
                                font: Tokens.font.body.small
                                color: Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }

    // The keys, quiet at the bottom like the shortcuts of Configurações.
    GridLayout {
        id: keys

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        anchors.leftMargin: Tokens.padding.large + Tokens.padding.small
        visible: !root.compact
        columns: 2
        columnSpacing: Tokens.spacing.medium
        rowSpacing: 2

        Repeater {
            model: ["Esc", Editor.page === "home" ? Tr.tr("exit") : Tr.tr("back"), "Tab", Editor.panelOpen ? Tr.tr("hide panel") : Tr.tr("show panel"), "Ctrl+Z", Tr.tr("undo"), "G", Widgets.gridActive ? Tr.tr("grid off") : Tr.tr("grid")].concat(Widgets.selectedId ? ["Del", Tr.tr("remove widget"), "← ↑ → ↓", Tr.tr("nudge")] : [Tr.tr("drag"), Tr.tr("select many")])

            StyledText {
                required property string modelData
                required property int index

                Layout.fillWidth: index % 2 === 1
                text: modelData
                font: Tokens.font.label.medium
                color: index % 2 === 0 ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3outline
                elide: Text.ElideRight
            }
        }
    }
}
