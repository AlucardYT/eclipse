pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

// O painel aberto: camada Overlay em tela cheia sobre o jogo, escurecendo o fundo.
// Barra no topo (estilo Xbox), dock de ícones embaixo, faders nas bordas e as janelas em volta.
// Só existe com o painel aberto (LazyLoader no PainelRoot).
StyledWindow {
    id: win

    name: "painel"
    screen: Quickshell.screens.find(s => s.name === Painel.screenName) ?? Quickshell.screens[0]
    anchors.top: true
    anchors.left: true
    anchors.right: true
    anchors.bottom: true
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // fechando: o clique já passa para o jogo enquanto a animação de saída roda
    mask: shown ? null : emptyRegion

    readonly property bool shown: Painel.open
    // 0 → 1 na entrada, 1 → 0 na saída; tudo (fundo, barras, faders) anda junto com ele
    property real prog: 0
    property Region emptyRegion: Region {}

    Behavior on prog {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    onShownChanged: {
        if (!shown)
            closeTimer.restart();
        else
            closeTimer.stop();
    }

    Timer {
        id: closeTimer

        interval: Tokens.anim.durations.expressiveDefaultSpatial + 60
        onTriggered: Painel.closing = false
    }

    DaemonLink {
        id: link

        onFailed: msg => console.warn("painel-daemon:", msg)
    }

    Component.onCompleted: {
        Painel.link = link;
        Vice.refresh();
        prog = Qt.binding(() => win.shown ? 1 : 0);
    }
    Component.onDestruction: {
        if (Painel.link === link)
            Painel.link = null;
    }

    StyledRect {
        id: scrim

        anchors.fill: parent
        color: Colours.palette.m3scrim
        opacity: PainelConfig.dim * win.prog
    }

    Item {
        id: content

        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: {
            if (confirm.shown)
                confirm.shown = false;
            else
                Painel.hide();
        }

        // clique no vazio fecha (como no end-4); fica atrás de tudo
        MouseArea {
            anchors.fill: parent
            onClicked: Painel.hide()
        }

        // barra do topo desce, dock sobe, faders entram pelas bordas
        TopBar {
            id: topBar

            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.topMargin: Tokens.padding.extraLarge - (1 - win.prog) * 90
            opacity: win.prog
            onKillRequested: confirm.shown = true
        }

        Faders {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Tokens.padding.large - (1 - win.prog) * 90
            opacity: win.prog
            screen: win.screen
            kind: "volume"
            sliderHeight: content.height * 0.22
        }

        Faders {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: Tokens.padding.large - (1 - win.prog) * 90
            opacity: win.prog
            screen: win.screen
            kind: "brilho"
            sliderHeight: content.height * 0.22
        }

        // letra da música (só aqui dentro do painel), em cima do dock
        Loader {
            anchors.bottom: dock.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: Tokens.spacing.large
            active: PainelConfig.button("letras") && !!Players.active
            opacity: win.prog

            sourceComponent: LyricsLine {
                maxWidth: content.width * 0.5
            }
        }

        Dock {
            id: dock

            anchors.bottom: hint.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: Tokens.spacing.large - (1 - win.prog) * 120
            opacity: win.prog
        }

        // Janelas (modelo fixo: não são recriadas a cada mudança da config). Ao fechar uma janela
        // o Loader segura ela viva até a animação de saída terminar.
        Repeater {
            model: Object.keys(Painel.windowDefs)

            delegate: Loader {
                id: winLoader

                required property string modelData
                required property int index
                readonly property bool want: Painel.winOpen(modelData)
                property bool hold: false

                active: want || hold
                onWantChanged: {
                    if (!want) {
                        hold = true;
                        holdTimer.restart();
                    }
                }

                Timer {
                    id: holdTimer

                    interval: Tokens.anim.durations.expressiveDefaultSpatial + 60
                    onTriggered: winLoader.hold = false
                }

                sourceComponent: WinFrame {
                    winId: winLoader.modelData
                    shown: winLoader.want && win.shown
                    // entrada em cascata quando o painel abre
                    enterDelay: win.prog < 1 ? 40 + winLoader.index * 35 : 0
                    areaWidth: content.width
                    areaHeight: content.height
                }
            }
        }

        StyledText {
            id: hint

            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: Tokens.padding.extraLarge
            opacity: 0.6 * win.prog
            text: Tr.tr("Esc ou Guide fecha · Super+G abre de novo")
            color: Colours.palette.m3onSurface
            font: Tokens.font.label.medium
        }

        // Confirmação de "Encerrar jogo"
        StyledRect {
            id: confirm

            property bool shown

            anchors.fill: parent
            opacity: shown ? 1 : 0
            visible: opacity > 0
            color: Qt.alpha(Colours.palette.m3scrim, 0.35)

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: confirm.shown = false
            }

            Card {
                anchors.centerIn: parent
                scale: confirm.shown ? 1 : 0.9
                width: 400
                height: dlg.implicitHeight + Tokens.padding.extraLarge * 2
                color: Colours.palette.m3surfaceContainerHigh

                Behavior on scale {
                    Anim {
                        type: Anim.FastSpatial
                    }
                }

                ColumnLayout {
                    id: dlg

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.extraLarge
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "power_settings_new"
                        color: Colours.palette.m3error
                        fontStyle: Tokens.font.icon.large
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Encerrar %1?").arg(Painel.target?.title || Painel.target?.cls || "")
                        font: Tokens.font.title.medium
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: Tr.tr("Manda SIGTERM para o PID %1. Se não fechar em 3 segundos, força com SIGKILL (progresso não salvo é perdido).").arg(Painel.target?.pid ?? "")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignRight
                        Layout.topMargin: Tokens.padding.small
                        spacing: Tokens.spacing.small

                        IconTextButton {
                            icon: "close"
                            text: Tr.tr("Cancelar")
                            type: IconTextButton.Text
                            onClicked: confirm.shown = false
                        }

                        IconTextButton {
                            icon: "power_settings_new"
                            text: Tr.tr("Encerrar")
                            inactiveColour: Colours.palette.m3error
                            inactiveOnColour: Colours.palette.m3onError
                            onClicked: Painel.killTarget()
                        }
                    }
                }
            }
        }
    }
}
