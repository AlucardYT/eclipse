import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n

import qs.modules.widgets.ii as II

// Pomodoro (ex-"Pomodoro 1x1" do ii, mesmo contador): anel de progresso com o tempo,
// foco/pausa e os botões começar/pausar, pular e zerar.
Cartao {
    id: root

    readonly property int seg: II.TimerService.pomodoroSecondsLeft
    readonly property string fase: II.TimerService.pomodoroLongBreak ? Tr.tr("Pausa longa") : II.TimerService.pomodoroBreak ? Tr.tr("Pausa") : Tr.tr("Foco")

    implicitWidth: 360
    implicitHeight: linha.implicitHeight + Tokens.padding.large * 2

    RowLayout {
        id: linha

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.large

        CircularProgress {
            implicitSize: 112
            strokeWidth: Tokens.sizes.dashboard.resourceProgressThickness
            value: 1 - II.TimerService.pomodoroProgress
            fgColour: II.TimerService.pomodoroBreak ? Colours.palette.m3tertiary : Colours.palette.m3primary

            StyledText {
                anchors.centerIn: parent
                text: `${Math.floor(root.seg / 60)}:${String(root.seg % 60).padStart(2, "0")}`
                font: Tokens.font.title.large
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            StyledText {
                text: root.fase
                color: II.TimerService.pomodoroBreak ? Colours.palette.m3tertiary : Colours.palette.m3primary
                font: Tokens.font.title.medium
            }

            StyledText {
                text: Tr.tr("Ciclo %1 de %2").arg(II.TimerService.pomodoroCycle + 1).arg(II.TimerService.cyclesBeforeLongBreak)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
            }

            Row {
                spacing: Tokens.spacing.small

                IconButton {
                    icon: II.TimerService.pomodoroRunning ? "pause" : "play_arrow"
                    isRound: true
                    shapeMorph: true
                    onClicked: II.TimerService.togglePomodoro()
                }

                IconButton {
                    type: IconButton.Tonal
                    icon: "skip_next"
                    isRound: true
                    shapeMorph: true
                    onClicked: II.TimerService.skipPomodoroPhase()
                }

                IconButton {
                    type: IconButton.Tonal
                    icon: "restart_alt"
                    isRound: true
                    shapeMorph: true
                    onClicked: II.TimerService.resetPomodoro()
                }
            }
        }
    }
}
