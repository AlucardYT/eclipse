import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// Mini player (MPRIS pelo serviço Players). Na setinha: aviso da música (ilha no topo ao trocar
// de faixa) e letra (dentro do painel, uma frase por vez).
ColumnLayout {
    id: root

    readonly property var player: Players.active
    property real pos: 0

    function fmt(s: real): string {
        const t = Math.max(0, Math.floor(s));
        return `${Math.floor(t / 60)}:${String(t % 60).padStart(2, "0")}`;
    }

    spacing: Tokens.spacing.medium

    // a posição do MPRIS não emite sinal sozinha: atualiza 1×/s só tocando e visível
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.visible && !!root.player?.isPlaying
        onTriggered: root.pos = root.player?.position ?? 0
    }

    RowLayout {
        spacing: Tokens.spacing.medium

        StyledClippingRect {
            implicitWidth: 72
            implicitHeight: 72
            radius: Tokens.rounding.medium
            color: Colours.layer(Colours.palette.m3surfaceContainer, 2)

            Image {
                id: art

                anchors.fill: parent
                visible: status === Image.Ready
                source: root.player ? Players.getArtUrl(root.player) : ""
                sourceSize.width: 144
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            MaterialIcon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: "album"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.large
            }
        }

        ColumnLayout {
            Layout.preferredWidth: 230
            spacing: 2

            StyledText {
                Layout.fillWidth: true
                text: root.player?.trackTitle || Tr.tr("Nada tocando")
                font: Tokens.font.title.small
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: root.player ? [root.player.trackArtist, Players.getIdentity(root.player)].filter(s => s).join(" · ") : Tr.tr("Abra um player de música")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
                elide: Text.ElideRight
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.padding.small
                visible: (root.player?.length ?? 0) > 0
                spacing: Tokens.spacing.small

                StyledText {
                    text: root.fmt(root.pos)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.mono.small
                }

                StyledSlider {
                    Layout.fillWidth: true
                    implicitHeight: 10
                    value: Players.lengthOf(root.player) > 0 ? Math.min(1, root.pos / Players.lengthOf(root.player)) : 0
                    interactionOnMove: false
                    onReleased: v => {
                        const len = Players.lengthOf(root.player);
                        if (root.player?.canSeek && len > 0) {
                            root.player.position = v * len;
                            root.pos = v * len;
                        }
                    }
                }

                StyledText {
                    text: root.fmt(root.player?.length ?? 0)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.mono.small
                }
            }
        }
    }

    RowLayout {
        spacing: Tokens.spacing.small

        IconButton {
            icon: "skip_previous"
            type: IconButton.Tonal
            disabled: !root.player?.canGoPrevious
            onClicked: root.player.previous()
        }

        IconButton {
            icon: root.player?.isPlaying ? "pause" : "play_arrow"
            disabled: !root.player?.canTogglePlaying
            onClicked: root.player.togglePlaying()
        }

        IconButton {
            icon: "skip_next"
            type: IconButton.Tonal
            disabled: !root.player?.canGoNext
            onClicked: root.player.next()
        }
    }

    // configurações do mini player (setinha da janela)
    Expander {
        expanded: Painel.open && !!PainelConfig.win("musica").expanded

        RowLayout {
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "notifications_active"
                text: Tr.tr("Aviso da música")
                type: IconTextButton.Tonal
                isToggle: true
                checked: PainelConfig.button("musicaTopo")
                onClicked: PainelConfig.setButton("musicaTopo", !checked)
            }

            IconTextButton {
                icon: "lyrics"
                text: Tr.tr("Letras")
                type: IconTextButton.Tonal
                isToggle: true
                checked: PainelConfig.button("letras")
                onClicked: PainelConfig.setButton("letras", !checked)
            }
        }
    }

    Item {
        implicitHeight: 1
    }
}
