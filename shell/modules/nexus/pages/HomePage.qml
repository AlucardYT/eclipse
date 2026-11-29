pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.modules.nexus
import qs.modules.nexus.common
import qs.i18n

// Início do Nexus: o visual (wallpaper, cores, presets) com atalhos para o editor, os
// botões rápidos do sistema e atalhos para as outras páginas.
PageBase {
    id: root

    readonly property int hora: new Date().getHours()
    readonly property string saudacao: hora < 5 ? Tr.tr("Good evening") : hora < 12 ? Tr.tr("Good morning") : hora < 18 ? Tr.tr("Good afternoon") : Tr.tr("Good evening")

    // atalhos: página do Nexus (índice do PageRegistry) ou seção do editor
    readonly property var atalhos: [
        {
            pagina: 11,
            icone: "desktop_windows"
        },
        {
            pagina: 3,
            icone: "wifi"
        },
        {
            pagina: 4,
            icone: "devices_other"
        },
        {
            pagina: 5,
            icone: "volume_up"
        },
        {
            pagina: 6,
            icone: "dock_to_bottom"
        },
        {
            pagina: 7,
            icone: "apps"
        },
        {
            pagina: 8,
            icone: "rocket_launch"
        },
        {
            pagina: 9,
            icone: "layers"
        },
        {
            pagina: 10,
            icone: "build"
        },
        {
            pagina: 12,
            icone: "extension"
        },
        {
            pagina: 13,
            icone: "sports_esports"
        },
        {
            pagina: 14,
            icone: "globe"
        }
    ]

    function editor(secao: string): void {
        Editor.abrir(secao, "");
        Qt.callLater(() => WindowFactory.close());
    }

    title: Tr.tr("Home")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        // ---- o visual ----

        SurfaceClip {
            id: heroi

            Layout.fillWidth: true
            implicitHeight: Math.round(width * 0.42)
            radius: Tokens.rounding.extraLarge
            level: Surface.High

            Image {
                anchors.fill: parent
                source: Wallpapers.actualCurrent ? `file://${Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)}` : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 900
                asynchronous: true
            }

            Surface {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Tokens.padding.large
                implicitHeight: heroiConteudo.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large
                level: Surface.High

                ColumnLayout {
                    id: heroiConteudo

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.small

                    StyledText {
                        Layout.fillWidth: true
                        text: `${root.saudacao}, ${SysInfo.user}`
                        font: Tokens.font.headline.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: [SysInfo.osPrettyName || SysInfo.osName, SysInfo.uptimeCompact ? Tr.tr("up %1").arg(SysInfo.uptimeCompact) : ""].filter(t => t).join(" · ")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.medium
                        elide: Text.ElideRight
                    }

                    RowLayout {
                        Layout.topMargin: Tokens.spacing.extraSmall
                        spacing: Tokens.spacing.small

                        IconTextButton {
                            icon: "brush"
                            text: Tr.tr("Customize")
                            type: IconTextButton.Filled
                            onClicked: root.editor("estilo")
                        }

                        IconTextButton {
                            icon: "wallpaper"
                            text: Tr.tr("Change wallpaper")
                            type: IconTextButton.Tonal
                            onClicked: root.editor("papel")
                        }

                        IconButton {
                            icon: "shuffle"
                            type: IconButton.Tonal
                            onClicked: Wallpapers.setRandom()
                        }
                    }
                }
            }
        }

        // cores e modo
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            Bloco {
                Layout.fillWidth: true
                icone: Colours.currentLight ? "light_mode" : "dark_mode"
                titulo: Colours.currentLight ? Tr.tr("Light mode") : Tr.tr("Dark mode")
                texto: Tr.tr("Tap to change")
                onClicado: Quickshell.execDetached(["eclipse", "scheme", "set", "-m", Colours.currentLight ? "dark" : "light"])
            }

            Bloco {
                Layout.fillWidth: true
                icone: "palette"
                titulo: Colours.scheme === "dynamic" ? Tr.tr("Wallpaper colors") : Colours.scheme.charAt(0).toUpperCase() + Colours.scheme.slice(1)
                texto: Tr.tr("Palette and variant")
                cores: [Colours.palette.m3primary, Colours.palette.m3secondary, Colours.palette.m3tertiary]
                onClicado: root.editor("estilo")
            }

            Bloco {
                Layout.fillWidth: true
                icone: "widgets"
                titulo: Tr.tr("Widgets")
                texto: Widgets.instancias.length ? Tr.tr("%1 on desktop").arg(Widgets.instancias.length) : Tr.tr("None yet")
                onClicado: root.editor("widgets")
            }
        }

        // presets salvos
        ColumnLayout {
            Layout.fillWidth: true
            visible: Presets.visiveis.length > 0
            spacing: Tokens.spacing.small

            SectionHeader {
                first: true
                text: Tr.tr("Presets")
            }

            Flickable {
                Layout.fillWidth: true
                implicitHeight: 118
                contentWidth: linhaPresets.width
                flickableDirection: Flickable.HorizontalFlick
                clip: true

                Row {
                    id: linhaPresets

                    spacing: Tokens.spacing.small

                    Repeater {
                        model: Presets.visiveis

                        SurfaceClip {
                            id: preset

                            required property var modelData
                            readonly property bool atual: Presets.atual === modelData.id

                            width: 170
                            height: 118
                            radius: Tokens.rounding.large
                            color: atual ? Colours.palette.m3primaryContainer : Colours.tPalette.m3surfaceContainerHigh

                            Image {
                                anchors.fill: parent
                                anchors.bottomMargin: 30
                                source: preset.modelData.previa ?? ""
                                fillMode: Image.PreserveAspectCrop
                                sourceSize.width: 340
                                asynchronous: true
                            }

                            StyledText {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: Tokens.padding.small
                                anchors.leftMargin: Tokens.padding.medium
                                text: preset.modelData.nome
                                elide: Text.ElideRight
                                color: preset.atual ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                                font: Tokens.font.label.large
                            }

                            StateLayer {
                                onClicked: Presets.aplicar(preset.modelData.id, true)
                            }
                        }
                    }
                }
            }
        }

        // botões rápidos do sistema
        SectionHeader {
            first: !Presets.visiveis.length
            text: Tr.tr("Quick")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 4
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Rapido {
                icone: "do_not_disturb_on"
                nome: Tr.tr("Do not disturb")
                ligado: Notifs.dnd
                onClicado: Notifs.dnd = !Notifs.dnd
            }

            Rapido {
                icone: "sports_esports"
                nome: Tr.tr("Game mode")
                ligado: GameMode.enabled
                onClicado: GameMode.enabled = !GameMode.enabled
            }

            Rapido {
                icone: "coffee"
                nome: Tr.tr("Keep awake")
                ligado: IdleInhibitor.enabled
                onClicado: IdleInhibitor.enabled = !IdleInhibitor.enabled
            }

            Rapido {
                icone: "nightlight"
                nome: Tr.tr("Night Light")
                ligado: HyprSunset.active
                onClicado: HyprSunset.toggle(HyprSunset.temperature)
            }
        }

        // ---- área de trabalho (as páginas que saíram da lista: relógio, letras…) ----

        SectionHeader {
            text: Tr.tr("Desktop")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall / 2

            NavRow {
                first: true
                icon: "schedule"
                text: Tr.tr("Clock")
                subtext: Tr.tr("Background clock style, position and size")
                onClicked: root.nState.openSearchResult(1, 4)
            }

            NavRow {
                icon: "lyrics"
                text: Tr.tr("Desktop lyrics")
                subtext: GlobalConfig.background.desktopLyrics.enabled ? Tr.tr("Enabled") : Tr.tr("Disabled")
                onClicked: root.nState.openSearchResult(1, 2)
            }

            NavRow {
                icon: "equalizer"
                text: Tr.tr("Background visualiser")
                subtext: GlobalConfig.background.visualiser.enabled ? Tr.tr("Enabled") : Tr.tr("Disabled")
                onClicked: root.nState.openSearchResult(1, 3)
            }

            NavRow {
                icon: "graphic_eq"
                text: Tr.tr("Wallpaper to the beat")
                subtext: ShellExtras.wallBeat ? Tr.tr("Enabled") : Tr.tr("Disabled")
                onClicked: root.nState.openSearchResult(1, 5)
            }

            NavRow {
                icon: "3d_rotation"
                text: Tr.tr("Parallax")
                subtext: ShellExtras.parallax ? Tr.tr("Enabled") : Tr.tr("Disabled")
                onClicked: root.nState.openSearchResult(1, 6)
            }

            NavRow {
                last: true
                icon: "widgets"
                text: Tr.tr("Widgets")
                subtext: Tr.tr("Opens the widget editor")
                onClicked: root.editor("widgets")
            }
        }

        // ---- atalhos ----

        SectionHeader {
            text: Tr.tr("Settings")
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.padding.large
            columns: 3
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Repeater {
                model: root.atalhos

                Surface {
                    id: atalho

                    required property var modelData
                    readonly property var pagina: PageRegistry.pages[modelData.pagina]

                    Layout.fillWidth: true
                    implicitHeight: 68
                    radius: Tokens.rounding.large
                    level: Surface.High

                    StateLayer {
                        onClicked: root.nState.currentPageIdx = atalho.modelData.pagina
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Tokens.padding.medium
                        anchors.leftMargin: Tokens.padding.large
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: atalho.modelData.icone
                            color: Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.medium
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: atalho.pagina?.label ?? ""
                                font: Tokens.font.label.large
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: atalho.pagina?.description ?? ""
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.label.small
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- componentes ----

    component Bloco: Surface {
        id: bloco

        property string icone
        property string titulo
        property string texto
        property var cores: []

        signal clicado

        implicitHeight: 84
        radius: Tokens.rounding.large
        level: Surface.High

        StateLayer {
            onClicked: bloco.clicado()
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.medium

            StyledRect {
                implicitWidth: 44
                implicitHeight: 44
                radius: Tokens.rounding.full
                color: Colours.palette.m3secondaryContainer

                MaterialIcon {
                    anchors.centerIn: parent
                    text: bloco.icone
                    color: Colours.palette.m3onSecondaryContainer
                    fontStyle: Tokens.font.icon.medium
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.titulo
                    font: Tokens.font.title.small
                    elide: Text.ElideRight
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall

                    Repeater {
                        model: bloco.cores

                        StyledRect {
                            required property color modelData

                            implicitWidth: Tokens.spacing.medium
                            implicitHeight: Tokens.spacing.medium
                            radius: Tokens.rounding.full
                            color: modelData
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: bloco.texto
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    component Rapido: Surface {
        id: rapido

        property string icone
        property string nome
        property bool ligado

        signal clicado

        Layout.fillWidth: true
        implicitHeight: 76
        radius: ligado ? Tokens.rounding.extraLarge : Tokens.rounding.large
        level: Surface.High
        color: ligado ? Colours.palette.m3primary : levelColour(level)

        Behavior on radius {
            Anim {}
        }

        StateLayer {
            color: rapido.ligado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            onClicked: rapido.clicado()
        }

        ColumnLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: Tokens.padding.small
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: rapido.icone
                fill: rapido.ligado ? 1 : 0
                color: rapido.ligado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: rapido.nome
                color: rapido.ligado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                font: Tokens.font.label.medium
                elide: Text.ElideRight
            }
        }
    }
}
