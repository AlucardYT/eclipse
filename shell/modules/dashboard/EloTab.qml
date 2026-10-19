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
    // Pareamento tem prioridade; depois Elo fechado, nenhum celular e o celular conectado
    readonly property string view: Elo.pairing.length > 0 ? "pairing" : !Elo.running ? "closed" : !Elo.connected ? "empty" : "device"
    readonly property var pairReq: Elo.pairing.length > 0 ? Elo.pairing[0] : null
    readonly property var knownDevices: (Elo.devices ?? []).slice().sort((a, b) => b.last_seen - a.last_seen)

    function seen(sec: real): string {
        if (!sec)
            return "";
        const r = relTime(sec * 1000);
        return /^\d\d:\d\d$/.test(r) ? Tr.tr("visto às %1").arg(r) : Tr.tr("visto %1").arg(r);
    }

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
    implicitHeight: {
        if (view === "pairing")
            return pairView.implicitHeight;
        if (view === "empty" || view === "closed")
            return emptyView.implicitHeight;
        return layout.implicitHeight;
    }

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.medium
        visible: root.view === "device"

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

    // ---------- sem celular / Elo fechado ----------
    ColumnLayout {
        id: emptyView

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.medium
        visible: root.view === "empty" || root.view === "closed"

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: emptyRow.implicitHeight + Tokens.padding.extraLarge * 2
            radius: Tokens.rounding.large
            color: Colours.tPalette.m3surfaceContainer

            RowLayout {
                id: emptyRow

                anchors.fill: parent
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.extraLarge

                // Celular apagado com ondas procurando o PC
                Item {
                    implicitWidth: 120
                    implicitHeight: 150

                    Repeater {
                        model: root.view === "empty" ? 3 : 0

                        delegate: Rectangle {
                            id: wave

                            required property int index

                            anchors.centerIn: parent
                            width: 70
                            height: 70
                            radius: width / 2
                            color: "transparent"
                            border.width: 2
                            border.color: Colours.palette.m3primary
                            opacity: 0

                            SequentialAnimation on scale {
                                running: emptyView.visible
                                loops: Animation.Infinite
                                PauseAnimation {
                                    duration: wave.index * 700
                                }
                                NumberAnimation {
                                    from: 0.6
                                    to: 2.1
                                    duration: 2100
                                    easing.type: Easing.OutCubic
                                }
                                PauseAnimation {
                                    duration: (2 - wave.index) * 700
                                }
                            }

                            SequentialAnimation on opacity {
                                running: emptyView.visible
                                loops: Animation.Infinite
                                PauseAnimation {
                                    duration: wave.index * 700
                                }
                                NumberAnimation {
                                    from: 0.7
                                    to: 0
                                    duration: 2100
                                    easing.type: Easing.OutCubic
                                }
                                PauseAnimation {
                                    duration: (2 - wave.index) * 700
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 62
                        height: 118
                        radius: 16
                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: "#3a3f4a"
                            }
                            GradientStop {
                                position: 1
                                color: "#15171c"
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 4
                            radius: 12
                            color: "#0b0c0e"

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: root.view === "closed" ? "power_settings_new" : "wifi_find"
                                color: Qt.alpha(Colours.palette.m3primary, 0.8)
                                fontStyle: Tokens.font.icon.large
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    StyledText {
                        Layout.fillWidth: true
                        text: root.view === "closed" ? Tr.tr("Elo fechado") : Tr.tr("Nenhum celular conectado")
                        font: Tokens.font.title.large
                        wrapMode: Text.Wrap
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: root.view === "closed" ? Tr.tr("Inicie o Elo para receber notificações, enviar arquivos e ver a tela do celular por aqui.") : Tr.tr("Abra o Elo no celular: ele acha este PC sozinho na mesma rede Wi-Fi ou pelo Tailscale.")
                        font: Tokens.font.body.medium
                        color: Colours.palette.m3onSurfaceVariant
                        wrapMode: Text.Wrap
                    }

                    // Passos
                    ColumnLayout {
                        Layout.topMargin: Tokens.spacing.small
                        visible: root.view === "empty"
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: [Tr.tr("Abra o app Elo no celular"), Tr.tr("Fique na mesma rede do PC (ou no Tailscale)"), Tr.tr("Na primeira vez, confirme o código de pareamento aqui")]

                            delegate: RowLayout {
                                id: step

                                required property string modelData
                                required property int index

                                spacing: Tokens.spacing.medium

                                StyledRect {
                                    implicitWidth: 24
                                    implicitHeight: 24
                                    radius: Tokens.rounding.full
                                    color: Colours.palette.m3primaryContainer

                                    StyledText {
                                        anchors.centerIn: parent
                                        text: step.index + 1
                                        font: Tokens.font.label.large
                                        color: Colours.palette.m3onPrimaryContainer
                                    }
                                }

                                StyledText {
                                    text: step.modelData
                                    font: Tokens.font.body.medium
                                }
                            }
                        }
                    }

                    // Endereço do PC
                    Flow {
                        Layout.fillWidth: true
                        Layout.topMargin: Tokens.spacing.small
                        visible: root.view === "empty" && !!Elo.server
                        spacing: Tokens.spacing.small

                        InfoChip {
                            icon: "computer"
                            text: Elo.server?.name ?? ""
                        }

                        Repeater {
                            model: (Elo.server?.ips ?? []).slice(0, 2)

                            delegate: InfoChip {
                                required property var modelData

                                icon: modelData.tailscale ? "vpn_lock" : "lan"
                                text: `${modelData.ip ?? modelData}:${Elo.server?.port ?? ""}`
                            }
                        }
                    }
                }
            }
        }

        // Celulares já pareados
        StyledText {
            Layout.topMargin: Tokens.spacing.small
            visible: root.view === "empty" && root.knownDevices.length > 0
            text: Tr.tr("Celulares pareados")
            font: Tokens.font.title.small
        }

        Repeater {
            model: root.view === "empty" ? root.knownDevices.slice(0, 3) : []

            delegate: StyledRect {
                id: known

                required property var modelData

                Layout.fillWidth: true
                implicitHeight: 56
                radius: Tokens.rounding.medium
                color: Colours.tPalette.m3surfaceContainer

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.large
                    anchors.rightMargin: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "smartphone"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.large
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: known.modelData.model ? `${known.modelData.name} · ${known.modelData.model}` : known.modelData.name
                        font: Tokens.font.body.builders.medium.weight(Font.DemiBold).build()
                        elide: Text.ElideRight
                    }

                    StyledText {
                        text: root.seen(known.modelData.last_seen)
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            ActionCard {
                visible: root.view === "closed"
                icon: "play_arrow"
                text: Tr.tr("Iniciar o Elo")
                onClicked: Elo.start()
            }

            ActionCard {
                icon: "open_in_new"
                text: Tr.tr("Abrir o Elo")
                onClicked: Elo.open()
            }
        }
    }

    // ---------- pareamento ----------
    ColumnLayout {
        id: pairView

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.medium
        visible: root.view === "pairing"

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: pairCol.implicitHeight + Tokens.padding.extraLarge * 2
            radius: Tokens.rounding.large
            color: Colours.tPalette.m3surfaceContainer

            ColumnLayout {
                id: pairCol

                anchors.fill: parent
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.medium

                StyledRect {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 64
                    implicitHeight: 64
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3primaryContainer

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "phonelink_lock"
                        color: Colours.palette.m3onPrimaryContainer
                        fontStyle: Tokens.font.icon.builders.extraLarge.build()
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Tr.tr("%1 quer se conectar").arg(root.pairReq?.name ?? "")
                    font: Tokens.font.title.large
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    visible: text !== ""
                    text: root.pairReq?.model ?? ""
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    text: Tr.tr("Confira se o código é o mesmo que aparece no celular")
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3onSurfaceVariant
                }

                // Código de 6 dígitos, em dois grupos de 3
                Row {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: String(root.pairReq?.code ?? "").slice(0, 3).split("")
                        delegate: digit
                    }

                    Item {
                        width: Tokens.spacing.large
                        height: 1
                    }

                    Repeater {
                        model: String(root.pairReq?.code ?? "").slice(3).split("")
                        delegate: digit
                    }
                }

                Component {
                    id: digit

                    StyledRect {
                        id: digitBox

                        required property string modelData

                        implicitWidth: 52
                        implicitHeight: 64
                        radius: Tokens.rounding.medium
                        color: Colours.palette.m3secondaryContainer

                        StyledText {
                            anchors.centerIn: parent
                            text: digitBox.modelData
                            font: Tokens.font.headline.builders.large.weight(Font.DemiBold).build()
                            color: Colours.palette.m3onSecondaryContainer
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.medium
                    spacing: Tokens.spacing.medium

                    IconTextButton {
                        type: ButtonBase.Tonal
                        icon: "close"
                        text: Tr.tr("Recusar")
                        horizontalPadding: Tokens.padding.extraLarge
                        verticalPadding: Tokens.padding.medium
                        onClicked: Elo.rejectPairing(root.pairReq.id)
                    }

                    IconTextButton {
                        icon: "check"
                        text: Tr.tr("Aceitar")
                        horizontalPadding: Tokens.padding.extraLarge
                        verticalPadding: Tokens.padding.medium
                        onClicked: Elo.acceptPairing(root.pairReq.id)
                    }
                }
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            visible: Elo.pairing.length > 1
            text: Tr.tr("+%1 pedido(s) esperando").arg(Elo.pairing.length - 1)
            font: Tokens.font.label.medium
            color: Colours.palette.m3onSurfaceVariant
        }
    }

    component InfoChip: StyledRect {
        id: chip

        property string icon
        property string text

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
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.text
                font: Tokens.font.label.large
            }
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
