import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services
import qs.i18n

// Cartão do celular do Elo: desenho do celular (hora/data, wallpaper), nome, modelo e chips
// de bateria/rota, com o papel de parede do celular desfocado no fundo.
// Usado na aba Elo do dashboard e na janela do Elo do painel de jogo.
StyledClippingRect {
    id: hero

    implicitHeight: phoneRow.implicitHeight + Tokens.padding.large * 2
    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainer

    // fundo: o papel de parede do celular, bem desfocado e coberto pela cor do tema
    Image {
        id: heroWall

        anchors.fill: parent
        visible: false
        source: Elo.wallpaper ? `file://${Elo.wallpaper}` : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 360
    }

    MultiEffect {
        anchors.fill: parent
        visible: heroWall.status === Image.Ready
        source: heroWall
        blurEnabled: true
        blur: 1
        blurMax: 64
        saturation: 0.15
    }

    Rectangle {
        anchors.fill: parent
        visible: heroWall.status === Image.Ready
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.45)
            }
            GradientStop {
                position: 0.55
                color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.82)
            }
        }
    }

    RowLayout {
        id: phoneRow

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.large

        // Desenho do celular como no app do Elo: moldura escura e tela em degradê
        // (cor primária → terciária); com a opção ligada, o papel de parede do celular
        Rectangle {
            implicitWidth: 66
            implicitHeight: 128
            radius: 17
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0; color: "#3a3f4a" }
                GradientStop { position: 1; color: "#15171c" }
            }
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)

            StyledClippingRect {
                id: screen

                readonly property bool on: Elo.connected
                readonly property bool showWall: ShellExtras.eloWallpaper && on && wall.status === Image.Ready

                anchors.fill: parent
                anchors.margins: 4
                radius: 13
                color: "#0b0c0e"

                Rectangle {
                    anchors.fill: parent
                    visible: screen.on && !screen.showWall
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop {
                            position: 0
                            color: Qt.rgba(Colours.palette.m3primary.r * 0.75, Colours.palette.m3primary.g * 0.75, Colours.palette.m3primary.b * 0.75, 1)
                        }
                        GradientStop {
                            position: 1
                            color: Qt.rgba(Colours.palette.m3tertiary.r * 0.55, Colours.palette.m3tertiary.g * 0.55, Colours.palette.m3tertiary.b * 0.55, 1)
                        }
                    }
                }

                Image {
                    id: wall

                    anchors.fill: parent
                    visible: screen.showWall
                    source: ShellExtras.eloWallpaper && Elo.wallpaper ? `file://${Elo.wallpaper}` : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 128
                }

                // câmera
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 5
                    width: 7
                    height: 7
                    radius: 4
                    color: "black"
                }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 18
                    opacity: screen.on ? 1 : 0.25

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(Time.date, "HH:mm")
                        color: screen.on ? "white" : "#555555"
                        font: Tokens.font.title.builders.medium.weight(Font.DemiBold).build()
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Time.date.toLocaleDateString(Tr.locale, "ddd, d")
                        color: screen.on ? Qt.rgba(1, 1, 1, 0.85) : "#555555"
                        font.pointSize: 6
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall

            StyledText {
                Layout.fillWidth: true
                text: {
                    if (!Elo.running)
                        return Tr.tr("Elo fechado");
                    return Elo.connected ? Elo.name : Tr.tr("Nenhum celular conectado");
                }
                font: Tokens.font.title.large
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: {
                    if (!Elo.running)
                        return Tr.tr("Abra o Elo para ver o celular aqui");
                    if (!Elo.connected)
                        return Tr.tr("Abra o Elo no celular para conectar");
                    return Elo.mirroring ? Tr.tr("%1 · tela aberta").arg(Elo.model) : Elo.model;
                }
                font: Tokens.font.body.medium
                color: Colours.palette.m3onSurfaceVariant
                elide: Text.ElideRight
            }

            // Bateria, rota da conexão e tela aberta
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                visible: Elo.connected
                spacing: Tokens.spacing.small

                HeroChip {
                    visible: ShellExtras.eloBattery && Elo.battery !== null
                    icon: {
                        if (Elo.charging)
                            return "battery_charging_full";
                        const b = Elo.battery ?? 0;
                        if (b >= 95)
                            return "battery_full";
                        return `battery_${Math.max(0, Math.min(6, Math.floor(b / 100 * 7)))}_bar`;
                    }
                    iconColour: (Elo.battery ?? 100) <= 15 && !Elo.charging ? Colours.palette.m3error : Colours.palette.m3primary
                    text: Elo.charging ? Tr.tr("%1% · carregando").arg(Elo.battery) : `${Elo.battery}%`
                }

                HeroChip {
                    visible: Elo.route !== ""
                    icon: Elo.route === "Tailscale" ? "vpn_lock" : "wifi"
                    text: Elo.route === "Tailscale" ? "Tailscale" : Tr.tr("Rede local")
                }

                HeroChip {
                    visible: Elo.mirroring
                    icon: "cast_connected"
                    text: Tr.tr("Tela aberta")
                }
            }
        }
    }

    component HeroChip: StyledRect {
        id: chip

        property string icon
        property string text
        property color iconColour: Colours.palette.m3primary

        implicitWidth: chipRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 30
        radius: Tokens.rounding.full
        color: Colours.tPalette.m3surfaceContainerHigh

        Row {
            id: chipRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.icon
                color: chip.iconColour
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.text
                font: Tokens.font.label.large
            }
        }
    }
}
