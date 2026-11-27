import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// Gravação pelo serviço Recorder do Eclipse (gpu-screen-recorder via eclipse record)
ColumnLayout {
    id: root

    readonly property bool mic: PainelConfig.button("mic")

    function fmt(s: real): string {
        const t = Math.floor(s);
        return `${String(Math.floor(t / 60)).padStart(2, "0")}:${String(t % 60).padStart(2, "0")}`;
    }

    spacing: Tokens.spacing.medium

    RowLayout {
        spacing: Tokens.spacing.small

        StyledRect {
            implicitWidth: 10
            implicitHeight: 10
            radius: Tokens.rounding.full
            color: Recorder.running && !Recorder.paused ? Colours.palette.m3error : Colours.palette.m3outline
        }

        StyledText {
            text: Recorder.running ? root.fmt(Recorder.elapsed) : Tr.tr("Pronto para gravar")
            font: Recorder.running ? Tokens.font.mono.medium : Tokens.font.body.medium
        }
    }

    RowLayout {
        spacing: Tokens.spacing.small

        IconTextButton {
            icon: root.mic ? "mic" : "mic_off"
            text: root.mic ? Tr.tr("Microfone") : Tr.tr("Sem microfone")
            type: IconTextButton.Tonal
            isToggle: true
            checked: root.mic
            disabled: Recorder.running
            onClicked: PainelConfig.setButton("mic", !root.mic)
        }

        IconButton {
            visible: Recorder.running
            icon: Recorder.paused ? "play_arrow" : "pause"
            type: IconButton.Tonal
            onClicked: Recorder.togglePause()
        }

        IconTextButton {
            icon: Recorder.running ? "stop" : "fiber_manual_record"
            text: Recorder.running ? Tr.tr("Parar") : Tr.tr("Gravar")
            inactiveColour: Recorder.running ? Colours.palette.m3error : Colours.palette.m3primary
            inactiveOnColour: Recorder.running ? Colours.palette.m3onError : Colours.palette.m3onPrimary
            onClicked: Recorder.running ? Recorder.stop() : Recorder.start(["-s"], root.mic ? "default_output|default_input" : "")
        }
    }

    Item {
        implicitHeight: 1
    }
}
