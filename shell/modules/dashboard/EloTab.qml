pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.components.images
import qs.services
import qs.i18n

// Aba do Elo: celular conectado, bateria, notificações e atalhos (enviar arquivo,
// espelhar a tela, abrir o app). Os dados vêm do serviço Elo (state.json do app).
Item {
    id: root

    readonly property var shownNotifs: Elo.notifs.slice(0, Math.max(1, ShellExtras.eloMaxNotifs))

    function relTime(ms: real): string {
        const d = (Date.now() - ms) / 1000;
        if (d < 60)
            return Tr.tr("agora");
        if (d < 3600)
            return Tr.tr("há %1 min").arg(Math.floor(d / 60));
        const dt = new Date(ms);
        if (dt.toDateString() === new Date().toDateString())
            return dt.toLocaleTimeString(Tr.locale, "HH:mm");
        return dt.toLocaleDateString(Tr.locale, Tr.trCtx("d MMM", "date format"));
    }

    implicitWidth: 720
    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.medium

        // ---------- celular ----------
        StyledRect {
            Layout.fillWidth: true
            implicitHeight: phoneRow.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.large
            color: Colours.tPalette.m3surfaceContainer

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

                    // Bateria
                    RowLayout {
                        Layout.topMargin: Tokens.spacing.small
                        visible: ShellExtras.eloBattery && Elo.connected && Elo.battery !== null
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: {
                                if (Elo.charging)
                                    return "battery_charging_full";
                                const b = Elo.battery ?? 0;
                                if (b >= 95)
                                    return "battery_full";
                                return `battery_${Math.max(0, Math.min(6, Math.floor(b / 100 * 7)))}_bar`;
                            }
                            color: (Elo.battery ?? 100) <= 15 && !Elo.charging ? Colours.palette.m3error : Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.large
                        }

                        StyledRect {
                            implicitWidth: 140
                            implicitHeight: 8
                            radius: Tokens.rounding.full
                            color: Colours.tPalette.m3surfaceContainerHighest

                            StyledRect {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: parent.width * Math.max(0, Math.min(1, (Elo.battery ?? 0) / 100))
                                radius: Tokens.rounding.full
                                color: (Elo.battery ?? 100) <= 15 && !Elo.charging ? Colours.palette.m3error : Colours.palette.m3primary

                                Behavior on width {
                                    Anim {}
                                }
                            }
                        }

                        StyledText {
                            text: Elo.charging ? Tr.tr("%1% · carregando").arg(Elo.battery) : `${Elo.battery}%`
                            font: Tokens.font.body.builders.medium.weight(Font.DemiBold).build()
                        }
                    }
                }
            }
        }

        // ---------- atalhos ----------
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium
            visible: ShellExtras.eloShareButton || ShellExtras.eloMirrorButton || ShellExtras.eloOpenButton || !Elo.running

            ActionCard {
                visible: !Elo.running
                icon: "play_arrow"
                text: Tr.tr("Iniciar o Elo")
                onClicked: Elo.start()
            }

            ActionCard {
                visible: Elo.running && ShellExtras.eloShareButton
                enabled: Elo.connected
                icon: "upload_file"
                text: Tr.tr("Enviar arquivo")
                onClicked: Elo.pickFiles()
            }

            ActionCard {
                visible: Elo.running && ShellExtras.eloMirrorButton
                enabled: Elo.connected
                icon: Elo.mirroring ? "cast_connected" : "cast"
                text: Elo.mirroring ? Tr.tr("Tela aberta") : Tr.tr("Transmitir tela")
                onClicked: Elo.mirror()
            }

            ActionCard {
                visible: ShellExtras.eloOpenButton
                icon: "open_in_new"
                text: Tr.tr("Abrir o Elo")
                onClicked: Elo.open()
            }
        }

        // ---------- notificações ----------
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: ShellExtras.eloNotifs && Elo.connected

            StyledText {
                Layout.fillWidth: true
                text: Elo.notifs.length > 0 ? Tr.tr("Notificações (%1)").arg(Elo.notifs.length) : Tr.tr("Notificações")
                font: Tokens.font.title.small
            }

            IconTextButton {
                visible: Elo.notifs.length > 0
                type: ButtonBase.Text
                icon: "clear_all"
                text: Tr.tr("Limpar")
                onClicked: Elo.dismissAll()
            }
        }

        StyledRect {
            Layout.fillWidth: true
            visible: ShellExtras.eloNotifs && Elo.connected && Elo.notifs.length === 0
            implicitHeight: 64
            radius: Tokens.rounding.medium
            color: Colours.tPalette.m3surfaceContainer

            Row {
                anchors.centerIn: parent
                spacing: Tokens.spacing.small

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "notifications_off"
                    color: Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Tr.tr("Nenhuma notificação")
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }

        Repeater {
            model: ShellExtras.eloNotifs && Elo.connected ? root.shownNotifs : []

            delegate: StyledRect {
                id: notif

                required property var modelData

                Layout.fillWidth: true
                implicitHeight: notifRow.implicitHeight + Tokens.padding.medium * 2
                radius: Tokens.rounding.medium
                color: Colours.tPalette.m3surfaceContainer

                RowLayout {
                    id: notifRow

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    StyledClippingRect {
                        Layout.alignment: Qt.AlignTop
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3secondaryContainer

                        MaterialIcon {
                            anchors.centerIn: parent
                            visible: appIcon.status !== Image.Ready
                            text: "notifications"
                            color: Colours.palette.m3onSecondaryContainer
                        }

                        Image {
                            id: appIcon

                            anchors.fill: parent
                            anchors.margins: 6
                            source: notif.modelData.icon ? `file://${notif.modelData.icon}` : ""
                            asynchronous: true
                            sourceSize.width: 48
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: `${notif.modelData.app} · ${root.relTime(notif.modelData.time)}`
                            font: Tokens.font.label.medium
                            color: Colours.palette.m3onSurfaceVariant
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: notif.modelData.title
                            font: Tokens.font.body.builders.medium.weight(Font.DemiBold).build()
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: notif.modelData.text
                            font: Tokens.font.body.small
                            color: Colours.palette.m3onSurfaceVariant
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            wrapMode: Text.Wrap
                        }
                    }

                    IconButton {
                        Layout.alignment: Qt.AlignTop
                        icon: "close"
                        type: ButtonBase.Text
                        onClicked: Elo.dismiss(notif.modelData.key)
                    }
                }
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            visible: ShellExtras.eloNotifs && Elo.connected && Elo.notifs.length > root.shownNotifs.length
            text: Tr.tr("+%1 no Elo").arg(Elo.notifs.length - root.shownNotifs.length)
            font: Tokens.font.label.medium
            color: Colours.palette.m3onSurfaceVariant
        }
    }

    component ActionCard: StyledRect {
        id: card

        property string icon
        property string text
        property bool enabled: true

        signal clicked

        Layout.fillWidth: true
        implicitHeight: 76
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainer
        opacity: enabled ? 1 : 0.45

        StateLayer {
            radius: card.radius
            disabled: !card.enabled
            onClicked: card.clicked()
        }

        Column {
            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: card.icon
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.large
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: card.text
                font: Tokens.font.label.large
            }
        }
    }
}
