pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.misc
import qs.services
import qs.i18n

// Blocos da gaveta de baixo, em páginas que se arrastam pro lado:
//  1. gravação, manter acordado, EasyEffects, modo jogo
//  2. Elo: app novo, tela do celular, câmera e microfone do celular
//  3. Clicker
// Clique liga/desliga; botão direito abre a configuração de cada um.
Surface {
    id: root

    required property ScreenState screenState

    readonly property int paginas: 3
    readonly property int pagina: Math.max(0, Math.min(ShellExtras.utilitiesPagina, paginas - 1))
    readonly property real alturaPagina: [pg1.implicitHeight, pg2.implicitHeight, pg3.implicitHeight][pagina]
    readonly property real nonAnimHeight: alturaPagina + pontos.height + Tokens.spacing.medium + Tokens.padding.large * 2

    implicitHeight: nonAnimHeight
    radius: Tokens.rounding.large

    function nexus(pagina: int, sub: int): void {
        root.screenState.utilities = false;
        root.screenState.sidebar = false;
        Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "openPage", String(pagina), String(sub)]);
    }

    function irPara(i: int): void {
        ShellExtras.utilitiesPagina = Math.max(0, Math.min(i, root.paginas - 1));
    }

    function abrirElo(): void {
        root.screenState.utilities = false;
        root.screenState.sidebar = false;
        Elo.openApp();
    }

    Ref {
        service: EasyEffects
    }

    Component.onCompleted: EasyEffects.refresh()

    // ---------- páginas (arrastar pro lado ou rolar) ----------
    Flickable {
        id: trilho

        readonly property real passo: width + Tokens.spacing.large

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        height: root.alturaPagina
        clip: true
        contentWidth: linhaPaginas.width
        contentHeight: linhaPaginas.height
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.DragOverBounds
        contentX: root.pagina * passo

        Behavior on height {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on contentX {
            enabled: !trilho.dragging
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        onDragEnded: {
            const d = contentX - root.pagina * passo;
            if (d > width / 8)
                root.irPara(root.pagina + 1);
            else if (d < -width / 8)
                root.irPara(root.pagina - 1);
            contentX = Qt.binding(() => root.pagina * trilho.passo);
        }

        // roda do mouse (vertical ou horizontal) troca de página
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: ev => {
                const d = Math.abs(ev.angleDelta.x) > Math.abs(ev.angleDelta.y) ? -ev.angleDelta.x : -ev.angleDelta.y;
                if (Math.abs(d) < 60)
                    return;
                root.irPara(root.pagina + (d > 0 ? 1 : -1));
            }
        }

        Row {
            id: linhaPaginas

            spacing: Tokens.spacing.large

            // 1 · sistema
            GridLayout {
                id: pg1

                width: trilho.width
                columns: 2
                columnSpacing: Tokens.spacing.small
                rowSpacing: Tokens.spacing.small

                Bloco {
                    icone: Recorder.running ? (Recorder.paused ? "pause_circle" : "stop_circle") : "radio_button_checked"
                    titulo: Recorder.running ? Tr.tr("Gravando") : Tr.tr("Gravação")
                    subtitulo: Recorder.running ? `${Math.floor(Math.floor(Recorder.elapsed) / 60)}:${String(Math.floor(Recorder.elapsed) % 60).padStart(2, "0")}` : Tr.tr("Gravar a tela")
                    ligado: Recorder.running
                    corLigado: Colours.palette.m3error
                    corTextoLigado: Colours.palette.m3onError
                    onClicado: Recorder.running ? Recorder.stop() : Recorder.start()
                    onDireito: root.nexus(5, 0) // Áudio › Gravação de tela
                }

                Bloco {
                    icone: "coffee"
                    titulo: Tr.tr("Acordado")
                    subtitulo: IdleInhibitor.enabled ? Tr.tr("desde %1").arg(Qt.formatTime(IdleInhibitor.enabledSince, "hh:mm")) : Tr.tr("Desligado")
                    ligado: IdleInhibitor.enabled
                    onClicado: IdleInhibitor.enabled = !IdleInhibitor.enabled
                    onDireito: root.nexus(10, 0) // Serviços
                }

                Bloco {
                    icone: "graphic_eq"
                    titulo: "EasyEffects"
                    subtitulo: !EasyEffects.running ? Tr.tr("Desligado") : EasyEffects.bypass ? Tr.tr("Ignorado") : (EasyEffects.activePreset || Tr.tr("Ligado"))
                    ligado: EasyEffects.running && !EasyEffects.bypass
                    onClicado: {
                        if (!EasyEffects.running)
                            EasyEffects.start();
                        else
                            EasyEffects.setBypass(!EasyEffects.bypass);
                    }
                    onDireito: {
                        // equalizador do painel do assistente (aba Mídia)
                        root.screenState.utilities = false;
                        root.screenState.assistantTab = "midia";
                        root.screenState.assistant = true;
                    }
                }

                Bloco {
                    icone: "sports_esports"
                    titulo: Tr.tr("Modo jogo")
                    subtitulo: GameMode.enabled ? Tr.tr("Ligado") : Tr.tr("Desligado")
                    ligado: GameMode.enabled
                    onClicado: GameMode.enabled = !GameMode.enabled
                    onDireito: root.nexus(10, 2) // Serviços › Modo jogo
                }
            }

            // 2 · Elo (celular)
            GridLayout {
                id: pg2

                width: trilho.width
                columns: 2
                columnSpacing: Tokens.spacing.small
                rowSpacing: Tokens.spacing.small

                Bloco {
                    icone: "phonelink"
                    titulo: "Elo"
                    subtitulo: Elo.connected ? (Elo.name || Tr.tr("Conectado")) : Elo.running ? Tr.tr("Sem celular") : Tr.tr("Desligado")
                    ligado: Elo.connected
                    onClicado: root.abrirElo()
                    onDireito: Elo.open() // o app antigo (GTK)
                }

                Bloco {
                    icone: Elo.mirroring ? "cast_connected" : "cast"
                    titulo: Tr.tr("Tela")
                    subtitulo: !Elo.connected ? Tr.tr("Sem celular") : Elo.mirroring ? Tr.tr("Espelhando") : Tr.tr("Espelhar celular")
                    ligado: Elo.mirroring
                    apagado: !Elo.connected
                    onClicado: {
                        if (!Elo.connected)
                            return root.abrirElo();
                        if (Elo.mirroring)
                            Elo.mirrorStop();
                        else {
                            root.screenState.utilities = false;
                            Elo.mirror();
                        }
                    }
                    onDireito: root.abrirElo()
                }

                Bloco {
                    icone: Elo.cameraOn ? "videocam" : "videocam_off"
                    titulo: Tr.tr("Câmera")
                    subtitulo: {
                        if (!Elo.connected && !Elo.cameraOn)
                            return Tr.tr("Sem celular");
                        if (Elo.camera?.error)
                            return Elo.camera.error;
                        if (Elo.cameraStarting)
                            return Tr.tr("Ligando…");
                        const lado = Elo.camera?.facing === "back" ? Tr.tr("traseira") : Tr.tr("frontal");
                        return Elo.cameraOn ? Tr.tr("Webcam · %1").arg(lado) : Tr.tr("Desligada · %1").arg(lado);
                    }
                    ligado: Elo.cameraOn || Elo.cameraStarting
                    apagado: !Elo.connected && !Elo.cameraOn
                    onClicado: Elo.connected || Elo.cameraOn ? Elo.setCamera(!(Elo.cameraOn || Elo.cameraStarting)) : root.abrirElo()
                    onDireito: Elo.cameraFacing("flip") // troca frontal/traseira
                }

                Bloco {
                    icone: Elo.micOn ? "mic" : "mic_off"
                    titulo: Tr.tr("Microfone")
                    subtitulo: {
                        if (!Elo.connected && !Elo.micOn)
                            return Tr.tr("Sem celular");
                        if (Elo.mic?.error)
                            return Elo.mic.error;
                        if (Elo.micStarting)
                            return Tr.tr("Ligando…");
                        return Elo.micOn ? Tr.tr("Do celular") : Tr.tr("Desligado");
                    }
                    ligado: Elo.micOn || Elo.micStarting
                    apagado: !Elo.connected && !Elo.micOn
                    onClicado: Elo.connected || Elo.micOn ? Elo.setMic(!(Elo.micOn || Elo.micStarting)) : root.abrirElo()
                    onDireito: root.abrirElo()
                }
            }

            // 3 · Clicker
            Item {
                id: pg3

                width: trilho.width
                implicitHeight: clickerCol.implicitHeight

                ColumnLayout {
                    id: clickerCol

                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: Tokens.spacing.medium

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.medium

                        // coração
                        Item {
                            implicitWidth: 76
                            implicitHeight: 76

                            // ondas
                            Repeater {
                                model: ListModel {
                                    id: ondas
                                }

                                StyledRect {
                                    id: onda

                                    required property color cor
                                    required property real alcance
                                    property real f: 0

                                    anchors.centerIn: parent
                                    width: coracao.width + 2 * alcance * f
                                    height: width
                                    radius: width / 2
                                    color: "transparent"
                                    border.color: cor
                                    border.width: 3
                                    opacity: 0.6 * (1 - f)

                                    NumberAnimation on f {
                                        from: 0
                                        to: 1
                                        duration: 900
                                        easing.type: Easing.OutCubic
                                        running: true
                                    }
                                }
                            }

                            Timer {
                                id: limparOndas

                                interval: 1000
                                onTriggered: ondas.clear()
                            }

                            StyledRect {
                                id: coracao

                                anchors.centerIn: parent
                                width: 76
                                height: 76
                                radius: Tokens.rounding.full
                                color: Colours.palette.m3primaryContainer

                                StateLayer {
                                    radius: Tokens.rounding.full
                                    color: Colours.palette.m3onPrimaryContainer
                                    onClicked: Clicker.enviar("")
                                }

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    text: "favorite"
                                    fill: 1
                                    color: Colours.palette.m3onPrimaryContainer
                                    fontStyle: Tokens.font.icon.extraLarge
                                }

                                SequentialAnimation {
                                    id: aperto

                                    NumberAnimation {
                                        target: coracao
                                        property: "scale"
                                        to: 0.88
                                        duration: 60
                                    }

                                    NumberAnimation {
                                        target: coracao
                                        property: "scale"
                                        to: 1
                                        duration: 380
                                        easing.type: Easing.OutBack
                                        easing.overshoot: 3
                                    }
                                }

                                SequentialAnimation {
                                    id: tremer

                                    NumberAnimation {
                                        target: coracao
                                        property: "anchors.horizontalCenterOffset"
                                        to: -8
                                        duration: 70
                                    }

                                    NumberAnimation {
                                        target: coracao
                                        property: "anchors.horizontalCenterOffset"
                                        to: 6
                                        duration: 80
                                    }

                                    NumberAnimation {
                                        target: coracao
                                        property: "anchors.horizontalCenterOffset"
                                        to: 0
                                        duration: 90
                                    }
                                }
                            }

                            // combo
                            StyledRect {
                                id: pilulaCombo

                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.rightMargin: -6
                                anchors.topMargin: -4
                                implicitWidth: rotCombo.implicitWidth + Tokens.padding.medium * 2
                                implicitHeight: rotCombo.implicitHeight + 4
                                radius: Tokens.rounding.full
                                color: Colours.palette.m3tertiary
                                opacity: 0
                                visible: opacity > 0

                                Behavior on opacity {
                                    Anim {
                                        type: Anim.DefaultEffects
                                    }
                                }

                                StyledText {
                                    id: rotCombo

                                    anchors.centerIn: parent
                                    text: `x${Clicker.combo}`
                                    color: Colours.palette.m3onTertiary
                                    font: Tokens.font.label.medium
                                }

                                Timer {
                                    id: someCombo

                                    interval: 5000
                                    onTriggered: pilulaCombo.opacity = 0
                                }
                            }

                            Connections {
                                target: Clicker

                                function onMandou(msg: string): void {
                                    aperto.restart();
                                    ondas.append({ cor: Colours.palette.m3primary, alcance: 26 });
                                    limparOndas.restart();
                                    if (Clicker.combo > 1) {
                                        pilulaCombo.opacity = 1;
                                        someCombo.restart();
                                    }
                                }

                                function onChegou(): void {
                                    ondas.append({ cor: Colours.palette.m3tertiary, alcance: 60 });
                                    limparOndas.restart();
                                }

                                function onFalhou(): void {
                                    tremer.restart();
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: Clicker.estado === "parado" ? "Clicker" : Clicker.titulo
                                color: Clicker.estado === "chegou" ? Colours.palette.m3primary : (Clicker.estado === "sem_resposta" || Clicker.estado === "erro") ? Colours.palette.m3error : Colours.palette.m3onSurface
                                font: Tokens.font.title.medium
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: Clicker.estado !== "parado" && Clicker.detalhe ? Clicker.detalhe : Clicker.hoje.total === 0 ? Tr.tr("Nenhum hoje ainda") : Tr.tr("Hoje: %1 enviados · %2 chegaram").arg(Clicker.hoje.total).arg(Clicker.hoje.chegaram)
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }
                        }

                        IconButton {
                            type: IconButton.Text
                            icon: "open_in_new"
                            font: Tokens.font.icon.small
                            onClicked: {
                                root.screenState.utilities = false;
                                Clicker.abrirJanela();
                            }
                        }
                    }

                    // mensagens prontas + as minhas
                    Flow {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: Clicker.textos

                            StyledRect {
                                id: chip

                                required property string modelData

                                implicitWidth: rotChip.implicitWidth + Tokens.padding.large * 2
                                implicitHeight: rotChip.implicitHeight + Tokens.padding.small * 2
                                radius: Tokens.rounding.full
                                color: Colours.tPalette.m3surfaceContainerHigh

                                StateLayer {
                                    radius: chip.radius
                                    color: Colours.palette.m3onSurface
                                    onClicked: Clicker.enviar(chip.modelData)
                                }

                                StyledText {
                                    id: rotChip

                                    anchors.centerIn: parent
                                    text: chip.modelData
                                    font: Tokens.font.label.large
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---------- pontinhos das páginas ----------
    Row {
        id: pontos

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: trilho.bottom
        anchors.topMargin: Tokens.spacing.medium
        height: Tokens.spacing.small
        spacing: Tokens.spacing.small

        Repeater {
            model: root.paginas

            StyledRect {
                id: ponto

                required property int index

                width: index === root.pagina ? Tokens.spacing.large * 2 : Tokens.spacing.medium
                height: Tokens.spacing.small
                radius: Tokens.rounding.full
                color: index === root.pagina ? Colours.palette.m3primary : Colours.palette.m3surfaceVariant

                Behavior on width {
                    Anim {}
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.irPara(ponto.index)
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
        property color corLigado: Colours.palette.m3secondary
        property color corTextoLigado: Colours.palette.m3onSecondary
        signal clicado
        signal direito

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: linha.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.large
        color: ligado ? corLigado : Colours.tPalette.m3surfaceContainerHigh
        opacity: apagado ? 0.6 : 1

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            radius: bloco.radius
            color: bloco.ligado ? bloco.corTextoLigado : Colours.palette.m3onSurface
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: ev => ev.button === Qt.RightButton ? bloco.direito() : bloco.clicado()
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
                color: bloco.ligado ? bloco.corTextoLigado : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.titulo
                    color: bloco.ligado ? bloco.corTextoLigado : Colours.palette.m3onSurface
                    font: Tokens.font.label.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.subtitulo
                    color: bloco.ligado ? Qt.alpha(bloco.corTextoLigado, 0.75) : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }
        }
    }
}
