import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Arredondamento e espaçamento")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: TokenConfig.appearance.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Arredondamento dos cantos")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Extra pequeno")
            value: TokenConfig.appearance.rounding.extraSmall
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.extraSmall = v
            onReset: { TokenConfig.appearance.rounding.resetOption("extraSmall"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Pequeno")
            value: TokenConfig.appearance.rounding.small
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.small = v
            onReset: { TokenConfig.appearance.rounding.resetOption("small"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Médio")
            value: TokenConfig.appearance.rounding.medium
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.medium = v
            onReset: { TokenConfig.appearance.rounding.resetOption("medium"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Grande")
            value: TokenConfig.appearance.rounding.large
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.large = v
            onReset: { TokenConfig.appearance.rounding.resetOption("large"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Grande aumentado")
            value: TokenConfig.appearance.rounding.largeIncreased
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.largeIncreased = v
            onReset: { TokenConfig.appearance.rounding.resetOption("largeIncreased"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Extra grande")
            value: TokenConfig.appearance.rounding.extraLarge
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.extraLarge = v
            onReset: { TokenConfig.appearance.rounding.resetOption("extraLarge"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Extra grande aumentado")
            value: TokenConfig.appearance.rounding.extraLargeIncreased
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.extraLargeIncreased = v
            onReset: { TokenConfig.appearance.rounding.resetOption("extraLargeIncreased"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Extra extra grande")
            value: TokenConfig.appearance.rounding.extraExtraLarge
            from: 0
            to: 150
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.appearance.rounding.extraExtraLarge = v
            onReset: { TokenConfig.appearance.rounding.resetOption("extraExtraLarge"); }
        }

        SectionHeader {
            text: Tr.tr("Espaçamento do layout")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Extra pequeno")
            value: TokenConfig.appearance.spacing.extraSmall
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.extraSmall = v
            onReset: { TokenConfig.appearance.spacing.resetOption("extraSmall"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Pequeno")
            value: TokenConfig.appearance.spacing.small
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.small = v
            onReset: { TokenConfig.appearance.spacing.resetOption("small"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Médio")
            value: TokenConfig.appearance.spacing.medium
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.medium = v
            onReset: { TokenConfig.appearance.spacing.resetOption("medium"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Grande")
            value: TokenConfig.appearance.spacing.large
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.large = v
            onReset: { TokenConfig.appearance.spacing.resetOption("large"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Grande aumentado")
            value: TokenConfig.appearance.spacing.largeIncreased
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.largeIncreased = v
            onReset: { TokenConfig.appearance.spacing.resetOption("largeIncreased"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Extra grande")
            value: TokenConfig.appearance.spacing.extraLarge
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.extraLarge = v
            onReset: { TokenConfig.appearance.spacing.resetOption("extraLarge"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Extra grande aumentado")
            value: TokenConfig.appearance.spacing.extraLargeIncreased
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.extraLargeIncreased = v
            onReset: { TokenConfig.appearance.spacing.resetOption("extraLargeIncreased"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Extra extra grande")
            value: TokenConfig.appearance.spacing.extraExtraLarge
            from: 0
            to: 150
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.appearance.spacing.extraExtraLarge = v
            onReset: { TokenConfig.appearance.spacing.resetOption("extraExtraLarge"); }
        }

        SectionHeader {
            text: Tr.tr("Espaçamento interno")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Extra pequeno")
            value: TokenConfig.appearance.padding.extraSmall
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.extraSmall = v
            onReset: { TokenConfig.appearance.padding.resetOption("extraSmall"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Pequeno")
            value: TokenConfig.appearance.padding.small
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.small = v
            onReset: { TokenConfig.appearance.padding.resetOption("small"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Médio")
            value: TokenConfig.appearance.padding.medium
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.medium = v
            onReset: { TokenConfig.appearance.padding.resetOption("medium"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Grande")
            value: TokenConfig.appearance.padding.large
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.large = v
            onReset: { TokenConfig.appearance.padding.resetOption("large"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Grande aumentado")
            value: TokenConfig.appearance.padding.largeIncreased
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.largeIncreased = v
            onReset: { TokenConfig.appearance.padding.resetOption("largeIncreased"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Extra grande")
            value: TokenConfig.appearance.padding.extraLarge
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.extraLarge = v
            onReset: { TokenConfig.appearance.padding.resetOption("extraLarge"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Extra grande aumentado")
            value: TokenConfig.appearance.padding.extraLargeIncreased
            from: 0
            to: 100
            stepSize: 1
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.extraLargeIncreased = v
            onReset: { TokenConfig.appearance.padding.resetOption("extraLargeIncreased"); }
        }

        StepperRow {
            Layout.topMargin: TokenConfig.appearance.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Extra extra grande")
            value: TokenConfig.appearance.padding.extraExtraLarge
            from: 0
            to: 150
            stepSize: 2
            showReset: true
            onMoved: v => TokenConfig.appearance.padding.extraExtraLarge = v
            onReset: { TokenConfig.appearance.padding.resetOption("extraExtraLarge"); }
        }
    }
}
