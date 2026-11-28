import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n

// Atalhos (ex-pílulas Mute/Mic/Dark mode/Record/EasyEffects do ii): os botões redondos da
// gaveta de baixo num cartão só.
Cartao {
    id: root

    implicitWidth: linha.implicitWidth + Tokens.padding.large * 2
    implicitHeight: linha.implicitHeight + Tokens.padding.large * 2
    radius: Tokens.rounding.full

    Ref {
        service: EasyEffects
    }

    Row {
        id: linha

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        Botao {
            icon: Audio.muted ? "volume_off" : "volume_up"
            checked: !Audio.muted
            onClicked: {
                const a = Audio.sink?.audio;
                if (a)
                    a.muted = !a.muted;
            }
        }

        Botao {
            icon: Audio.sourceMuted ? "mic_off" : "mic"
            checked: !Audio.sourceMuted
            onClicked: {
                const a = Audio.source?.audio;
                if (a)
                    a.muted = !a.muted;
            }
        }

        Botao {
            icon: "radio_button_checked"
            checked: Recorder.running
            onClicked: Recorder.running ? Recorder.stop() : Recorder.start()
        }

        Botao {
            icon: "graphic_eq"
            checked: EasyEffects.running && !EasyEffects.bypass
            onClicked: EasyEffects.running ? EasyEffects.setBypass(!EasyEffects.bypass) : EasyEffects.start()
        }

        Botao {
            icon: "coffee"
            checked: IdleInhibitor.enabled
            onClicked: IdleInhibitor.enabled = !IdleInhibitor.enabled
        }

        Botao {
            icon: "bedtime"
            checked: HyprSunset.active
            onClicked: HyprSunset.toggle(HyprSunset.temperature)
        }
    }

    component Botao: IconButton {
        inactiveColour: Colours.layer(Colours.palette.m3surfaceContainerHighest, 2)
        isToggle: true
        isRound: true
        shapeMorph: true
    }
}
