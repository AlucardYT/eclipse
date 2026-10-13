pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common

PageBase {
    id: root

    title: qsTr("Spotify")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: qsTr("Configuração")
        }

        ToggleRow {
            first: true
            text: qsTr("Plano de fundo")
            subtext: qsTr("Desenhar um fundo sólido atrás do widget do Spotify")
            configNode: root.targetConfig.bar.spotify
            propertyName: "background"
            checked: root.targetConfig.bar.spotify.background
            onToggled: {
                root.targetConfig.bar.spotify.background = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Mostrar visualizador")
            subtext: qsTr("Mostrar barras animadas do visualizador de frequência")
            configNode: root.targetConfig.bar.spotify
            propertyName: "showVisualiser"
            checked: root.targetConfig.bar.spotify.showVisualiser
            onToggled: {
                root.targetConfig.bar.spotify.showVisualiser = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: qsTr("Tamanho máximo do título")
            subtext: qsTr("Limite de caracteres do título da música")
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
            text: qsTr("Direção do texto invertida")
            subtext: qsTr("Girar o texto no sentido oposto quando a barra estiver na vertical")
            configNode: root.targetConfig.bar.spotify
            propertyName: "inverted"
            checked: root.targetConfig.bar.spotify.inverted
            onToggled: {
                root.targetConfig.bar.spotify.inverted = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Esconder automaticamente")
            subtext: qsTr("Esconder o widget quando não houver mídia tocando")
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
            text: qsTr("Controle de volume horizontal")
            subtext: qsTr("Colocar um controle de volume horizontal abaixo dos controles de reprodução")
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
