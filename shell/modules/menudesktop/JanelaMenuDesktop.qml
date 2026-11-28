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

// Menu do botão direito na área de trabalho (services/MenuDesktop.qml), no estilo do ii:
// uma faixa de wallpapers em cima, linhas com ícone em círculo e submenus ao lado.
// Uma janela por cima de tudo na tela do clique: clicar fora ou Esc fecha.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: janela

        required property ShellScreen modelData
        readonly property bool minha: MenuDesktop.monitor === modelData.name

        // submenu aberto: "", "cores", "presets", "abrir"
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

            // clicar fora fecha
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

            // ---- menu ----

            StyledRect {
                id: menu

                // abre no clique e não sai da tela (deixa lugar para o submenu)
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

                    // faixa de wallpapers (o atual primeiro, com o check)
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

                    Linha {

                        principal: true

                        menuJanela: janela
                        icone: "palette"
                        texto: Tr.tr("Cores e temas")
                        submenu: "cores"
                    }

                    Linha {

                        principal: true

                        menuJanela: janela
                        icone: "style"
                        texto: Tr.tr("Presets")
                        submenu: "presets"
                    }

                    Linha {

                        principal: true

                        menuJanela: janela
                        icone: "edit"
                        texto: Tr.tr("Editar layout")
                        onClicado: janela.editor("widgets")
                    }

                    Linha {

                        principal: true

                        menuJanela: janela
                        icone: "add"
                        texto: Tr.tr("Abrir")
                        submenu: "abrir"
                    }

                    Linha {

                        principal: true

                        menuJanela: janela
                        icone: "shuffle"
                        texto: Tr.tr("Wallpaper aleatório")
                        onClicado: janela.fazer(() => Wallpapers.setRandom())
                    }

                    Linha {

                        principal: true

                        menuJanela: janela
                        icone: "settings"
                        texto: Tr.tr("Configurações")
                        onClicado: janela.fazer(() => Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "open"]))
                    }
                }
            }

            // ---- submenu (ao lado do menu, na altura da linha) ----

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

                    // cores e temas
                    Linha {
                        menuJanela: janela
                        visible: janela.sub === "cores"
                        icone: Colours.currentLight ? "dark_mode" : "light_mode"
                        texto: Colours.currentLight ? Tr.tr("Modo escuro") : Tr.tr("Modo claro")
                        onClicado: janela.fazer(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-m", Colours.currentLight ? "dark" : "light"]))
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.margins: Tokens.padding.small
                        visible: janela.sub === "cores"
                        columns: 5
                        rowSpacing: Tokens.spacing.small
                        columnSpacing: Tokens.spacing.small

                        Bolinha {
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

                            Bolinha {
                                required property var modelData

                                cores: [`#${modelData.colours?.primary ?? "888"}`, `#${modelData.colours?.tertiary ?? "666"}`]
                                marcada: Colours.scheme === modelData.name
                                onClicado: janela.fazer(() => Quickshell.execDetached(["eclipse", "scheme", "set", "-n", modelData.name, "-f", modelData.flavour]))
                            }
                        }
                    }

                    Linha {

                        menuJanela: janela
                        visible: janela.sub === "cores"
                        icone: "tune"
                        texto: Tr.tr("Mais no editor")
                        onClicado: janela.editor("estilo")
                    }

                    // presets
                    Repeater {
                        model: janela.sub === "presets" ? Presets.visiveis : []

                        Linha {

                            menuJanela: janela
                            required property var modelData

                            icone: Presets.atual === modelData.id ? "check" : "style"
                            texto: modelData.nome
                            onClicado: janela.fazer(() => Presets.aplicar(modelData.id, true))
                        }
                    }

                    Linha {

                        menuJanela: janela
                        visible: janela.sub === "presets"
                        icone: "add"
                        texto: Tr.tr("Salvar o visual atual")
                        onClicado: janela.editor("estilo")
                    }

                    // abrir
                    Linha {
                        menuJanela: janela
                        visible: janela.sub === "abrir"
                        icone: "terminal"
                        texto: Tr.tr("Terminal")
                        onClicado: janela.fazer(() => Quickshell.execDetached([...GlobalConfig.general.apps.terminal]))
                    }

                    Linha {

                        menuJanela: janela
                        visible: janela.sub === "abrir"
                        icone: "folder"
                        texto: Tr.tr("Arquivos")
                        onClicado: janela.fazer(() => Quickshell.execDetached([...GlobalConfig.general.apps.explorer]))
                    }

                    Repeater {
                        model: janela.sub === "abrir" ? (GlobalConfig.launcher.favouriteApps ?? []).filter(id => !!DesktopEntries.heuristicLookup(id)).slice(0, 8) : []

                        Linha {

                            menuJanela: janela
                            required property string modelData
                            readonly property var entrada: DesktopEntries.heuristicLookup(modelData)

                            imagem: Quickshell.iconPath(entrada?.icon ?? "", "application-x-executable")
                            texto: entrada?.name ?? modelData
                            onClicado: janela.fazer(() => entrada?.execute())
                        }
                    }

                    Linha {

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

    // ---- componentes ----

    // uma linha: ícone num círculo, texto e (se tiver submenu) a seta
    component Linha: StyledRect {
        id: linha

        property string icone
        property string imagem
        property string texto
        property string submenu

        signal clicado

        // a janela do menu (para abrir o submenu) e se a linha é do menu principal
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

        // passar o mouse numa linha com submenu abre ele (sem submenu, fecha o que estiver aberto)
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

    // uma paleta: dois semicírculos com as cores dela
    component Bolinha: Item {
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

        // metade direita com a segunda cor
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
