pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Components
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.components.misc
import qs.services
import qs.i18n

Item {
    id: root

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2

    // Polling de 1 s enquanto o painel existe (pausa/parada feitas fora do shell)
    Ref {
        service: Recorder
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        StyledRect {
            radius: Tokens.rounding.full
            color: Recorder.paused ? Colours.palette.m3tertiary : Colours.palette.m3error

            implicitWidth: recText.implicitWidth + Tokens.padding.medium * 2
            implicitHeight: recText.implicitHeight + Tokens.padding.small * 2

            StyledText {
                id: recText

                anchors.centerIn: parent
                animate: true
                text: Recorder.paused ? Tr.trCtx("PAUSADO", "recording status") : Tr.trCtx("GRAV", "recording status")
                color: Recorder.paused ? Colours.palette.m3onTertiary : Colours.palette.m3onError
                font: Tokens.font.mono.small
            }

            Behavior on implicitWidth {
                Anim {}
            }

            SequentialAnimation on opacity {
                running: !Recorder.paused
                alwaysRunToEnd: true
                loops: Animation.Infinite

                Anim {
                    from: 1
                    to: 0.35
                    duration: Tokens.anim.durations.large
                    easing: Tokens.anim.emphasizedAccel
                }
                Anim {
                    from: 0.35
                    to: 1
                    duration: Tokens.anim.durations.extraLarge
                    easing: Tokens.anim.emphasizedDecel
                }
            }
        }

        StyledText {
            Layout.minimumWidth: implicitWidth
            text: {
                const elapsed = Recorder.elapsed;

                const hours = Math.floor(elapsed / 3600);
                const mins = Math.floor((elapsed % 3600) / 60);
                const secs = Math.floor(elapsed % 60).toString().padStart(2, "0");

                if (hours > 0)
                    return `${hours}:${mins.toString().padStart(2, "0")}:${secs}`;
                return `${mins}:${secs}`;
            }
            color: Colours.palette.m3onSurface
            font: Tokens.font.mono.medium
        }

        ButtonRow {
            spacing: Tokens.spacing.extraSmall

            IconButton {
                shapeMorph: true
                isRound: true
                label.animate: true
                icon: Recorder.paused ? "play_arrow" : "pause"
                isToggle: true
                checked: Recorder.paused
                type: IconButton.Tonal
                font: Tokens.font.icon.small
                onClicked: {
                    Recorder.togglePause();
                    internalChecked = Recorder.paused;
                }
            }

            IconButton {
                shapeMorph: true
                isRound: true
                icon: "stop"
                inactiveColour: Colours.palette.m3errorContainer
                inactiveOnColour: Colours.palette.m3onErrorContainer
                font: Tokens.font.icon.small
                onClicked: Recorder.stop()
            }
        }
    }
}
