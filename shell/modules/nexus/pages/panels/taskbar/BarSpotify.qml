pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Spotify")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Configuração")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Plano de fundo")
            subtext: Tr.tr("Desenhar um fundo sólido atrás do widget do Spotify")
            configNode: root.targetConfig.bar.spotify
            propertyName: "background"
            checked: root.targetConfig.bar.spotify.background
            onToggled: {
                root.targetConfig.bar.spotify.background = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mostrar visualizador")
            subtext: Tr.tr("Mostrar barras animadas do visualizador de frequência")
            configNode: root.targetConfig.bar.spotify
            propertyName: "showVisualiser"
            checked: root.targetConfig.bar.spotify.showVisualiser
            onToggled: {
                root.targetConfig.bar.spotify.showVisualiser = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: Tr.tr("Tamanho máximo do título")
            subtext: Tr.tr("Limite de caracteres do título da música")
            configNode: root.targetConfig.bar.spotify
            propertyName: "maxTitleLength"
            value: root.targetConfig.bar.spotify.maxTitleLength
            from: 5
            to: 100
            stepSize: 1
            onMoved: v => {
                root.targetConfig.bar.spotify.maxTitleLength = v;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Direção do texto invertida")
            subtext: Tr.tr("Girar o texto no sentido oposto quando a barra estiver na vertical")
            configNode: root.targetConfig.bar.spotify
            propertyName: "inverted"
            checked: root.targetConfig.bar.spotify.inverted
            onToggled: {
                root.targetConfig.bar.spotify.inverted = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Esconder automaticamente")
            subtext: Tr.tr("Esconder o widget quando não houver mídia tocando")
            configNode: root.targetConfig.bar.spotify
            propertyName: "autoHide"
            checked: root.targetConfig.bar.spotify.autoHide
            onToggled: {
                root.targetConfig.bar.spotify.autoHide = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Controle de volume horizontal")
            subtext: Tr.tr("Colocar um controle de volume horizontal abaixo dos controles de reprodução")
            configNode: root.targetConfig.bar.spotify
            propertyName: "horizontalVolume"
            checked: root.targetConfig.bar.spotify.horizontalVolume
            onToggled: {
                root.targetConfig.bar.spotify.horizontalVolume = checked;
                root.targetConfig.save();
            }
        }
    }
}
