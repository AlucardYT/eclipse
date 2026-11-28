import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.widgets
import qs.services
import qs.i18n

// Celular do Elo: o cartão da aba Elo (clique abre o app) e, embaixo, os botões de
// tela, câmera, microfone e arquivo, acesos quando estão transmitindo.
Cartao {
    id: root

    implicitWidth: 460
    implicitHeight: coluna.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.large + Tokens.padding.medium

    ColumnLayout {
        id: coluna

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.medium
        spacing: Tokens.spacing.medium

        EloHero {
            id: hero

            Layout.fillWidth: true

            StateLayer {
                radius: hero.radius
                color: Colours.palette.m3onSurface
                onClicked: Elo.openApp()
            }

            // "ao vivo" no canto quando algo está saindo do celular
            StyledRect {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Tokens.padding.medium
                visible: Elo.mirroring || Elo.cameraOn || Elo.micOn
                implicitWidth: aoVivo.implicitWidth + Tokens.padding.medium * 2
                implicitHeight: aoVivo.implicitHeight + Tokens.padding.small
                radius: Tokens.rounding.full
                color: Colours.palette.m3error

                Row {
                    id: aoVivo

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.extraSmall

                    StyledRect {
                        id: pontoVivo

                        anchors.verticalCenter: parent.verticalCenter
                        width: 8
                        height: 8
                        radius: 4
                        color: Colours.palette.m3onError

                        SequentialAnimation on opacity {
                            running: pontoVivo.visible && !root.paused
                            loops: Animation.Infinite

                            NumberAnimation {
                                to: 0.3
                                duration: 700
                            }

                            NumberAnimation {
                                to: 1
                                duration: 700
                            }
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Tr.tr("Ao vivo")
                        color: Colours.palette.m3onError
                        font: Tokens.font.label.medium
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            Botao {
                icone: Elo.mirroring ? "cast_connected" : "cast"
                rotulo: Tr.tr("Tela")
                ligado: Elo.mirroring
                onClicado: Elo.mirroring ? Elo.mirrorStop() : Elo.mirror()
            }

            Botao {
                icone: Elo.cameraOn ? "videocam" : "videocam_off"
                rotulo: Elo.cameraStarting ? "…" : Tr.tr("Câmera")
                ligado: Elo.cameraOn || Elo.cameraStarting
                apagado: !Elo.connected && !Elo.cameraOn
                onClicado: Elo.setCamera(!(Elo.cameraOn || Elo.cameraStarting))
            }

            Botao {
                icone: Elo.micOn ? "mic" : "mic_off"
                rotulo: Elo.micStarting ? "…" : Tr.tr("Mic")
                ligado: Elo.micOn || Elo.micStarting
                apagado: !Elo.connected && !Elo.micOn
                onClicado: Elo.setMic(!(Elo.micOn || Elo.micStarting))
            }

            Botao {
                icone: "upload_file"
                rotulo: Elo.transfers.length > 0 ? `${Math.round((Elo.transfers[0].frac ?? 0) * 100)}%` : Tr.tr("Arquivo")
                ligado: Elo.transfers.some(t => t.state === "running")
                onClicado: Elo.pickFiles()
            }
        }
    }

    component Botao: StyledRect {
        id: botao

        property string icone
        property string rotulo
        property bool ligado
        property bool apagado: !Elo.connected
        signal clicado

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        // nunca menor que o ícone + texto (antes "Câmera"/"Arquivo" vazavam da pílula)
        Layout.minimumWidth: linha.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: linha.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: ligado ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHigh
        opacity: apagado ? 0.5 : 1

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            radius: botao.radius
            disabled: botao.apagado
            color: botao.ligado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            onClicked: botao.clicado()
        }

        Row {
            id: linha

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: botao.icone
                fill: botao.ligado ? 1 : 0
                color: botao.ligado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: botao.rotulo
                color: botao.ligado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                font: Tokens.font.label.medium
            }
        }
    }
}
