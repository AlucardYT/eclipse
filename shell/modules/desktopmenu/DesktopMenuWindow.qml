pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services
import qs.modules.launcher.services
import qs.i18n

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property ShellScreen modelData
        readonly property bool own: MenuDesktop.monitor === modelData.name

        property string sub: ""
        property real subY: 0

        function doIt(act: var): void {
            MenuDesktop.fechar();
            act();
        }

        function editor(section: string): void {
            doIt(() => Editor.abrir(section, win.modelData.name));
        }

        function openSub(name: string, row: Item): void {
            sub = name;
            subY = row.mapToItem(menu, 0, 0).y;
        }

        screen: modelData
        visible: own && MenuDesktop.aberto
        color: "transparent"
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "eclipse-menu-desktop"
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: sub = ""

        Item {
            id: rootDir

            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: {
                if (win.sub)
                    win.sub = "";
                else
                    MenuDesktop.fechar();
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: MenuDesktop.fechar()
            }

            Elevation {
                anchors.fill: menu
                radius: menu.radius
                level: 3
            }

            StyledRect {
                id: menu

                x: Math.max(12, Math.min(MenuDesktop.x, win.width - width - 12))
                y: Math.max(12, Math.min(MenuDesktop.y, win.height - height - 12))
                implicitWidth: 300
                implicitHeight: column.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.extraLarge
                color: Colours.palette.m3surfaceContainer
                scale: win.visible ? 1 : 0.92
                opacity: win.visible ? 1 : 0
                transformOrigin: Item.TopLeft

                Behavior on scale {
                    Anim {
                        type: Anim.FastSpatial
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    hoverEnabled: true
                }

                ColumnLayout {
                    id: column

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.small
                    spacing: 2

                    ListView {
                        id: strip

                        Layout.fillWidth: true
                        Layout.bottomMargin: Tokens.spacing.small
                        implicitHeight: 112
                        orientation: ListView.Horizontal
                        spacing: Tokens.spacing.small
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: {
                            const wallpapers = (Wallpapers.list ?? []).filter(w => !Wallpapers.isVideo(w.path) && !w.path.endsWith("project.json"));
                            const current = wallpapers.find(w => w.path === Wallpapers.actualCurrent);
                            const folder = current ? Wallpapers.colorFolderFor(current) : "";
                            const others = wallpapers.filter(w => w !== current);
                            others.sort((a, b) => (Wallpapers.colorFolderFor(b) === folder) - (Wallpapers.colorFolderFor(a) === folder));
                            return [...(current ? [current] : []), ...others].slice(0, 24);
                        }

                        WheelHandler {
                            acceptedDevices: PointerDevice.Mouse
                            onWheel: e => strip.contentX = Math.max(0, Math.min(strip.contentWidth - strip.width, strip.contentX - e.angleDelta.y))
                        }

                        delegate: StyledClippingRect {
                            id: mini

                            required property var modelData
                            readonly property bool current: modelData.path === Wallpapers.actualCurrent

                            width: 160
                            height: 112
                            radius: Tokens.rounding.large
                            color: Colours.palette.m3surfaceContainerHigh

                            Image {
                                anchors.fill: parent
                                source: `file://${mini.modelData.path}`
                                fillMode: Image.PreserveAspectCrop
                                sourceSize.width: 320
                                asynchronous: true
                            }

                            StyledRect {
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                anchors.margins: Tokens.padding.small
                                visible: mini.current
                                implicitWidth: 28
                                implicitHeight: 28
                                radius: 14
                                color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.85)

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    text: "check"
                                    color: Colours.palette.m3onSurface
                                    fontStyle: Tokens.font.icon.small
                                }
                            }

                            StateLayer {
                                color: "white"
                                onClicked: Wallpapers.setWallpaper(mini.modelData.path)
                            }
                        }
                    }

                    MenuRow {
                        topLevel: true
                        owner: win
                        icon: "palette"
                        label: Tr.tr("Colors and themes")
                        submenu: "colors"
                    }

                    MenuRow {
                        topLevel: true
                        owner: win
                        icon: "style"
                        label: Tr.tr("Presets")
                        submenu: "presets"
                    }

                    MenuRow {
                        topLevel: true
                        owner: win
                        icon: "edit"
                        label: Tr.tr("Edit layout")
                        onActivated: win.editor("widgets")
                    }

                    MenuRow {
                        topLevel: true
                        owner: win
                        icon: "add"
                        label: Tr.tr("Open")
                        submenu: "apps"
                    }

                    MenuRow {
                        topLevel: true
                        owner: win
                        icon: "shuffle"
                        label: Tr.tr("Random wallpaper")
                        onActivated: win.doIt(() => Wallpapers.setRandom())
                    }

                    MenuRow {
                        topLevel: true
                        owner: win
                        icon: "settings"
                        label: Tr.tr("Settings")
                        onActivated: win.doIt(() => Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "open"]))
                    }
                }
            }

            Elevation {
                anchors.fill: submenu
                radius: submenu.radius
                level: 3
                visible: submenu.visible
            }

            StyledRect {
                id: submenu

                readonly property bool fitsRight: menu.x + menu.width + width + 8 < win.width

                visible: win.sub !== "" && win.visible
                x: fitsRight ? menu.x + menu.width + 6 : menu.x - width - 6
                y: Math.max(12, Math.min(menu.y + win.subY - Tokens.padding.small, win.height - height - 12))
                implicitWidth: 260
                implicitHeight: colSub.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.extraLarge
                color: Colours.palette.m3surfaceContainer

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    hoverEnabled: true
                }

                ColumnLayout {
                    id: colSub

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.small
                    spacing: 2

                    MenuRow {
                        owner: win
                        visible: win.sub === "colors"
                        icon: Colours.currentLight ? "dark_mode" : "light_mode"
                        label: Colours.currentLight ? Tr.tr("Dark mode") : Tr.tr("Light mode")
                        onActivated: win.doIt(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-m", Colours.currentLight ? "dark" : "light"]))
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.margins: Tokens.padding.small
                        visible: win.sub === "colors"
                        columns: 5
                        rowSpacing: Tokens.spacing.small
                        columnSpacing: Tokens.spacing.small

                        Dot {
                            colors: [Colours.palette.m3primary, Colours.palette.m3tertiary]
                            chosen: Colours.scheme === "dynamic"
                            onActivated: win.doIt(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-n", "dynamic"]))
                        }

                        Repeater {
                            model: {
                                if (win.sub !== "colors")
                                    return [];
                                const byName = {};
                                for (const s of Schemes.list)
                                    if (s.name !== "dynamic" && !byName[s.name])
                                        byName[s.name] = s;
                                return Object.values(byName).slice(0, 14);
                            }

                            Dot {
                                required property var modelData

                                colors: [`#${modelData.colours?.primary ?? "888"}`, `#${modelData.colours?.tertiary ?? "666"}`]
                                chosen: Colours.scheme === modelData.name
                                onActivated: win.doIt(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-n", modelData.name, "-f", modelData.flavour]))
                            }
                        }
                    }

                    MenuRow {
                        owner: win
                        visible: win.sub === "colors"
                        icon: "tune"
                        label: Tr.tr("More in editor")
                        onActivated: win.editor("estilo")
                    }

                    Repeater {
                        model: win.sub === "presets" ? Presets.visibleList : []

                        MenuRow {
                            owner: win
                            required property var modelData

                            icon: Presets.atual === modelData.id ? "check" : "style"
                            label: modelData.nome ?? modelData.id
                            onActivated: win.doIt(() => Presets.aplicar(modelData.id, true))
                        }
                    }

                    MenuRow {
                        owner: win
                        visible: win.sub === "presets"
                        icon: "add"
                        label: Tr.tr("Save current look")
                        onActivated: win.editor("estilo")
                    }

                    MenuRow {
                        owner: win
                        visible: win.sub === "apps"
                        icon: "terminal"
                        label: Tr.tr("Terminal")
                        onActivated: win.doIt(() => Quickshell.execDetached([...GlobalConfig.general.apps.terminal]))
                    }

                    MenuRow {
                        owner: win
                        visible: win.sub === "apps"
                        icon: "folder"
                        label: Tr.tr("Files")
                        onActivated: win.doIt(() => Quickshell.execDetached([...GlobalConfig.general.apps.explorer]))
                    }

                    Repeater {
                        model: win.sub === "apps" ? (GlobalConfig.launcher.favouriteApps ?? []).filter(id => !!DesktopEntries.heuristicLookup(id)).slice(0, 8) : []

                        MenuRow {
                            owner: win
                            required property string modelData
                            readonly property var entrada: DesktopEntries.heuristicLookup(modelData)

                            image: IconThemes.shellIcon(entrada?.icon ?? "", "application-x-executable")
                            label: entrada?.name ?? modelData
                            onActivated: win.doIt(() => entrada?.execute())
                        }
                    }

                    MenuRow {
                        owner: win
                        visible: win.sub === "apps"
                        icon: "widgets"
                        label: Tr.tr("Widget")
                        onActivated: win.editor("widgets")
                    }
                }
            }
        }
    }

    component MenuRow: StyledRect {
        id: row

        property string icon
        property string image
        property string label
        property string submenu

        signal activated

        property var owner: null
        property bool topLevel: false

        Layout.fillWidth: true
        implicitHeight: 52
        radius: Tokens.rounding.large
        color: submenu && owner?.sub === submenu ? Colours.palette.m3surfaceContainerHigh : "transparent"

        StateLayer {
            onClicked: {
                if (row.submenu)
                    row.owner?.openSub(row.submenu, row);
                else
                    row.activated();
            }
        }

        HoverHandler {
            onHoveredChanged: {
                if (!hovered || !row.owner || !row.topLevel)
                    return;
                if (row.submenu)
                    row.owner.openSub(row.submenu, row);
                else
                    row.owner.sub = "";
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.small
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            StyledRect {
                implicitWidth: 38
                implicitHeight: 38
                radius: 19
                color: Colours.palette.m3surfaceContainerHigh

                MaterialIcon {
                    anchors.centerIn: parent
                    visible: !row.image
                    text: row.icon
                    color: Colours.palette.m3onSurface
                    fontStyle: Tokens.font.icon.small
                }

                IconImage {
                    anchors.centerIn: parent
                    visible: !!row.image
                    implicitSize: 24
                    source: row.image
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: row.label
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            MaterialIcon {
                visible: !!row.submenu
                text: "chevron_right"
                color: Colours.palette.m3onSurfaceVariant
            }
        }
    }

    component Dot: Item {
        id: ball

        property var colors: []
        property bool chosen

        signal activated

        implicitWidth: 36
        implicitHeight: 36

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: ball.colors[0] ?? "gray"
            border.width: ball.chosen ? 3 : 0
            border.color: Colours.palette.m3onSurface
        }

        Rectangle {
            x: parent.width / 2
            width: parent.width / 2
            height: parent.height
            clip: true
            color: "transparent"

            Rectangle {
                x: -parent.x
                width: ball.width
                height: ball.height
                radius: width / 2
                color: ball.colors[1] ?? "gray"
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: ball.chosen ? 3 : 1
            border.color: ball.chosen ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant
        }

        StateLayer {
            radius: width / 2
            onClicked: ball.activated()
        }
    }
}
