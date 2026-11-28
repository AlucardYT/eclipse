pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Components
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.widgets
import qs.services
import qs.i18n
import qs.modules.dashboard.dash as Dash

// O player do dashboard deitado: capa com o arco de progresso à esquerda, música e
// controles no meio e o gato (ou as formas) à direita.
Cartao {
    id: root

    readonly property int capa: 112
    readonly property real arcCoverGap: Tokens.spacing.extraSmall
    property real playerProgress: {
        const active = Players.active;
        const len = Players.lengthOf(active);
        return len > 0 ? (active.position % len) / len : 0;
    }

    implicitWidth: 520
    implicitHeight: capa + prog.thickness * 2 + arcCoverGap * 2 + Tokens.padding.large * 2
    radius: Tokens.rounding.extraLarge

    Behavior on playerProgress {
        Anim {
            type: Anim.StandardLarge
        }
    }

    Timer {
        running: !root.paused && (Players.active?.isPlaying ?? false)
        interval: GlobalConfig.dashboard.mediaUpdateInterval
        triggeredOnStart: true
        repeat: true
        onTriggered: Players.active?.positionChanged()
    }

    ServiceRef {
        service: !root.paused ? Audio.beatTracker : null
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.large

        // capa + arco
        Item {
            implicitWidth: prog.implicitSize
            implicitHeight: prog.implicitSize

            CircularProgress {
                id: prog

                anchors.centerIn: parent
                implicitSize: root.capa + root.arcCoverGap * 2 + thickness * 2
                fgColour: Colours.palette.m3primary
                strokeWidth: Tokens.sizes.dashboard.mediaProgressThickness
                startAngle: -90 - sweepAngle / 2
                sweepAngle: Tokens.sizes.dashboard.mediaProgressSweep
                value: root.playerProgress

                wavy: true
                waveFrequency: 8
                waveDuration: 2000
                wavePaused: !Players.active?.isPlaying || root.paused
            }

            CoverArt {
                anchors.centerIn: parent
                width: root.capa
                implicitHeight: root.capa
            }
        }

        // música + controles
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Tokens.spacing.extraSmall

            StyledText {
                Layout.fillWidth: true
                animate: true
                text: (Players.active?.trackTitle ?? Tr.tr("Sem mídia")) || Tr.tr("Título desconhecido")
                color: Colours.palette.m3primary
                font: Tokens.font.title.small
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                animate: true
                text: (Players.active?.trackArtist ?? Tr.tr("Sem mídia")) || Tr.tr("Artista desconhecido")
                color: Colours.palette.m3secondary
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                animate: true
                text: (Players.active?.trackAlbum ?? "") || ""
                visible: text !== ""
                color: Colours.palette.m3outline
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            ButtonRow {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                spacing: Tokens.spacing.extraSmall

                IconButton {
                    type: IconButton.Tonal
                    icon: "skip_previous"
                    isRound: true
                    shapeMorph: true
                    disabled: !Players.active?.canGoPrevious
                    onClicked: Players.active?.previous()
                }

                IconButton {
                    fillWidth: true
                    icon: Players.active?.isPlaying ? "pause" : "play_arrow"
                    isRound: true
                    shapeMorph: true
                    checked: Players.active?.isPlaying ?? false
                    disabled: !Players.active?.canTogglePlaying
                    onClicked: Players.active?.togglePlaying()
                }

                IconButton {
                    type: IconButton.Tonal
                    icon: "skip_next"
                    isRound: true
                    shapeMorph: true
                    disabled: !Players.active?.canGoNext
                    onClicked: Players.active?.next()
                }
            }
        }

        // gato / formas, como no dashboard
        Item {
            Layout.preferredWidth: 96
            Layout.fillHeight: true

            BongoCat {
                anchors.fill: parent
                visible: !Config.dashboard.useMediaShapes
                colorizar: Config.dashboard.colorizeMediaGif
            }

            Dash.MediaShapes {
                anchors.fill: parent
                visible: Config.dashboard.useMediaShapes
            }
        }
    }
}
