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

Surface {
    id: root

    required property ScreenState screenState

    readonly property int pages: Features.on("alerts") ? 3 : 2
    readonly property int currentPage: Math.max(0, Math.min(ShellExtras.utilitiesPagina, pages - 1))
    readonly property real pageHeight: [pg1.implicitHeight, pg2.implicitHeight, pg3.implicitHeight][currentPage]
    readonly property real nonAnimHeight: pageHeight + pontos.height + Tokens.spacing.medium + Tokens.padding.large * 2

    implicitHeight: nonAnimHeight
    radius: Tokens.rounding.large

    Component.onCompleted: EasyEffects.refresh()

    function nexus(currentPage: int, sub: int): void {
        root.screenState.utilities = false;
        root.screenState.sidebar = false;
        Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "openPage", String(currentPage), String(sub)]);
    }

    function goTo(i: int): void {
        ShellExtras.utilitiesPagina = Math.max(0, Math.min(i, root.pages - 1));
    }

    function openElo(): void {
        root.screenState.utilities = false;
        root.screenState.sidebar = false;
        Elo.openApp();
    }

    Ref {
        service: EasyEffects
    }

    Flickable {
        id: trilho

        readonly property real step: width + Tokens.spacing.large

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        height: root.pageHeight
        clip: true
        contentWidth: pageRow.width
        contentHeight: pageRow.height
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.DragOverBounds
        contentX: root.currentPage * step

        onDragEnded: {
            const d = contentX - root.currentPage * step;
            if (d > width / 8)
                root.goTo(root.currentPage + 1);
            else if (d < -width / 8)
                root.goTo(root.currentPage - 1);
            contentX = Qt.binding(() => root.currentPage * trilho.step);
        }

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

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: ev => {
                const d = Math.abs(ev.angleDelta.x) > Math.abs(ev.angleDelta.y) ? -ev.angleDelta.x : -ev.angleDelta.y;
                if (Math.abs(d) < 60)
                    return;
                root.goTo(root.currentPage + (d > 0 ? 1 : -1));
            }
        }

        Row {
            id: pageRow

            spacing: Tokens.spacing.large

            GridLayout {
                id: pg1

                width: trilho.width
                columns: 2
                columnSpacing: Tokens.spacing.small
                rowSpacing: Tokens.spacing.small

                Tile {
                    icone: Recorder.running ? (Recorder.paused ? "pause_circle" : "stop_circle") : "radio_button_checked"
                    titulo: Recorder.running ? Tr.trCtx("Recording", "recorder state") : Tr.tr("Recording")
                    subtitulo: Recorder.running ? `${Math.floor(Math.floor(Recorder.elapsed) / 60)}:${String(Math.floor(Recorder.elapsed) % 60).padStart(2, "0")}` : Tr.tr("Record screen")
                    ligado: Recorder.running
                    activeColor: Colours.palette.m3error
                    activeTextColor: Colours.palette.m3onError
                    onClicado: Recorder.running ? Recorder.stop() : Recorder.start()
                    onDireito: root.nexus(5, 0)
                }

                Tile {
                    icone: "coffee"
                    titulo: Tr.tr("Awake")
                    subtitulo: IdleInhibitor.enabled ? Tr.tr("since %1").arg(Qt.formatTime(IdleInhibitor.enabledSince, "hh:mm")) : Tr.tr("Off")
                    ligado: IdleInhibitor.enabled
                    onClicado: IdleInhibitor.enabled = !IdleInhibitor.enabled
                    onDireito: root.nexus(10, 0)
                }

                Tile {
                    icone: "graphic_eq"
                    titulo: "EasyEffects"
                    subtitulo: !EasyEffects.running ? Tr.tr("Off") : EasyEffects.bypass ? Tr.tr("Ignored") : (EasyEffects.activePreset || Tr.tr("On"))
                    ligado: EasyEffects.running && !EasyEffects.bypass
                    onClicado: {
                        if (!EasyEffects.running)
                            EasyEffects.start();
                        else
                            EasyEffects.setBypass(!EasyEffects.bypass);
                    }
                    onDireito: {
                        root.screenState.utilities = false;
                        root.screenState.assistantTab = "midia";
                        root.screenState.assistant = true;
                    }
                }

                Tile {
                    icone: "sports_esports"
                    titulo: Tr.tr("Game mode")
                    subtitulo: GameMode.enabled ? Tr.tr("On") : Tr.tr("Off")
                    ligado: GameMode.enabled
                    onClicado: GameMode.enabled = !GameMode.enabled
                    onDireito: root.nexus(10, 2)
                }
            }

            GridLayout {
                id: pg2

                width: trilho.width
                columns: 2
                columnSpacing: Tokens.spacing.small
                rowSpacing: Tokens.spacing.small

                Tile {
                    icone: "phonelink"
                    titulo: "Elo"
                    subtitulo: Elo.connected ? (Elo.name || Tr.tr("Connected")) : Elo.running ? Tr.tr("No phone") : Tr.tr("Off")
                    ligado: Elo.connected
                    onClicado: root.openElo()
                    onDireito: Elo.open()
                }

                Tile {
                    icone: Elo.mirroring ? "cast_connected" : "cast"
                    titulo: Tr.tr("Display")
                    subtitulo: !Elo.connected ? Tr.tr("No phone") : Elo.mirroring ? Tr.tr("Mirroring") : Tr.tr("Mirror phone")
                    ligado: Elo.mirroring
                    apagado: !Elo.connected
                    onClicado: {
                        if (!Elo.connected)
                            return root.openElo();
                        if (Elo.mirroring)
                            Elo.mirrorStop();
                        else {
                            root.screenState.utilities = false;
                            Elo.mirror();
                        }
                    }
                    onDireito: root.openElo()
                }

                Tile {
                    icone: Elo.cameraOn ? "videocam" : "videocam_off"
                    titulo: Tr.tr("Camera")
                    subtitulo: {
                        if (!Elo.connected && !Elo.cameraOn)
                            return Tr.tr("No phone");
                        if (Elo.camera?.error)
                            return Elo.camera.error;
                        if (Elo.cameraStarting)
                            return Tr.tr("Starting…");
                        const lado = Elo.camera?.facing === "back" ? Tr.tr("rear") : Tr.tr("front");
                        return Elo.cameraOn ? Tr.tr("Webcam · %1").arg(lado) : Tr.tr("Off · %1").arg(lado);
                    }
                    ligado: Elo.cameraOn || Elo.cameraStarting
                    apagado: !Elo.connected && !Elo.cameraOn
                    onClicado: Elo.connected || Elo.cameraOn ? Elo.setCamera(!(Elo.cameraOn || Elo.cameraStarting)) : root.openElo()
                    onDireito: Elo.cameraFacing("flip")
                }

                Tile {
                    icone: Elo.micOn ? "mic" : "mic_off"
                    titulo: Tr.tr("Microphone")
                    subtitulo: {
                        if (!Elo.connected && !Elo.micOn)
                            return Tr.tr("No phone");
                        if (Elo.mic?.error)
                            return Elo.mic.error;
                        if (Elo.micStarting)
                            return Tr.tr("Starting…");
                        return Elo.micOn ? Tr.tr("From phone") : Tr.tr("Off");
                    }
                    ligado: Elo.micOn || Elo.micStarting
                    apagado: !Elo.connected && !Elo.micOn
                    onClicado: Elo.connected || Elo.micOn ? Elo.setMic(!(Elo.micOn || Elo.micStarting)) : root.openElo()
                    onDireito: root.openElo()
                }
            }

            Item {
                id: pg3

                visible: Features.on("alerts")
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

                        Item {
                            implicitWidth: 76
                            implicitHeight: 76

                            Repeater {
                                model: ListModel {
                                    id: waves
                                }

                                StyledRect {
                                    id: wave

                                    required property color cor
                                    required property real reach
                                    property real f: 0

                                    anchors.centerIn: parent
                                    width: heart.width + 2 * reach * f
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
                                id: clearWaves

                                interval: 1000
                                onTriggered: waves.clear()
                            }

                            StyledRect {
                                id: heart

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
                                    id: squeeze

                                    NumberAnimation {
                                        target: heart
                                        property: "scale"
                                        to: 0.88
                                        duration: 60
                                    }

                                    NumberAnimation {
                                        target: heart
                                        property: "scale"
                                        to: 1
                                        duration: 380
                                        easing.type: Easing.OutBack
                                        easing.overshoot: 3
                                    }
                                }

                                SequentialAnimation {
                                    id: shake

                                    NumberAnimation {
                                        target: heart
                                        property: "anchors.horizontalCenterOffset"
                                        to: -8
                                        duration: 70
                                    }

                                    NumberAnimation {
                                        target: heart
                                        property: "anchors.horizontalCenterOffset"
                                        to: 6
                                        duration: 80
                                    }

                                    NumberAnimation {
                                        target: heart
                                        property: "anchors.horizontalCenterOffset"
                                        to: 0
                                        duration: 90
                                    }
                                }
                            }

                            StyledRect {
                                id: comboPill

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
                                    onTriggered: comboPill.opacity = 0
                                }
                            }

                            Connections {
                                target: Clicker

                                function onSent(msg: string): void {
                                    squeeze.restart();
                                    waves.append({ cor: Colours.palette.m3primary, reach: 26 });
                                    clearWaves.restart();
                                    if (Clicker.combo > 1) {
                                        comboPill.opacity = 1;
                                        someCombo.restart();
                                    }
                                }

                                function onChegou(): void {
                                    waves.append({ cor: Colours.palette.m3tertiary, reach: 60 });
                                    clearWaves.restart();
                                }

                                function onFalhou(): void {
                                    shake.restart();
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
                                text: Clicker.estado !== "parado" && Clicker.detail ? Clicker.detail : Clicker.todayDate.total === 0 ? Tr.tr("None today") : Tr.tr("Today: %1 sent · %2 delivered").arg(Clicker.todayDate.total).arg(Clicker.todayDate.chegaram)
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
                                Clicker.openWindow();
                            }
                        }
                    }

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

    Row {
        id: pontos

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: trilho.bottom
        anchors.topMargin: Tokens.spacing.medium
        height: Tokens.spacing.small
        spacing: Tokens.spacing.small

        Repeater {
            model: root.pages

            StyledRect {
                id: ponto

                required property int index

                width: index === root.currentPage ? Tokens.spacing.large * 2 : Tokens.spacing.medium
                height: Tokens.spacing.small
                radius: Tokens.rounding.full
                color: index === root.currentPage ? Colours.palette.m3primary : Colours.palette.m3surfaceVariant

                Behavior on width {
                    Anim {}
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goTo(ponto.index)
                }
            }
        }
    }

    component Tile: StyledRect {
        id: bloco

        property string icone
        property string titulo
        property string subtitulo
        property bool ligado
        property bool apagado
        property color activeColor: Colours.palette.m3primary
        property color activeTextColor: Colours.palette.m3onPrimary
        signal clicado
        signal direito

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: linha.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.large
        color: ligado ? activeColor : Colours.tPalette.m3surfaceContainerHigh
        opacity: apagado ? 0.6 : 1

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            radius: bloco.radius
            color: bloco.ligado ? bloco.activeTextColor : Colours.palette.m3onSurface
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
                color: bloco.ligado ? bloco.activeTextColor : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.titulo
                    color: bloco.ligado ? bloco.activeTextColor : Colours.palette.m3onSurface
                    font: Tokens.font.label.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: bloco.subtitulo
                    color: bloco.ligado ? Qt.alpha(bloco.activeTextColor, 0.75) : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }
        }
    }
}
