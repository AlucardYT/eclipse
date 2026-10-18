import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components.controls
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root
    title: Tr.tr("Visualizador no plano de fundo")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Ativar visualizador no plano de fundo")
            configNode: root.targetConfig.background.visualiser
            propertyName: "enabled"
            checked: root.targetConfig.background.visualiser.enabled
            onToggled: {
                root.targetConfig.background.visualiser.enabled = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Esconder visualizador automaticamente")
            subtext: Tr.tr("Esconder o visualizador quando houver janela aberta")
            configNode: root.targetConfig.background.visualiser
            propertyName: "autoHide"
            checked: root.targetConfig.background.visualiser.autoHide
            onToggled: {
                root.targetConfig.background.visualiser.autoHide = checked;
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.visualiser.enabled
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Desfocar o fundo")
            subtext: Tr.tr("Desfocar o wallpaper atrás do visualizador")
            configNode: root.targetConfig.background.visualiser
            propertyName: "blur"
            checked: root.targetConfig.background.visualiser.blur
            onToggled: {
                root.targetConfig.background.visualiser.blur = checked;
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.visualiser.enabled
        }

        SelectRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Renderizador")
            configNode: root.targetConfig.background.visualiser
            propertyName: "renderer"
            menuItems: [
                MenuItem { text: Tr.tr("GPU (Shader)") },
                MenuItem { text: Tr.tr("CPU (QPainter)") }
            ]
            active: root.targetConfig.background.visualiser.renderer === "cpu" ? menuItems[1] : menuItems[0]
            onSelected: item => {
                root.targetConfig.background.visualiser.renderer = item === menuItems[1] ? "cpu" : "gpu";
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.visualiser.enabled
        }

        SectionHeader {
            text: Tr.tr("Aparência")
        }

        SliderRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Arredondamento")
            configNode: root.targetConfig.background.visualiser
            propertyName: "rounding"
            value: root.targetConfig.background.visualiser.rounding / 10.0
            valueLabel: (value * 10.0).toFixed(1)
            onMoved: v => {
                root.targetConfig.background.visualiser.rounding = v * 10.0;
                root.targetConfig.save();
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Espaçamento")
            configNode: root.targetConfig.background.visualiser
            propertyName: "spacing"
            value: root.targetConfig.background.visualiser.spacing / 10.0
            valueLabel: (value * 10.0).toFixed(1)
            onMoved: v => {
                root.targetConfig.background.visualiser.spacing = v * 10.0;
                root.targetConfig.save();
            }
        }

        StepperRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Barras do visualizador")
            subtext: Tr.tr("Número de barras nos visualizadores de áudio")
            configNode: root.targetConfig.services
            propertyName: "visualiserBars"
            value: root.targetConfig.services.visualiserBars
            from: 10
            to: 120
            stepSize: 2
            onMoved: v => {
                root.targetConfig.services.visualiserBars = v;
                root.targetConfig.save();
            }
        }
    }
}
