pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services
import qs.modules.drawers

MouseArea {
    id: root

    property bool expanded: false
    property real menuX: 0
    property real menuY: 0
    property var menuItems: []
    property string edge: "bottom"
    property rect dock
    readonly property real menuHeight: menu.implicitHeight
    readonly property rect menuRect: Qt.rect(menu.x, menu.y, menu.width, menu.height)

    parent: {
        const win = QsWindow.window;
        const contentWin = win as ContentWindow;
        return contentWin ? contentWin.interactionWrapper : (win as QsWindow)?.contentItem ?? null;
    }
    anchors.fill: parent

    enabled: expanded
    hoverEnabled: expanded
    cursorShape: expanded ? Qt.ArrowCursor : undefined
    opacity: expanded ? 1 : 0
    layer.enabled: opacity < 1

    onClicked: expanded = false

    function open(x: real, y: real, items: var, dockEdge: string, dockRect: rect): void {
        edge = dockEdge;
        dock = dockRect;
        menuX = x;
        menuY = y;
        menuItems = items;
        expanded = true;
    }

    function close(): void {
        expanded = false;
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    Elevation {
        id: menu

        readonly property real maxX: (root.parent?.width ?? 0) - width - Tokens.padding.medium
        readonly property real maxY: (root.parent?.height ?? 0) - height - Tokens.padding.medium

        x: root.edge === "left" ? root.dock.x + root.dock.width + Tokens.padding.small : root.edge === "right" ? root.dock.x - width - Tokens.padding.small : Math.min(Math.max(0, root.menuX), maxX)
        y: root.edge === "top" ? Math.min(root.dock.y + root.dock.height + Tokens.padding.small, maxY) : root.edge === "bottom" ? Math.max(Tokens.padding.medium, root.menuY - height - Tokens.padding.small) : Math.max(Tokens.padding.medium, Math.min(root.menuY - height / 2, maxY))

        radius: Tokens.rounding.large
        level: 2

        implicitWidth: 260
        implicitHeight: column.implicitHeight + column.anchors.margins * 2

        transform: Scale {
            yScale: root.expanded ? 1 : 0.1
            origin.y: root.edge === "top" ? 0 : root.edge === "bottom" ? menu.height : menu.height / 2

            Behavior on yScale {
                Anim {}
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onWheel: e => e.accepted = true
        }

        StyledRect {
            anchors.fill: parent
            radius: parent.radius
            color: Colours.palette.m3surfaceContainerLow

            ColumnLayout {
                id: column

                anchors.fill: parent
                anchors.margins: Tokens.padding.extraSmall
                spacing: 0

                Repeater {
                    id: repeater

                    model: root.menuItems

                    StyledRect {
                        id: menuEntry

                        required property var modelData
                        required property int index

                        readonly property bool isSep: modelData.separator === true
                        readonly property bool hasClose: !isSep && modelData.closeAction !== undefined && modelData.closeAction !== null

                        Layout.fillWidth: true
                        implicitWidth: isSep ? 0 : optionRow.implicitWidth + Tokens.padding.medium * 2
                        implicitHeight: isSep
                            ? sepLine.height + Tokens.padding.extraSmall * 2
                            : optionRow.implicitHeight + Tokens.padding.medium * 2

                        color: "transparent"
                        radius: Tokens.rounding.extraSmall
                        topLeftRadius: index === 0 ? Tokens.rounding.medium : radius
                        topRightRadius: index === 0 ? Tokens.rounding.medium : radius
                        bottomLeftRadius: index === repeater.count - 1 ? Tokens.rounding.medium : radius
                        bottomRightRadius: index === repeater.count - 1 ? Tokens.rounding.medium : radius

                        Rectangle {
                            id: sepLine
                            visible: menuEntry.isSep
                            width: parent.width - Tokens.padding.medium * 2
                            height: 1
                            anchors.centerIn: parent
                            color: Colours.palette.m3outlineVariant
                            opacity: 0.5
                        }

                        StateLayer {
                            visible: !menuEntry.isSep
                            disabled: !root.expanded || menuEntry.isSep
                            anchors.rightMargin: menuEntry.hasClose ? closeBtn.width : 0
                            topLeftRadius: menuEntry.topLeftRadius
                            topRightRadius: menuEntry.hasClose ? Tokens.rounding.extraSmall : menuEntry.topRightRadius
                            bottomLeftRadius: menuEntry.bottomLeftRadius
                            bottomRightRadius: menuEntry.hasClose ? Tokens.rounding.extraSmall : menuEntry.bottomRightRadius
                            color: Colours.palette.m3onSurface
                            onClicked: {
                                if (menuEntry.modelData.action)
                                    menuEntry.modelData.action();
                                root.expanded = false;
                            }
                        }

                        RowLayout {
                            id: optionRow
                            visible: !menuEntry.isSep
                            anchors.fill: parent
                            anchors.margins: Tokens.padding.medium
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                Layout.alignment: Qt.AlignVCenter
                                text: menuEntry.modelData?.icon ?? ""
                                color: Colours.palette.m3onSurfaceVariant
                            }

                            StyledText {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.fillWidth: true
                                text: menuEntry.modelData?.text ?? ""
                                color: Colours.palette.m3onSurface
                                elide: Text.ElideRight
                            }

                            StyledRect {
                                id: closeBtn
                                visible: menuEntry.hasClose
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: visible ? closeIcon.implicitWidth + Tokens.padding.small * 2 : 0
                                Layout.preferredHeight: visible ? closeIcon.implicitHeight + Tokens.padding.small * 2 : 0
                                radius: Tokens.rounding.small
                                color: closeMa.containsMouse ? Qt.alpha(Colours.palette.m3error, 0.15) : "transparent"

                                MaterialIcon {
                                    id: closeIcon
                                    anchors.centerIn: parent
                                    text: "close"
                                    color: closeMa.containsMouse ? Colours.palette.m3error : Colours.palette.m3onSurfaceVariant
                                }

                                MouseArea {
                                    id: closeMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    z: 10
                                    onClicked: {
                                        if (menuEntry.modelData.closeAction)
                                            menuEntry.modelData.closeAction();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
