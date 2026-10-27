pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import M3Shapes
import qs.components
import qs.components.controls
import qs.modules.nexus.common
import qs.modules.painel
import qs.services
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Painel")
    isSubPage: true

    readonly property list<MenuItem> dashboardShapeItems: [
        MenuItem {
            property int value: MaterialShape.Circle
            text: Tr.tr("Círculo")
        },
        MenuItem {
            property int value: MaterialShape.Square
            text: Tr.tr("Quadrado")
        },
        MenuItem {
            property int value: MaterialShape.Pill
            text: Tr.tr("Pílula")
        },
        MenuItem {
            property int value: MaterialShape.Diamond
            text: Tr.tr("Diamante")
        },
        MenuItem {
            property int value: MaterialShape.ClamShell
            text: Tr.tr("Concha")
        },
        MenuItem {
            property int value: MaterialShape.Pentagon
            text: Tr.tr("Pentágono")
        },
        MenuItem {
            property int value: MaterialShape.Gem
            text: Tr.tr("Gema")
        },
        MenuItem {
            property int value: MaterialShape.Cookie4Sided
            text: Tr.tr("Cookie de 4 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie6Sided
            text: Tr.tr("Cookie de 6 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie7Sided
            text: Tr.tr("Cookie de 7 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie9Sided
            text: Tr.tr("Cookie de 9 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie12Sided
            text: Tr.tr("Cookie de 12 lados")
        }
    ]

    readonly property list<MenuItem> lockShapeItems: [
        MenuItem {
            property int value: MaterialShape.Circle
            text: Tr.tr("Círculo")
        },
        MenuItem {
            property int value: MaterialShape.Square
            text: Tr.tr("Quadrado")
        },
        MenuItem {
            property int value: MaterialShape.Pill
            text: Tr.tr("Pílula")
        },
        MenuItem {
            property int value: MaterialShape.Diamond
            text: Tr.tr("Diamante")
        },
        MenuItem {
            property int value: MaterialShape.ClamShell
            text: Tr.tr("Concha")
        },
        MenuItem {
            property int value: MaterialShape.Pentagon
            text: Tr.tr("Pentágono")
        },
        MenuItem {
            property int value: MaterialShape.Gem
            text: Tr.tr("Gema")
        },
        MenuItem {
            property int value: MaterialShape.Cookie4Sided
            text: Tr.tr("Cookie de 4 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie6Sided
            text: Tr.tr("Cookie de 6 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie7Sided
            text: Tr.tr("Cookie de 7 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie9Sided
            text: Tr.tr("Cookie de 9 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie12Sided
            text: Tr.tr("Cookie de 12 lados")
        }
    ]

    readonly property list<MenuItem> mediaPresetItems: [
        MenuItem {
            property var preset: ({ mediaBgShapes: false, mediaVisualiser: true, mediaVisualiserBars: 16, mediaCoverRotate: false, mediaWavyProgress: false, mediaLyricGlow: false, mediaShowLyrics: true })
            text: Tr.tr("Leve")
        },
        MenuItem {
            property var preset: ({ mediaBgShapes: true, mediaVisualiser: true, mediaVisualiserBars: 24, mediaCoverRotate: true, mediaWavyProgress: true, mediaLyricGlow: true, mediaShowLyrics: true })
            text: Tr.tr("Completo")
        },
        MenuItem {
            property var preset: ({ mediaBgShapes: false, mediaVisualiser: false, mediaCoverRotate: false, mediaWavyProgress: false, mediaLyricGlow: false, mediaShowLyrics: true })
            text: Tr.tr("Mínimo")
        }
    ]

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // General
        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Ativado")
            configNode: root.targetConfig.dashboard
            propertyName: "enabled"
            checked: root.targetConfig.dashboard.enabled
            onToggled: {
                root.targetConfig.dashboard.enabled = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Mostrar ao passar o mouse")
            subtext: Tr.tr("Mostrar quando o cursor chegar na borda da tela")
            configNode: root.targetConfig.dashboard
            propertyName: "showOnHover"
            checked: root.targetConfig.dashboard.showOnHover
            onToggled: {
                root.targetConfig.dashboard.showOnHover = checked;
                root.targetConfig.save();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            label: Tr.tr("Formato da foto de perfil no painel")
            subtext: Tr.tr("Escolha o formato da foto de perfil no painel")
            configNode: root.targetConfig.dashboard
            propertyName: "profilePicShape"
            fallbackIcon: "person"
            fallbackText: Tr.tr("Pílula")
            active: {
                for (let i = 0; i < dashboardShapeItems.length; i++) {
                    if (dashboardShapeItems[i].value === root.targetConfig.dashboard.profilePicShape)
                        return dashboardShapeItems[i];
                }
                return dashboardShapeItems[0];
            }
            menuItems: dashboardShapeItems
            onSelected: item => {
                root.targetConfig.dashboard.profilePicShape = item.value;
                root.targetConfig.save();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            last: true
            label: Tr.tr("Formato da foto de perfil na tela de bloqueio")
            subtext: Tr.tr("Escolha o formato da foto de perfil na tela de bloqueio")
            configNode: root.targetConfig.lock
            propertyName: "profilePicShape"
            fallbackIcon: "lock"
            fallbackText: Tr.tr("Concha")
            active: {
                for (let i = 0; i < lockShapeItems.length; i++) {
                    if (lockShapeItems[i].value === root.targetConfig.lock.profilePicShape)
                        return lockShapeItems[i];
                }
                return lockShapeItems[0];
            }
            menuItems: lockShapeItems
            onSelected: item => {
                root.targetConfig.lock.profilePicShape = item.value;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Mostrar segundos no relógio")
            subtext: Tr.tr("Mostrar os segundos no relógio do painel principal")
            configNode: root.targetConfig.dashboard
            propertyName: "showClockSeconds"
            checked: root.targetConfig.dashboard.showClockSeconds
            onToggled: {
                root.targetConfig.dashboard.showClockSeconds = checked;
                root.targetConfig.save();
            }
        }

        // Tabs
        SectionHeader {
            text: Tr.tr("Abas")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Painel")
            configNode: root.targetConfig.dashboard
            propertyName: "showDashboard"
            checked: root.targetConfig.dashboard.showDashboard
            onToggled: {
                root.targetConfig.dashboard.showDashboard = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mídia")
            configNode: root.targetConfig.dashboard
            propertyName: "showMedia"
            checked: root.targetConfig.dashboard.showMedia
            onToggled: {
                root.targetConfig.dashboard.showMedia = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Desempenho")
            configNode: root.targetConfig.dashboard
            propertyName: "showPerformance"
            checked: root.targetConfig.dashboard.showPerformance
            onToggled: {
                root.targetConfig.dashboard.showPerformance = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Elo")
            subtext: Tr.tr("Celular conectado pelo Elo")
            checked: ShellExtras.dashElo
            onToggled: ShellExtras.dashElo = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Clima")
            configNode: root.targetConfig.dashboard
            propertyName: "showWeather"
            checked: root.targetConfig.dashboard.showWeather
            onToggled: {
                root.targetConfig.dashboard.showWeather = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            last: true
            text: Tr.tr("Terminal")
            configNode: root.targetConfig.dashboard
            propertyName: "showTerminal"
            checked: root.targetConfig.dashboard.showTerminal
            onToggled: {
                root.targetConfig.dashboard.showTerminal = checked;
                root.targetConfig.save();
            }
        }

        // General
        SectionHeader {
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Mensagem do Hyprland")
            subtext: Tr.tr("Mostrar a mensagem atual do Hyprland")
            configNode: root.targetConfig.dashboard
            propertyName: "showHyprlandSplash"
            checked: root.targetConfig.dashboard.showHyprlandSplash
            onToggled: {
                root.targetConfig.dashboard.showHyprlandSplash = checked;
                root.targetConfig.save();
            }
        }

        // Media
        SectionHeader {
            text: Tr.tr("Mídia")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Recolorir GIF de mídia")
            subtext: Tr.tr("Aplicar as cores do tema no GIF de mídia")
            configNode: root.targetConfig.dashboard
            propertyName: "colorizeMediaGif"
            checked: root.targetConfig.dashboard.colorizeMediaGif
            onToggled: {
                root.targetConfig.dashboard.colorizeMediaGif = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Usar formas Material")
            subtext: Tr.tr("Trocar o GIF de mídia por formas que reagem ao áudio")
            configNode: root.targetConfig.dashboard
            propertyName: "useMediaShapes"
            checked: root.targetConfig.dashboard.useMediaShapes
            onToggled: {
                root.targetConfig.dashboard.useMediaShapes = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Cores aleatórias nas formas")
            subtext: Tr.tr("Mudar as cores das formas aleatoriamente durante a transformação")
            configNode: root.targetConfig.dashboard
            propertyName: "randomizeMediaShapeColors"
            checked: root.targetConfig.dashboard.randomizeMediaShapeColors
            onToggled: {
                root.targetConfig.dashboard.randomizeMediaShapeColors = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Sincronizar com a música")
            subtext: Tr.tr("Escolher formas aleatórias no ritmo, em vez de pelo grave")
            configNode: root.targetConfig.dashboard
            propertyName: "syncMediaShapesToBeat"
            checked: root.targetConfig.dashboard.syncMediaShapesToBeat
            onToggled: {
                root.targetConfig.dashboard.syncMediaShapesToBeat = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Trocar letras por visuais")
            subtext: Tr.tr("Mostrar o GIF/formas na aba de mídia em vez das letras")
            configNode: root.targetConfig.dashboard
            propertyName: "replaceMediaLyricsWithVisuals"
            checked: root.targetConfig.dashboard.replaceMediaLyricsWithVisuals
            onToggled: {
                root.targetConfig.dashboard.replaceMediaLyricsWithVisuals = checked;
                root.targetConfig.save();
            }
        }

        // Media tab (efeitos opcionais)
        SectionHeader {
            text: Tr.tr("Aba de mídia")
        }

        SelectRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Predefinição")
            subtext: Tr.tr("Ajusta todos os efeitos de uma vez")
            fallbackIcon: "tune"
            fallbackText: Tr.tr("Personalizado")
            active: {
                const e = ShellExtras;
                for (let i = 0; i < root.mediaPresetItems.length; i++) {
                    const p = root.mediaPresetItems[i].preset;
                    if (Object.keys(p).every(k => e[k] === p[k]))
                        return root.mediaPresetItems[i];
                }
                return null;
            }
            menuItems: root.mediaPresetItems
            onSelected: item => {
                const p = item.preset;
                for (const k of Object.keys(p))
                    ShellExtras[k] = p[k];
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Letras")
            subtext: Tr.tr("Coluna de letras ao lado dos controles")
            checked: ShellExtras.mediaShowLyrics
            onToggled: ShellExtras.mediaShowLyrics = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Aviso da música")
            subtext: Tr.tr("Mostrar o nome da música no topo da tela quando a faixa muda")
            checked: PainelConfig.button("musicaTopo")
            onToggled: PainelConfig.setButton("musicaTopo", checked)
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Nome inteiro da música")
            subtext: Tr.tr("Quebrar o título em até duas linhas em vez de cortar com …")
            checked: ShellExtras.mediaFullTitle
            onToggled: ShellExtras.mediaFullTitle = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Visualizador")
            subtext: Tr.tr("Barras que reagem ao áudio em volta da capa")
            checked: ShellExtras.mediaVisualiser
            onToggled: ShellExtras.mediaVisualiser = checked
        }

        StepperRow {
            Layout.fillWidth: true
            label: Tr.tr("Barras do visualizador")
            subtext: Tr.tr("Menos barras = mais leve")
            enabled: ShellExtras.mediaVisualiser
            value: ShellExtras.mediaVisualiserBars
            from: 8
            to: 48
            stepSize: 4
            onMoved: v => ShellExtras.mediaVisualiserBars = v
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Capa girando")
            subtext: Tr.tr("Gira a capa do álbum enquanto toca")
            checked: ShellExtras.mediaCoverRotate
            onToggled: ShellExtras.mediaCoverRotate = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Barra de progresso ondulada")
            subtext: Tr.tr("Onda animada na barra de tempo")
            checked: ShellExtras.mediaWavyProgress
            onToggled: ShellExtras.mediaWavyProgress = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Brilho na letra atual")
            subtext: Tr.tr("Sombra e desfoque na linha que está tocando")
            checked: ShellExtras.mediaLyricGlow
            onToggled: ShellExtras.mediaLyricGlow = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Formas no fundo")
            subtext: Tr.tr("Formas flutuando atrás da aba (o mais pesado)")
            checked: ShellExtras.mediaBgShapes
            onToggled: ShellExtras.mediaBgShapes = checked
        }

        // Weather
        SectionHeader {
            text: Tr.tr("Clima")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Local do clima")
            subtext: Tr.tr("Mostrar a localização na aba do clima")
            configNode: root.targetConfig.dashboard
            propertyName: "showWeatherLocation"
            checked: root.targetConfig.dashboard.showWeatherLocation !== false
            onToggled: {
                root.targetConfig.dashboard.showWeatherLocation = checked;
                root.targetConfig.save();
            }
        }

        // Elo
        SectionHeader {
            text: Tr.tr("Elo")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Papel de parede do celular")
            subtext: Tr.tr("No desenho do celular, em vez do degradê com as cores do tema")
            checked: ShellExtras.eloWallpaper
            onToggled: ShellExtras.eloWallpaper = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Bateria")
            subtext: Tr.tr("Barra com a carga do celular")
            checked: ShellExtras.eloBattery
            onToggled: ShellExtras.eloBattery = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Notificações")
            subtext: Tr.tr("Notificações do celular, com botão para dispensar")
            checked: ShellExtras.eloNotifs
            onToggled: ShellExtras.eloNotifs = checked
        }

        StepperRow {
            Layout.fillWidth: true
            label: Tr.tr("Notificações mostradas")
            subtext: Tr.tr("As outras ficam no app do Elo")
            value: ShellExtras.eloMaxNotifs
            from: 1
            to: 10
            stepSize: 1
            onMoved: v => ShellExtras.eloMaxNotifs = v
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Botão Enviar arquivo")
            checked: ShellExtras.eloShareButton
            onToggled: ShellExtras.eloShareButton = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Botão Transmitir tela")
            checked: ShellExtras.eloMirrorButton
            onToggled: ShellExtras.eloMirrorButton = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Botão Abrir o Elo")
            checked: ShellExtras.eloOpenButton
            onToggled: ShellExtras.eloOpenButton = checked
        }

        // Performance widgets
        SectionHeader {
            text: Tr.tr("Widgets de desempenho")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Bateria")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showBattery"
            checked: root.targetConfig.dashboard.performance.showBattery
            onToggled: {
                root.targetConfig.dashboard.performance.showBattery = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("GPU")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showGpu"
            checked: root.targetConfig.dashboard.performance.showGpu
            onToggled: {
                root.targetConfig.dashboard.performance.showGpu = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("CPU")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showCpu"
            checked: root.targetConfig.dashboard.performance.showCpu
            onToggled: {
                root.targetConfig.dashboard.performance.showCpu = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Memória")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showMemory"
            checked: root.targetConfig.dashboard.performance.showMemory
            onToggled: {
                root.targetConfig.dashboard.performance.showMemory = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Armazenamento")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showStorage"
            checked: root.targetConfig.dashboard.performance.showStorage
            onToggled: {
                root.targetConfig.dashboard.performance.showStorage = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Rede")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showNetwork"
            checked: root.targetConfig.dashboard.performance.showNetwork
            onToggled: {
                root.targetConfig.dashboard.performance.showNetwork = checked;
                root.targetConfig.save();
            }
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Comportamento")
        }

        StepperRow {
            first: true
            last: true
            label: Tr.tr("Distância para arrastar")
            subtext: Tr.tr("Pixels arrastados até o painel abrir")
            configNode: root.targetConfig.dashboard
            propertyName: "dragThreshold"
            value: root.targetConfig.dashboard.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => {
                root.targetConfig.dashboard.dragThreshold = v;
                root.targetConfig.save();
            }
        }
    }
}
