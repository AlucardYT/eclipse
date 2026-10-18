import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Services
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    // Lyrics backends, ordered to match config::LyricsBackend (Auto, Local, LRCLIB, NetEase)
    readonly property list<MenuItem> lyricsItems: [
        MenuItem {
            text: Tr.trCtx("Automático", "lyrics backend")
        },
        MenuItem {
            text: Tr.trCtx("Local", "lyrics backend")
        },
        MenuItem {
            text: "LRCLIB"
        },
        MenuItem {
            text: "NetEase"
        }
    ]

    // GPU types, ordered to match config::GpuType (Auto, Nvidia, Generic, None)
    readonly property list<MenuItem> gpuItems: [
        MenuItem {
            text: Tr.trCtx("Automático", "gpu type")
        },
        MenuItem {
            text: "NVIDIA"
        },
        MenuItem {
            text: Tr.trCtx("Genérico", "gpu type")
        },
        MenuItem {
            text: Tr.trCtx("Nenhum", "gpu type")
        }
    ]

    title: Tr.tr("Serviços")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Detected running players, used as default-player options
        Variants {
            id: playerVariants

            model: [...new Set(Players.list.map(p => Players.getIdentity(p)).filter(id => id))]

            MenuItem {
                required property string modelData

                text: modelData
                icon: modelData === GlobalConfig.services.defaultPlayer ? "check" : ""
                activeIcon: "music_note"
            }
        }

        // Notifications
        SectionHeader {
            first: true
            text: Tr.tr("Notificações")
        }

        NavRow {
            first: true
            last: true
            icon: "notifications"
            text: Tr.tr("Notificações")
            subtext: Tr.tr("Notificações, avisos, tempos")
            onClicked: root.nState.openSubPage(1)
        }

        // Connections
        SectionHeader {
            text: Tr.tr("Atualização")
        }

        StepperRow {
            first: true
            label: Tr.tr("Atualização da mídia")
            // TRANSLATORS: ms is the millisecond unit, leave it untranslated
            subtext: Tr.tr("De quanto em quanto tempo a posição da mídia atualiza (ms)")
            value: GlobalConfig.dashboard.mediaUpdateInterval
            from: 100
            to: 2000
            stepSize: 50
            onMoved: v => GlobalConfig.dashboard.mediaUpdateInterval = v
        }

        StepperRow {
            label: Tr.tr("Atualização das estatísticas do sistema")
            // TRANSLATORS: CPU and GPU are hardware abbreviations, leave them untranslated
            subtext: Tr.tr("Intervalo de atualização de CPU, memória e GPU (segundos)")
            value: GlobalConfig.dashboard.resourceUpdateInterval / 1000
            from: 0.5
            to: 10
            stepSize: 0.5
            onMoved: v => GlobalConfig.dashboard.resourceUpdateInterval = Math.round(v * 1000)
        }

        StepperRow {
            last: true
            label: Tr.tr("Nova busca de Wi-Fi")
            subtext: Tr.tr("De quanto em quanto tempo as redes são buscadas de novo (segundos)")
            value: GlobalConfig.nexus.networkRescanInterval / 1000
            from: 5
            to: 120
            stepSize: 5
            onMoved: v => GlobalConfig.nexus.networkRescanInterval = Math.round(v * 1000)
        }

        // Media & lyrics
        SectionHeader {
            text: Tr.tr("Mídia e letras")
        }

        SelectRow {
            first: true
            label: Tr.tr("Fonte das letras")
            subtext: Tr.tr("Fonte usada para buscar letras sincronizadas")
            menuItems: root.lyricsItems
            active: root.lyricsItems[Lyrics.preferredBackend] ?? root.lyricsItems[0]
            onSelected: item => Lyrics.preferredBackend = root.lyricsItems.indexOf(item)
        }

        SelectRow {
            last: true
            label: Tr.tr("Player padrão")
            subtext: Tr.tr("Player preferido quando vários estão abertos")
            menuItems: playerVariants.instances
            active: menuItems.find(i => i.text === GlobalConfig.services.defaultPlayer) ?? null
            fallbackIcon: "music_note"
            fallbackText: GlobalConfig.services.defaultPlayer || Tr.trCtx("Automático", "default media player")
            onSelected: item => GlobalConfig.services.defaultPlayer = item.text
        }

        // Input increments
        SectionHeader {
            text: Tr.tr("Incrementos de entrada")
        }

        StepperRow {
            first: true
            label: Tr.tr("Passo do volume")
            subtext: Tr.tr("Quanto o volume muda a cada rolagem (%)")
            value: Math.round(GlobalConfig.services.audioIncrement * 100)
            from: 1
            to: 50
            stepSize: 1
            onMoved: v => GlobalConfig.services.audioIncrement = v / 100
        }

        StepperRow {
            label: Tr.tr("Passo do brilho")
            subtext: Tr.tr("Quanto o brilho muda a cada rolagem (%)")
            value: Math.round(GlobalConfig.services.brightnessIncrement * 100)
            from: 1
            to: 50
            stepSize: 1
            onMoved: v => GlobalConfig.services.brightnessIncrement = v / 100
        }

        StepperRow {
            last: true
            label: Tr.tr("Volume máximo")
            subtext: Tr.tr("Limite máximo do volume de saída (%)")
            value: Math.round(GlobalConfig.services.maxVolume * 100)
            from: 50
            to: 200
            stepSize: 5
            onMoved: v => GlobalConfig.services.maxVolume = v / 100
        }

        // Service tuning
        SectionHeader {
            text: Tr.tr("Ajuste de serviços")
        }

        NavRow {
            first: true
            icon: "sports_esports"
            text: Tr.tr("Modo jogo")
            subtext: Tr.tr("Defina como o MiDnight se comporta durante jogos")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            icon: "chat" // Using chat since discord icon might not be available in Material icons
            text: Tr.tr("Discord Rich Presence")
            subtext: Tr.tr("Divulgar seu status no Vesktop")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            icon: "picture_in_picture"
            text: Tr.tr("Picture in Picture")
            subtext: Tr.tr("Configure a posição e o foco do PiP")
            onClicked: root.nState.openSubPage(5)
        }

        NavRow {
            icon: "near_me"
            text: Tr.tr("Quick Share")
            subtext: Tr.tr("Início automático e visibilidade")
            onClicked: root.nState.openSubPage(6)
        }


        SelectRow {
            Layout.fillWidth: true
            last: true
            label: Tr.tr("GPU")
            subtext: Gpu.name ? Tr.tr("Monitorando: %1").arg(Gpu.name) : Tr.tr("Forçar tipo de GPU")
            menuOnTop: true
            menuItems: root.gpuItems
            active: root.gpuItems[GlobalConfig.services.gpuType]
            onSelected: item => GlobalConfig.services.gpuType = root.gpuItems.indexOf(item)
        }
    }
}
