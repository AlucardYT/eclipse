import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Tamanhos dos elementos do shell")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: TokenConfig.appearance.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Launcher de apps")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Largura do item")
            value: TokenConfig.sizes.launcher.itemWidth
            from: 200
            to: 1000
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.launcher.itemWidth = v
            onReset: { TokenConfig.sizes.launcher.resetOption("itemWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Altura do item")
            value: TokenConfig.sizes.launcher.itemHeight
            from: 20
            to: 150
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.launcher.itemHeight = v
            onReset: { TokenConfig.sizes.launcher.resetOption("itemHeight"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura da grade de wallpapers")
            value: TokenConfig.sizes.launcher.wallpaperWidth
            from: 100
            to: 500
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.launcher.wallpaperWidth = v
            onReset: { TokenConfig.sizes.launcher.resetOption("wallpaperWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Altura da grade de wallpapers")
            value: TokenConfig.sizes.launcher.wallpaperHeight
            from: 80
            to: 400
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.launcher.wallpaperHeight = v
            onReset: { TokenConfig.sizes.launcher.resetOption("wallpaperHeight"); }
        }

        SectionHeader {
            text: Tr.tr("Notificações")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Largura da notificação")
            value: TokenConfig.sizes.notifs.width
            from: 200
            to: 600
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.notifs.width = v
            onReset: { TokenConfig.sizes.notifs.resetOption("width"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Tamanho da imagem do app")
            value: TokenConfig.sizes.notifs.image
            from: 16
            to: 96
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.notifs.image = v
            onReset: { TokenConfig.sizes.notifs.resetOption("image"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Tamanho do indicador")
            value: TokenConfig.sizes.notifs.badge
            from: 8
            to: 48
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.notifs.badge = v
            onReset: { TokenConfig.sizes.notifs.resetOption("badge"); }
        }

        SectionHeader {
            text: Tr.tr("OSD e controles de volume")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Largura do controle deslizante")
            value: TokenConfig.sizes.osd.sliderWidth
            from: 8
            to: 100
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.sizes.osd.sliderWidth = v
            onReset: { TokenConfig.sizes.osd.resetOption("sliderWidth"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Altura do controle deslizante")
            value: TokenConfig.sizes.osd.sliderHeight
            from: 50
            to: 400
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.osd.sliderHeight = v
            onReset: { TokenConfig.sizes.osd.resetOption("sliderHeight"); }
        }

        SectionHeader {
            text: Tr.tr("Pop-ups e painéis da área de trabalho")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Tamanho dos botões do menu de sessão")
            value: TokenConfig.sizes.session.button
            from: 40
            to: 150
            stepSize: 5
            showReset: true
            onMoved: v => TokenConfig.sizes.session.button = v
            onReset: { TokenConfig.sizes.session.resetOption("button"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura da barra lateral")
            value: TokenConfig.sizes.sidebar.width
            from: 200
            to: 600
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.sidebar.width = v
            onReset: { TokenConfig.sizes.sidebar.resetOption("width"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Largura do painel de utilitários")
            value: TokenConfig.sizes.utilities.width
            from: 200
            to: 600
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.utilities.width = v
            onReset: { TokenConfig.sizes.utilities.resetOption("width"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Largura dos avisos")
            value: TokenConfig.sizes.utilities.toastWidth
            from: 200
            to: 600
            stepSize: 10
            showReset: true
            onMoved: v => TokenConfig.sizes.utilities.toastWidth = v
            onReset: { TokenConfig.sizes.utilities.resetOption("toastWidth"); }
        }
    }
}
