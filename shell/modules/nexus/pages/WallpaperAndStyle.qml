pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse
import Eclipse.Components
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.components.images
import qs.services
import qs.utils
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    readonly property list<MenuItem> hwDecoderItems: [
        MenuItem { text: Tr.tr("Automático") },
        MenuItem { text: Tr.tr("Software") },
        MenuItem { text: "VAAPI" },
        MenuItem { text: "VDPAU" },
        MenuItem { text: "CUDA" },
        MenuItem { text: "Vulkan" },
        MenuItem { text: "DRM" }
    ]
    readonly property list<string> hwDecoderValues: ["auto", "none", "vaapi", "vdpau", "cuda", "vulkan", "drm"]
    readonly property var hwDecoderIndexMap: ({
        "auto": 0, "none": 1, "vaapi": 2, "vdpau": 3,
        "cuda": 4, "vulkan": 5, "drm": 6
    })

    function hwDecoderToIndex(val: string): int {
        const v = (val ?? "none").toLowerCase();
        return v in hwDecoderIndexMap ? hwDecoderIndexMap[v] : 1; // Default to software (none)
    }

    title: Tr.tr("Wallpaper e estilo")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        StyledClippingRect {
            id: wallWrapper

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: {
                const screen = root.nState.screen;
                return implicitHeight / screen.height * screen.width;
            }
            implicitHeight: {
                const screen = root.nState.screen;
                const cWidth = root.cappedWidth;
                return Math.min(Math.round(cWidth * 0.4), cWidth / screen.width * screen.height);
            }

            color: Colours.tPalette.m3surfaceContainer
            radius: Tokens.rounding.large

            Loader {
                anchors.centerIn: parent
                opacity: Config.background.wallpaperEnabled ? 0 : 1
                active: opacity > 0

                sourceComponent: ColumnLayout {
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "hide_image"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.extraLarge
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Tr.tr("Wallpaper desativado")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.large
                    }
                }

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }

            Item {
                anchors.fill: parent
                opacity: Config.background.wallpaperEnabled ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }

                Loader {
                    id: wallIndicatorLoader

                    anchors.centerIn: parent

                    opacity: 0
                    active: opacity > 0

                    sourceComponent: StyledRect {
                        implicitWidth: wallLoadingIndicator.implicitSize + Tokens.padding.largeIncreased * 2
                        implicitHeight: wallLoadingIndicator.implicitSize + Tokens.padding.largeIncreased * 2

                        color: Colours.palette.m3primaryContainer
                        radius: Tokens.rounding.full

                        LoadingIndicator {
                            id: wallLoadingIndicator

                            anchors.centerIn: parent
                            containsIcon: true
                            implicitSize: Math.min(wallWrapper.implicitWidth, wallWrapper.implicitHeight) * 0.4
                        }
                    }

                    Behavior on opacity {
                        Anim {
                            type: Anim.DefaultEffects
                        }
                    }
                }

                Timer {
                    id: wallLoadDebounceTimer

                    interval: 100
                    onTriggered: {
                        if (wallImg.status !== Image.Ready)
                            wallIndicatorLoader.opacity = 1;
                    }
                }

                FadeImage {
                    id: wallImg

                    anchors.fill: parent
                    source: Wallpapers.getThumbnailPath(Wallpapers.current)
                    preventInit: wallIndicatorLoader.opacity > 0
                    fadeOutAnim: Anim.DefaultEffects
                    fadeInAnim: Anim.SlowEffects

                    onSourceChanged: wallLoadDebounceTimer.restart()

                    onStatusChanged: {
                        if (status === Image.Ready) {
                            wallLoadDebounceTimer.stop();
                            wallIndicatorLoader.opacity = 0;
                        }
                    }
                }
            }

            IconTextButton {
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                anchors.margins: Tokens.padding.medium

                icon: "save"
                text: Tr.tr("Salvar recolorido")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Filled
                horizontalPadding: Tokens.padding.large
                verticalPadding: Tokens.padding.medium
                
                visible: Config.background.wallpaperEnabled && Config.background.wallpaperRecolor
                opacity: visible ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }

                onClicked: {
                    const bgWin = ShellState.componentsFor(root.nState.screen).background;
                    if (bgWin && bgWin.wallpaperLoader && bgWin.wallpaperLoader.item && bgWin.wallpaperLoader.item.current) {
                        const path = Paths.home + "/Downloads/recolored_wallpaper.png";
                        CUtils.saveItem(bgWin.wallpaperLoader.item.current, "file://" + path, function() {
                            Notifs.sendToast("Wallpaper Saved", "Saved to ~/Downloads/recolored_wallpaper.png", "image", null, null);
                        });
                    }
                }
            }
        }

        ButtonRow {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "wallpaper"
                text: Tr.tr("Wallpapers")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                disabled: !Config.background.wallpaperEnabled
                onClicked: root.nState.openSubPage(1) // Wallpaper page
            }

            IconTextButton {
                icon: "palette"
                text: Tr.tr("Cores")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: root.nState.openSubPage(3) // Colours page
            }
        }

        SectionHeader {
            text: Tr.tr("Wallpaper")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: Tr.tr("Mostrar wallpaper")
            checked: Config.background.wallpaperEnabled
            onToggled: GlobalConfig.background.wallpaperEnabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Recolorir wallpaper")
            subtext: Tr.tr("Tingir o wallpaper para combinar com esquemas de cores fixos")
            checked: Config.background.wallpaperRecolor
            onToggled: GlobalConfig.background.wallpaperRecolor = checked
            enabled: Config.background.wallpaperEnabled
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            icon: ""
            label: Tr.tr("Intensidade da recoloração")
            valueLabel: Math.round(value * 100) + "%"
            value: Config.background.wallpaperRecolorStrength
            enabled: Config.background.wallpaperRecolor && Config.background.wallpaperEnabled
            onMoved: v => GlobalConfig.background.wallpaperRecolorStrength = v
        }

        SelectRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true

            label: Tr.tr("Decodificador de vídeo por hardware")
            menuOnTop: true
            menuItems: root.hwDecoderItems
            active: root.hwDecoderItems[root.hwDecoderToIndex(WallpaperPauser.hwDecoder)]
            onSelected: item => WallpaperPauser.setHwDecoder(root.hwDecoderValues[root.hwDecoderItems.indexOf(item)])
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true

            text: Tr.tr("Pausar wallpapers animados na bateria")
            checked: WallpaperPauser.pauseOnBattery
            onToggled: WallpaperPauser.pauseOnBattery = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true

            text: Tr.tr("Pausar wallpapers animados atrás de janelas")
            checked: WallpaperPauser.pauseOnWindowOverlap
            onToggled: WallpaperPauser.pauseOnWindowOverlap = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true

            last: true
            text: Tr.tr("Animar troca de wallpaper")
            checked: Wallpapers.enableAnimation
            onToggled: Wallpapers.enableAnimation = checked
        }

        SectionHeader {
            text: Tr.tr("Aparência")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Modo moldura (preto total)")
            subtext: Tr.tr("Deixar o shell preto total para combinar com a moldura da tela")
            checked: Config.appearance.pitchBlack
            onToggled: GlobalConfig.appearance.pitchBlack = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Ilhas")
            subtext: Tr.tr("Cada elemento aparece como um widget flutuante separado (muito experimental)")
            checked: GlobalConfig.appearance.islands
            onToggled: GlobalConfig.appearance.islands = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Transparência")
            checked: Colours.transparency.enabled
            onToggled: {
                GlobalConfig.appearance.transparency.enabled = checked;
                GlobalConfig.utilities.toasts.transparency = checked;
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Nível de transparência base")
            value: Colours.transparency.base
            valueLabel: Math.round(value * 100) + "%"
            onMoved: v => GlobalConfig.appearance.transparency.base = v
            enabled: Colours.transparency.enabled
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Nível de transparência das camadas")
            value: Colours.transparency.layers
            valueLabel: Math.round(value * 100) + "%"
            onMoved: v => GlobalConfig.appearance.transparency.layers = v
            enabled: Colours.transparency.enabled
        }


        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            last: true
            text: Tr.tr("Tema escuro")
            checked: !Colours.light
            onToggled: Colours.setMode(checked ? "dark" : "light")
        }

        SectionHeader {
            text: Tr.tr("Sunrice")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Estilo Sunrice")
            subtext: Tr.tr("Contornos, luz e brilho nos cartões do shell. Desligado volta ao visual clássico")
            checked: Sunrice.enabled
            onToggled: Sunrice.enabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            enabled: Sunrice.enabled
            text: Tr.tr("Contornos finos")
            subtext: Tr.tr("Borda de 1 px que separa os cartões do fundo")
            checked: Sunrice.rimsEnabled
            onToggled: Sunrice.rimsEnabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            enabled: Sunrice.enabled
            text: Tr.tr("Luz no topo")
            subtext: Tr.tr("Leve clareamento no alto de cada cartão")
            checked: Sunrice.sheenEnabled
            onToggled: Sunrice.sheenEnabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            enabled: Sunrice.enabled
            text: Tr.tr("Brilho de destaque")
            subtext: Tr.tr("Cartões principais e itens ativos ganham um brilho na cor do tema")
            checked: Sunrice.glowEnabled && Sunrice.accentGlowEnabled
            onToggled: {
                Sunrice.glowEnabled = checked;
                Sunrice.accentGlowEnabled = checked;
            }
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            enabled: Sunrice.enabled
            text: Tr.tr("Anel de foco do teclado")
            subtext: Tr.tr("Mostra onde está o foco ao navegar com Tab")
            checked: Sunrice.focusRingsEnabled
            onToggled: Sunrice.focusRingsEnabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Reduzir movimento")
            subtext: Tr.tr("Animações curtas, sem deslizes longos nem efeito de mola")
            checked: Sunrice.reducedMotion
            onToggled: Sunrice.reducedMotion = checked
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            last: true
            label: Tr.tr("Velocidade das animações")
            value: (1.6 - GlobalConfig.appearance.anim.durations.scale) / 1.2
            valueLabel: Math.round(100 / Math.max(0.01, GlobalConfig.appearance.anim.durations.scale)) + "%"
            onMoved: v => GlobalConfig.appearance.anim.durations.scale = Math.round((1.6 - v * 1.2) * 20) / 20
        }
    }
}
