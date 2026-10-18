import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Tamanhos da barra e do painel")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: TokenConfig.appearance.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Widgets da barra de status")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Largura interna")
            value: TokenConfig.sizes.bar.innerWidth
            from: 10
            to: 100
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.bar.innerWidth = v
            onReset: { TokenConfig.sizes.bar.resetOption("innerWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Tamanho da prévia da janela")
            value: TokenConfig.sizes.bar.windowPreviewSize
            from: 100
            to: 600
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.bar.windowPreviewSize = v
            onReset: { TokenConfig.sizes.bar.resetOption("windowPreviewSize"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura do menu da bandeja")
            value: TokenConfig.sizes.bar.trayMenuWidth
            from: 150
            to: 500
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.bar.trayMenuWidth = v
            onReset: { TokenConfig.sizes.bar.resetOption("trayMenuWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura da bateria")
            value: TokenConfig.sizes.bar.batteryWidth
            from: 100
            to: 400
            stepSize: 5
            showReset: true
            onMoved: v => TokenConfig.sizes.bar.batteryWidth = v
            onReset: { TokenConfig.sizes.bar.resetOption("batteryWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura da rede")
            value: TokenConfig.sizes.bar.networkWidth
            from: 150
            to: 500
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.bar.networkWidth = v
            onReset: { TokenConfig.sizes.bar.resetOption("networkWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Largura do layout de teclado")
            value: TokenConfig.sizes.bar.kbLayoutWidth
            from: 150
            to: 500
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.bar.kbLayoutWidth = v
            onReset: { TokenConfig.sizes.bar.resetOption("kbLayoutWidth"); }
        }

        SectionHeader {
            text: Tr.tr("Widgets do painel")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Largura do cartão do usuário")
            value: TokenConfig.sizes.dashboard.userWidth
            from: 200
            to: 500
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.userWidth = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("userWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Tamanho do logo")
            value: TokenConfig.sizes.dashboard.logoSize
            from: 16
            to: 64
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.logoSize = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("logoSize"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Tamanho do texto de tempo ligado")
            value: TokenConfig.sizes.dashboard.uptimeSize
            from: 16
            to: 64
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.uptimeSize = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("uptimeSize"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura do widget de data/hora")
            value: TokenConfig.sizes.dashboard.dateTimeWidth
            from: 80
            to: 300
            stepSize: 5
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.dateTimeWidth = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("dateTimeWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura do clima")
            value: TokenConfig.sizes.dashboard.weatherWidth
            from: 150
            to: 400
            stepSize: 5
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.weatherWidth = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("weatherWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura do widget de mídia")
            value: TokenConfig.sizes.dashboard.mediaWidth
            from: 100
            to: 400
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.mediaWidth = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("mediaWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura da seção de mídia")
            value: TokenConfig.sizes.dashboard.mediaSectionWidth
            from: 150
            to: 500
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.mediaSectionWidth = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("mediaSectionWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Tamanho da capa")
            value: TokenConfig.sizes.dashboard.mediaCoverArtSize
            from: 100
            to: 300
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.mediaCoverArtSize = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("mediaCoverArtSize"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura da aba de mídia")
            value: TokenConfig.sizes.dashboard.mediaTabWidth
            from: 400
            to: 1500
            stepSize: 20
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.mediaTabWidth = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("mediaTabWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Altura da aba de mídia")
            value: TokenConfig.sizes.dashboard.mediaTabHeight
            from: 200
            to: 600
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.dashboard.mediaTabHeight = v
            onReset: { TokenConfig.sizes.dashboard.resetOption("mediaTabHeight"); }
        }
    }
}
