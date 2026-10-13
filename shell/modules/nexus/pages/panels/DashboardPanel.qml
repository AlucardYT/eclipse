pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import M3Shapes
import qs.components
import qs.components.controls
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Painel")
    isSubPage: true

    readonly property list<MenuItem> dashboardShapeItems: [
        MenuItem {
            property int value: MaterialShape.Circle
            text: qsTr("Círculo")
        },
        MenuItem {
            property int value: MaterialShape.Square
            text: qsTr("Quadrado")
        },
        MenuItem {
            property int value: MaterialShape.Pill
            text: qsTr("Pílula")
        },
        MenuItem {
            property int value: MaterialShape.Diamond
            text: qsTr("Diamante")
        },
        MenuItem {
            property int value: MaterialShape.ClamShell
            text: qsTr("Concha")
        },
        MenuItem {
            property int value: MaterialShape.Pentagon
            text: qsTr("Pentágono")
        },
        MenuItem {
            property int value: MaterialShape.Gem
            text: qsTr("Gema")
        },
        MenuItem {
            property int value: MaterialShape.Cookie4Sided
            text: qsTr("Cookie de 4 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie6Sided
            text: qsTr("Cookie de 6 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie7Sided
            text: qsTr("Cookie de 7 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie9Sided
            text: qsTr("Cookie de 9 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie12Sided
            text: qsTr("Cookie de 12 lados")
        }
    ]

    readonly property list<MenuItem> lockShapeItems: [
        MenuItem {
            property int value: MaterialShape.Circle
            text: qsTr("Círculo")
        },
        MenuItem {
            property int value: MaterialShape.Square
            text: qsTr("Quadrado")
        },
        MenuItem {
            property int value: MaterialShape.Pill
            text: qsTr("Pílula")
        },
        MenuItem {
            property int value: MaterialShape.Diamond
            text: qsTr("Diamante")
        },
        MenuItem {
            property int value: MaterialShape.ClamShell
            text: qsTr("Concha")
        },
        MenuItem {
            property int value: MaterialShape.Pentagon
            text: qsTr("Pentágono")
        },
        MenuItem {
            property int value: MaterialShape.Gem
            text: qsTr("Gema")
        },
        MenuItem {
            property int value: MaterialShape.Cookie4Sided
            text: qsTr("Cookie de 4 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie6Sided
            text: qsTr("Cookie de 6 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie7Sided
            text: qsTr("Cookie de 7 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie9Sided
            text: qsTr("Cookie de 9 lados")
        },
        MenuItem {
            property int value: MaterialShape.Cookie12Sided
            text: qsTr("Cookie de 12 lados")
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
            text: qsTr("Ativado")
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
            text: qsTr("Mostrar ao passar o mouse")
            subtext: qsTr("Mostrar quando o cursor chegar na borda da tela")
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
            label: qsTr("Formato da foto de perfil no painel")
            subtext: qsTr("Escolha o formato da foto de perfil no painel")
            configNode: root.targetConfig.dashboard
            propertyName: "profilePicShape"
            fallbackIcon: "person"
            fallbackText: qsTr("Pílula")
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
            label: qsTr("Formato da foto de perfil na tela de bloqueio")
            subtext: qsTr("Escolha o formato da foto de perfil na tela de bloqueio")
            configNode: root.targetConfig.lock
            propertyName: "profilePicShape"
            fallbackIcon: "lock"
            fallbackText: qsTr("Concha")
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
            text: qsTr("Mostrar segundos no relógio")
            subtext: qsTr("Mostrar os segundos no relógio do painel principal")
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
            text: qsTr("Painel")
            configNode: root.targetConfig.dashboard
            propertyName: "showDashboard"
            checked: root.targetConfig.dashboard.showDashboard
            onToggled: {
                root.targetConfig.dashboard.showDashboard = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Mídia")
            configNode: root.targetConfig.dashboard
            propertyName: "showMedia"
            checked: root.targetConfig.dashboard.showMedia
            onToggled: {
                root.targetConfig.dashboard.showMedia = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Desempenho")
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
            text: qsTr("Clima")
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
            text: qsTr("Terminal")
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
            text: qsTr("Geral")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: qsTr("Mensagem do Hyprland")
            subtext: qsTr("Mostrar a mensagem atual do Hyprland")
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
            text: qsTr("Mídia")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: qsTr("Recolorir GIF de mídia")
            subtext: qsTr("Aplicar as cores do tema no GIF de mídia")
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
            text: qsTr("Usar formas Material")
            subtext: qsTr("Trocar o GIF de mídia por formas que reagem ao áudio")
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
            text: qsTr("Cores aleatórias nas formas")
            subtext: qsTr("Mudar as cores das formas aleatoriamente durante a transformação")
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
            text: qsTr("Sincronizar com a música")
            subtext: qsTr("Escolher formas aleatórias no ritmo, em vez de pelo grave")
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
            text: qsTr("Trocar letras por visuais")
            subtext: qsTr("Mostrar o GIF/formas na aba de mídia em vez das letras")
            configNode: root.targetConfig.dashboard
            propertyName: "replaceMediaLyricsWithVisuals"
            checked: root.targetConfig.dashboard.replaceMediaLyricsWithVisuals
            onToggled: {
                root.targetConfig.dashboard.replaceMediaLyricsWithVisuals = checked;
                root.targetConfig.save();
            }
        }

        // Weather
        SectionHeader {
            text: qsTr("Clima")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: qsTr("Local do clima")
            subtext: qsTr("Mostrar a localização na aba do clima")
            configNode: root.targetConfig.dashboard
            propertyName: "showWeatherLocation"
            checked: root.targetConfig.dashboard.showWeatherLocation !== false
            onToggled: {
                root.targetConfig.dashboard.showWeatherLocation = checked;
                root.targetConfig.save();
            }
        }

        // Performance widgets
        SectionHeader {
            text: Tr.tr("Widgets de desempenho")
        }

        ToggleRow {
            first: true
            text: qsTr("Bateria")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showBattery"
            checked: root.targetConfig.dashboard.performance.showBattery
            onToggled: {
                root.targetConfig.dashboard.performance.showBattery = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("GPU")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showGpu"
            checked: root.targetConfig.dashboard.performance.showGpu
            onToggled: {
                root.targetConfig.dashboard.performance.showGpu = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("CPU")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showCpu"
            checked: root.targetConfig.dashboard.performance.showCpu
            onToggled: {
                root.targetConfig.dashboard.performance.showCpu = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Memória")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showMemory"
            checked: root.targetConfig.dashboard.performance.showMemory
            onToggled: {
                root.targetConfig.dashboard.performance.showMemory = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Armazenamento")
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
            text: qsTr("Rede")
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
            label: qsTr("Distância para arrastar")
            subtext: qsTr("Pixels arrastados até o painel abrir")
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
