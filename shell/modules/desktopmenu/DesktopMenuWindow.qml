pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services
import qs.modules.launcher.services
import qs.i18n

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: janela

        required property ShellScreen modelData
        readonly property bool minha: MenuDesktop.monitor === modelData.name

        property string sub: ""
        property real subY: 0

        function fazer(acao: var): void {
            MenuDesktop.fechar();
            acao();
        }

        function editor(secao: string): void {
            fazer(() => Editor.abrir(secao, janela.modelData.name));
        }

        function abrirSub(nome: string, linha: Item): void {
            sub = nome;
            subY = linha.mapToItem(menu, 0, 0).y;
        }

        screen: modelData
        visible: minha && MenuDesktop.aberto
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
            id: raiz

            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: {
                if (janela.sub)
                    janela.sub = "";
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

                x: Math.max(12, Math.min(MenuDesktop.x, janela.width - width - 12))
                y: Math.max(12, Math.min(MenuDesktop.y, janela.height - height - 12))
                implicitWidth: 300
                implicitHeight: coluna.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.extraLarge
                color: Colours.palette.m3surfaceContainer
                scale: janela.visible ? 1 : 0.92
                opacity: janela.visible ? 1 : 0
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
                    id: coluna

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.small
                    spacing: 2

                    ListView {
                        id: faixa

                        Layout.fillWidth: true
                        Layout.bottomMargin: Tokens.spacing.small
                        implicitHeight: 112
                        orientation: ListView.Horizontal
                        spacing: Tokens.spacing.small
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: {
                            const todos = (Wallpapers.list ?? []).filter(w => !Wallpapers.isVideo(w.path) && !w.path.endsWith("project.json"));
                            const atual = todos.find(w => w.path === Wallpapers.actualCurrent);
                            const pasta = atual ? Wallpapers.colorFolderFor(atual) : "";
                            const outros = todos.filter(w => w !== atual);
                            outros.sort((a, b) => (Wallpapers.colorFolderFor(b) === pasta) - (Wallpapers.colorFolderFor(a) === pasta));
                            return [...(atual ? [atual] : []), ...outros].slice(0, 24);
                        }

                        WheelHandler {
                            acceptedDevices: PointerDevice.Mouse
                            onWheel: e => faixa.contentX = Math.max(0, Math.min(faixa.contentWidth - faixa.width, faixa.contentX - e.angleDelta.y))
                        }

                        delegate: StyledClippingRect {
                            id: mini

                            required property var modelData
                            readonly property bool atual: modelData.path === Wallpapers.actualCurrent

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
                                visible: mini.atual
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

                        principal: true

                        menuJanela: janela
                        icone: "palette"
                        texto: Tr.tr("Colors and themes")
                        submenu: "cores"
                    }

                    MenuRow {

                        principal: true

                        menuJanela: janela
                        icone: "style"
                        texto: Tr.tr("Presets")
                        submenu: "presets"
                    }

                    MenuRow {

                        principal: true

                        menuJanela: janela
                        icone: "edit"
                        texto: Tr.tr("Edit layout")
                        onClicado: janela.editor("widgets")
                    }

                    MenuRow {

                        principal: true

                        menuJanela: janela
                        icone: "add"
                        texto: Tr.tr("Open")
                        submenu: "abrir"
                    }

                    MenuRow {

                        principal: true

                        menuJanela: janela
                        icone: "shuffle"
                        texto: Tr.tr("Random wallpaper")
                        onClicado: janela.fazer(() => Wallpapers.setRandom())
                    }

                    MenuRow {

                        principal: true

                        menuJanela: janela
                        icone: "settings"
                        texto: Tr.tr("Settings")
                        onClicado: janela.fazer(() => Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "open"]))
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

                readonly property bool cabeDireita: menu.x + menu.width + width + 8 < janela.width

                visible: janela.sub !== "" && janela.visible
                x: cabeDireita ? menu.x + menu.width + 6 : menu.x - width - 6
                y: Math.max(12, Math.min(menu.y + janela.subY - Tokens.padding.small, janela.height - height - 12))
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
                        menuJanela: janela
                        visible: janela.sub === "cores"
                        icone: Colours.currentLight ? "dark_mode" : "light_mode"
                        texto: Colours.currentLight ? Tr.tr("Dark mode") : Tr.tr("Light mode")
                        onClicado: janela.fazer(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-m", Colours.currentLight ? "dark" : "light"]))
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.margins: Tokens.padding.small
                        visible: janela.sub === "cores"
                        columns: 5
                        rowSpacing: Tokens.spacing.small
                        columnSpacing: Tokens.spacing.small

                        Dot {
                            cores: [Colours.palette.m3primary, Colours.palette.m3tertiary]
                            marcada: Colours.scheme === "dynamic"
                            onClicado: janela.fazer(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-n", "dynamic"]))
                        }

                        Repeater {
                            model: {
                                if (janela.sub !== "cores")
                                    return [];
                                const porNome = {};
                                for (const s of Schemes.list)
                                    if (s.name !== "dynamic" && !porNome[s.name])
                                        porNome[s.name] = s;
                                return Object.values(porNome).slice(0, 14);
                            }

                            Dot {
                                required property var modelData

                                cores: [`#${modelData.colours?.primary ?? "888"}`, `#${modelData.colours?.tertiary ?? "666"}`]
                                marcada: Colours.scheme === modelData.name
                                onClicado: janela.fazer(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-n", modelData.name, "-f", modelData.flavour]))
                            }
                        }
                    }

                    MenuRow {

                        menuJanela: janela
                        visible: janela.sub === "cores"
                        icone: "tune"
                        texto: Tr.tr("More in editor")
                        onClicado: janela.editor("estilo")
                    }

                    Repeater {
                        model: janela.sub === "presets" ? Presets.visibleList : []

                        MenuRow {

                            menuJanela: janela
                            required property var modelData

                            icone: Presets.atual === modelData.id ? "check" : "style"
                            texto: modelData.nome
                            onClicado: janela.fazer(() => Presets.aplicar(modelData.id, true))
                        }
                    }

                    MenuRow {

                        menuJanela: janela
                        visible: janela.sub === "presets"
                        icone: "add"
                        texto: Tr.tr("Save current look")
                        onClicado: janela.editor("estilo")
                    }

                    MenuRow {
                        menuJanela: janela
                        visible: janela.sub === "abrir"
                        icone: "terminal"
                        texto: Tr.tr("Terminal")
                        onClicado: janela.fazer(() => Quickshell.execDetached([...GlobalConfig.general.apps.terminal]))
                    }

                    MenuRow {

                        menuJanela: janela
                        visible: janela.sub === "abrir"
                        icone: "folder"
                        texto: Tr.tr("Files")
                        onClicado: janela.fazer(() => Quickshell.execDetached([...GlobalConfig.general.apps.explorer]))
                    }

                    Repeater {
                        model: janela.sub === "abrir" ? (GlobalConfig.launcher.favouriteApps ?? []).filter(id => !!DesktopEntries.heuristicLookup(id)).slice(0, 8) : []

                        MenuRow {

                            menuJanela: janela
                            required property string modelData
                            readonly property var entrada: DesktopEntries.heuristicLookup(modelData)

                            imagem: Quickshell.iconPath(entrada?.icon ?? "", "application-x-executable")
                            texto: entrada?.name ?? modelData
                            onClicado: janela.fazer(() => entrada?.execute())
                        }
                    }

                    MenuRow {

                        menuJanela: janela
                        visible: janela.sub === "abrir"
                        icone: "widgets"
                        texto: Tr.tr("Widget")
                        onClicado: janela.editor("widgets")
                    }
                }
            }
        }
    }

    component MenuRow: StyledRect {
        id: linha

        property string icone
        property string imagem
        property string texto
        property string submenu

        signal clicado

        property var menuJanela: null
        property bool principal: false
        readonly property var janelaMenu: menuJanela

        Layout.fillWidth: true
        implicitHeight: 52
        radius: Tokens.rounding.large
        color: submenu && janelaMenu?.sub === submenu ? Colours.palette.m3surfaceContainerHigh : "transparent"

        StateLayer {
            onClicked: {
                if (linha.submenu)
                    linha.janelaMenu?.abrirSub(linha.submenu, linha);
                else
                    linha.clicado();
            }
        }

        HoverHandler {
            onHoveredChanged: {
                if (!hovered || !linha.janelaMenu || !linha.principal)
                    return;
                if (linha.submenu)
                    linha.janelaMenu.abrirSub(linha.submenu, linha);
                else
                    linha.janelaMenu.sub = "";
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
                    visible: !linha.imagem
                    text: linha.icone
                    color: Colours.palette.m3onSurface
                    fontStyle: Tokens.font.icon.small
                }

                IconImage {
                    anchors.centerIn: parent
                    visible: !!linha.imagem
                    implicitSize: 24
                    source: linha.imagem
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: linha.texto
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            MaterialIcon {
                visible: !!linha.submenu
                text: "chevron_right"
                color: Colours.palette.m3onSurfaceVariant
            }
        }
    }

    component Dot: Item {
        id: bola

        property var cores: []
        property bool marcada

        signal clicado

        implicitWidth: 36
        implicitHeight: 36

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: bola.cores[0] ?? "gray"
            border.width: bola.marcada ? 3 : 0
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
                width: bola.width
                height: bola.height
                radius: width / 2
                color: bola.cores[1] ?? "gray"
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: bola.marcada ? 3 : 1
            border.color: bola.marcada ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant
        }

        StateLayer {
            radius: width / 2
            onClicked: bola.clicado()
        }
    }
}
