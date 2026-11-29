pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.dashboard as Dash

// Janela do Elo (app novo, em QML no próprio shell). À esquerda o celular (mesma aba Elo do
// dashboard: cartão, mídia, transferências, notificações, pareamento); à direita os controles
// (tela, câmera, microfone, tocar, enviar arquivo/cópia, wallpaper, parear).
FloatingWindow {
    id: win

    signal fechar

    title: "Elo"
    color: Colours.tPalette.m3surface
    surfaceFormat.opaque: false
    implicitWidth: 1080
    implicitHeight: 720
    minimumSize.width: 900
    minimumSize.height: 560

    contentItem.Config.screen: screen?.name ?? ""
    contentItem.Tokens.screen: screen?.name ?? ""

    onVisibleChanged: if (!visible)
        fechar()

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.fechar()
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.extraLarge

        // ================= celular =================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tokens.spacing.large

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                MaterialIcon {
                    text: "phonelink"
                    color: Colours.palette.m3primary
                    fontStyle: Tokens.font.icon.large
                }

                StyledText {
                    text: "Elo"
                    font: Tokens.font.headline.small
                }

                StyledRect {
                    implicitWidth: estadoRow.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: estadoRow.implicitHeight + Tokens.padding.small
                    radius: Tokens.rounding.full
                    color: Elo.connected ? Colours.palette.m3primaryContainer : Colours.tPalette.m3surfaceContainerHigh

                    Row {
                        id: estadoRow

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.extraSmall

                        StyledRect {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 8
                            height: 8
                            radius: 4
                            color: Elo.connected ? Colours.palette.m3primary : Elo.running ? Colours.palette.m3tertiary : Colours.palette.m3outline
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Elo.connected ? Tr.tr("Connected") : Elo.running ? Tr.tr("Waiting for phone") : Tr.tr("Elo is off")
                            color: Elo.connected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.medium
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    visible: !Elo.running
                    type: IconButton.Text
                    icon: "play_arrow"
                    onClicked: Elo.start()
                }
            }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentHeight: aba.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Dash.EloTab {
                    id: aba

                    width: parent.width
                }
            }
        }

        // ================= controles =================
        ColumnLayout {
            Layout.preferredWidth: 340
            Layout.maximumWidth: 340
            Layout.fillHeight: true
            spacing: Tokens.spacing.large

            StyledText {
                Layout.topMargin: Tokens.padding.small
                text: Tr.tr("Controls")
                font: Tokens.font.title.medium
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Tokens.spacing.small
                rowSpacing: Tokens.spacing.small

                Bloco {
                    icone: Elo.mirroring ? "cast_connected" : "cast"
                    titulo: Tr.tr("Display")
                    subtitulo: Elo.mirroring ? Tr.tr("Mirroring") : Tr.tr("Mirror")
                    ligado: Elo.mirroring
                    apagado: !Elo.connected
                    onClicado: Elo.mirroring ? Elo.mirrorStop() : Elo.mirror()
                }

                Bloco {
                    icone: Elo.cameraOn ? "videocam" : "videocam_off"
                    titulo: Tr.tr("Camera")
                    subtitulo: Elo.camera?.error ? Elo.camera.error : Elo.cameraStarting ? Tr.tr("Starting…") : Elo.cameraOn ? Tr.tr("Webcam on") : Tr.tr("Off")
                    ligado: Elo.cameraOn || Elo.cameraStarting
                    apagado: !Elo.connected && !Elo.cameraOn
                    onClicado: Elo.setCamera(!(Elo.cameraOn || Elo.cameraStarting))
                }

                Bloco {
                    icone: Elo.micOn ? "mic" : "mic_off"
                    titulo: Tr.tr("Microphone")
                    subtitulo: Elo.mic?.error ? Elo.mic.error : Elo.micStarting ? Tr.tr("Starting…") : Elo.micOn ? Tr.tr("From phone") : Tr.tr("Off")
                    ligado: Elo.micOn || Elo.micStarting
                    apagado: !Elo.connected && !Elo.micOn
                    onClicado: Elo.setMic(!(Elo.micOn || Elo.micStarting))
                }

                Bloco {
                    icone: "ring_volume"
                    titulo: Tr.tr("Ring")
                    subtitulo: Tr.tr("Find phone")
                    apagado: !Elo.connected
                    onClicado: Elo.ring()
                }

                Bloco {
                    icone: "upload_file"
                    titulo: Tr.tr("File")
                    subtitulo: Tr.tr("Send to phone")
                    apagado: !Elo.connected
                    onClicado: Elo.pickFiles()
                }

                Bloco {
                    icone: "content_paste_go"
                    titulo: Tr.tr("Clipboard")
                    subtitulo: Tr.tr("Send clipboard")
                    apagado: !Elo.connected
                    onClicado: Elo.sendClip()
                }

                Bloco {
                    icone: "wallpaper"
                    titulo: Tr.tr("Wallpaper")
                    subtitulo: Tr.tr("Set as phone wallpaper")
                    apagado: !Elo.connected
                    onClicado: Elo.wallToPhone()
                }

                Bloco {
                    icone: "qr_code_2"
                    titulo: Tr.tr("Pair")
                    subtitulo: Tr.tr("New phone")
                    apagado: !Elo.running
                    onClicado: Elo.open()
                }
            }

            // ---------- webcam: lado e formato ----------
            Surface {
                Layout.fillWidth: true
                implicitHeight: camCol.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large

                ColumnLayout {
                    id: camCol

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.small

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: "photo_camera"
                            color: Colours.palette.m3primary
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: Tr.tr("Webcam")
                            font: Tokens.font.label.large
                        }

                        StyledText {
                            text: `${Elo.camera?.res ?? ""} · ${Elo.camera?.fps ?? ""} fps`
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: [
                                { id: "front", nome: Tr.tr("Front"), icone: "face" },
                                { id: "back", nome: Tr.tr("Rear"), icone: "landscape" }
                            ]

                            StyledRect {
                                id: lado

                                required property var modelData
                                readonly property bool sel: (Elo.camera?.facing ?? "front") === modelData.id

                                Layout.fillWidth: true
                                implicitHeight: 40
                                radius: Tokens.rounding.full
                                color: sel ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHigh

                                StateLayer {
                                    radius: lado.radius
                                    color: Colours.palette.m3onSurface
                                    onClicked: Elo.cameraFacing(lado.modelData.id)
                                }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: Tokens.spacing.extraSmall

                                    MaterialIcon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: lado.modelData.icone
                                        fill: lado.sel ? 1 : 0
                                        color: lado.sel ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                    }

                                    StyledText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: lado.modelData.nome
                                        color: lado.sel ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                        font: Tokens.font.label.large
                                    }
                                }
                            }
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Shows up in apps as %1").arg(Elo.camera?.device ?? "/dev/video42")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            // ---------- rodapé: o app antigo (GTK) ----------
            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Item {
                    Layout.fillWidth: true
                }

                IconTextButton {
                    type: IconTextButton.Text
                    icon: "open_in_new"
                    text: Tr.tr("Classic Elo")
                    onClicked: Elo.open()
                }
            }
        }
    }

    component Bloco: StyledRect {
        id: bloco

        property string icone
        property string titulo
        property string subtitulo
        property bool ligado
        property bool apagado
        signal clicado

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: linha.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.large
        color: ligado ? Colours.palette.m3secondary : Colours.tPalette.m3surfaceContainerHigh
        opacity: apagado ? 0.5 : 1

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            radius: bloco.radius
            disabled: bloco.apagado
            color: bloco.ligado ? Colours.palette.m3onSecondary : Colours.palette.m3onSurface
            onClicked: bloco.clicado()
        }

        RowLayout {
            id: linha

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Tokens.padding.large
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: bloco.icone
                fill: bloco.ligado ? 1 : 0
                color: bloco.ligado ? Colours.palette.m3onSecondary : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.titulo
                    color: bloco.ligado ? Colours.palette.m3onSecondary : Colours.palette.m3onSurface
                    font: Tokens.font.label.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.subtitulo
                    color: bloco.ligado ? Qt.alpha(Colours.palette.m3onSecondary, 0.75) : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }
        }
    }
}
