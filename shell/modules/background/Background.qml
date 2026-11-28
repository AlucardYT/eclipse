pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.misc
import qs.services

Variants {
    model: Screens.screens.filter(s => GlobalConfig.forScreen(s.name).background.enabled)

    StyledWindow {
        id: win

        required property ShellScreen modelData
        readonly property alias wallpaperLoader: wallpaper

        screen: modelData
        name: "background"
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        // O linux-wallpaperengine fica na mesma camada, logo abaixo desta janela (layer rule
        // "order" no hypr-user.lua): com a capa opaca o shell cobre a troca enquanto o WE sobe.
        readonly property bool weLayer: (wallpaper.item && wallpaper.item.weActive) || weProc.running
        WlrLayershell.layer: contentItem.Config.background.wallpaperEnabled ? WlrLayer.Background : WlrLayer.Bottom
        color: contentItem.Config.background.wallpaperEnabled && !weLayer ? "black" : "transparent"
        surfaceFormat.opaque: false
        // Sem área de clique: nada aqui é interativo. Com wallpaper animado esta janela
        // sobe para a camada Bottom, por cima do relógio do end-4, e engolia os cliques.
        mask: Region {}

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        ShellState.ComponentRef {
            screen: win.screen
            slot: "background"
            component: win
        }

        // Editor aberto nesta tela: tudo isto encolhe para o cartão (services/Editor.qml)
        CartaoEditor {
            tela: win.modelData.name
            pintarFundo: true
            imagemFundo: Wallpapers.actualCurrent ? `file://${Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)}` : ""

            Item {
                id: behindClock

                anchors.fill: parent

                Loader {
                    id: wallpaper

                    asynchronous: true

                    anchors.fill: parent
                    active: Config.background.wallpaperEnabled
                    // A preview cobre o WE enquanto ele sobe; só some quando ele já desenha
                    // e a transição de forma terminou. Volta a cobrir antes de matar o WE.
                    readonly property bool uncover: !!item && item.weActive && !item.transitioning && weProc.showing && weProc.current
                    opacity: uncover || ShellExtras.bootHold ? 0 : 1
                    // No fade, compõe as duas camadas (antiga + nova) juntas; sem isso a antiga
                    // aparece por transparência por cima do WE
                    layer.enabled: opacity > 0 && opacity < 1

                    // Wallpaper no ritmo (services/WallBeat.qml); cena do WE não mexe
                    readonly property bool beatOn: !(item && item.weActive)

                    // Paralaxe (services/Parallax.qml): o wallpaper fica com zoom e desliza
                    // conforme o workspace deste monitor (e a barra lateral aberta). paraX/Y
                    // vão de -1 a 1 (posição da "vista"); a imagem anda para o lado oposto.
                    // Cena do linux-wallpaperengine é outra janela: não mexe.
                    readonly property bool paraOn: Parallax.enabled && !(item && item.weActive)
                    readonly property var paraView: Parallax.view(win.modelData)
                    property real paraZoom: paraOn ? Parallax.zoom : 1
                    property real paraX: paraOn ? paraView[0] : 0
                    property real paraY: paraOn ? paraView[1] : 0
                    // deslocamento em pixels (os widgets usam × Parallax.widgetsFactor)
                    readonly property real paraDx: -paraX * (paraZoom - 1) * width / 2
                    readonly property real paraDy: -paraY * (paraZoom - 1) * height / 2

                    Behavior on paraZoom {
                        NumberAnimation {
                            duration: Parallax.duration
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on paraX {
                        NumberAnimation {
                            duration: Parallax.duration
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on paraY {
                        NumberAnimation {
                            duration: Parallax.duration
                            easing.type: Easing.OutCubic
                        }
                    }

                    transform: [
                        Scale {
                            origin.x: wallpaper.width / 2
                            origin.y: wallpaper.height / 2
                            xScale: wallpaper.paraZoom
                            yScale: wallpaper.paraZoom
                        },
                        // sobra de cada lado depois do zoom = (zoom - 1) * tamanho / 2
                        Translate {
                            x: wallpaper.paraDx
                            y: wallpaper.paraDy
                        },
                        Scale {
                            origin.x: wallpaper.width / 2
                            origin.y: wallpaper.height / 2
                            xScale: wallpaper.beatOn ? WallBeat.zoom : 1
                            yScale: wallpaper.beatOn ? WallBeat.zoom : 1
                        },
                        Rotation {
                            origin.x: wallpaper.width / 2
                            origin.y: wallpaper.height / 2
                            angle: wallpaper.beatOn ? WallBeat.rot : 0
                        },
                        Translate {
                            x: wallpaper.beatOn ? WallBeat.dx : 0
                            y: wallpaper.beatOn ? WallBeat.dy : 0
                        }
                    ]

                    Behavior on opacity {
                        NumberAnimation {
                            duration: wallpaper.uncover ? 700 : 220
                            easing.type: Easing.OutCubic
                        }
                    }

                    sourceComponent: Wallpaper {
                        screen: win.modelData
                    }
                }

                Timer {
                    id: weSyncTimer
                    interval: 150
                    onTriggered: weProc.apply()
                }

                // O WE não avisa quando começa a desenhar. Ele mesmo tira um print depois de
                // alguns quadros (--screenshot): o arquivo existir = já tem imagem na tela.
                Timer {
                    id: weReadyTimer
                    interval: 50
                    repeat: true
                    onTriggered: {
                        if (Date.now() - weProc.startedAt > 10000 || CUtils.fileExists(weProc.readyFile))
                            weProc.showing = true;
                        if (weProc.showing)
                            stop();
                    }
                }

                // Propriedades da cena salvas pelo Eclipse Wallpapers (~/.config/eclipse/wenativo/<id>.json,
                // o mesmo arquivo do motor nativo) viram --set-property no linux-wallpaperengine.
                FileView {
                    id: weAjustes
                    property var args: []
                    path: weProc.weDir ? `${Quickshell.env("HOME")}/.config/eclipse/wenativo/${weProc.weDir.split("/").pop()}.json` : ""
                    watchChanges: true
                    printErrors: false
                    onFileChanged: reload()
                    onPathChanged: args = []
                    onLoadFailed: args = []
                    onLoaded: {
                        try {
                            const p = JSON.parse(text()).propriedades || {};
                            args = Object.entries(p).map(([k, v]) => `${k}=${typeof v === "boolean" ? (v ? "true" : "false") : v}`);
                        } catch (e) {
                            args = [];
                        }
                    }
                }

                Process {
                    id: weProc
                    property string weDir: wallpaper.item ? wallpaper.item.weDir : ""
                    property bool weActive: wallpaper.item ? wallpaper.item.weActive : false
                    readonly property bool wanted: weActive && weDir !== "" && contentItem.Config.background.wallpaperEnabled
                    // O processo antigo ainda está fechando; só inicia o próximo depois do exited
                    property bool stopping: false
                    property string runningCommand: ""
                    // Comando que fechou sozinho (wallpaper incompatível): não tenta de novo em loop
                    property string failedCommand: ""
                    // WE já está desenhando (a capa pode sumir)
                    property bool showing: false
                    property real startedAt: 0
                    readonly property string readyFile: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/eclipse-we-pronto-${win.modelData.name}.bmp`
                    readonly property bool current: running && JSON.stringify(command) === runningCommand

                    onRunningChanged: {
                        showing = false;
                        if (running) {
                            startedAt = Date.now();
                            weReadyTimer.restart();
                        } else {
                            weReadyTimer.stop();
                        }
                    }

                    // Mudar o command de um Process rodando não reinicia ele. Trocas rápidas
                    // (rolando a lista de wallpapers) são agrupadas pelo timer.
                    function apply(): void {
                        if (stopping) return;
                        const cmd = JSON.stringify(command);
                        if (running) {
                            if (wanted && cmd === runningCommand) return;
                            // Espera a capa voltar antes de matar, senão pisca preto
                            if (wallpaper.active && !ShellExtras.bootHold && wallpaper.opacity < 0.99) {
                                weSyncTimer.restart();
                                return;
                            }
                            stopping = true;
                            running = false;
                        } else if (wanted && cmd !== failedCommand) {
                            runningCommand = cmd;
                            running = true;
                        }
                    }

                    onWantedChanged: weSyncTimer.restart()
                    onCommandChanged: weSyncTimer.restart()
                    onExited: {
                        if (!stopping) failedCommand = runningCommand;
                        stopping = false;
                        runningCommand = "";
                        weSyncTimer.restart();
                    }
                    Component.onCompleted: weSyncTimer.restart()

                    command: {
                        let cmd = ["linux-wallpaperengine", "--screen-root", win.modelData.name, "--layer", "background"];
                        if (Wallpapers.weSilent) {
                            cmd.push("--silent");
                        } else {
                            cmd.push("--volume", Math.round(Wallpapers.weGain * 100).toString());
                        }
                        if (!Wallpapers.weAutomute)
                            cmd.push("--noautomute");
                        // Por padrão o WE pausa com QUALQUER janela em tela cheia, até em outro
                        // workspace (Roblox em tela cheia no ws 1 = wallpaper preto/parado no resto).
                        // Assim ele só pausa quando a janela em tela cheia é a que está em foco.
                        cmd.push("--fullscreen-pause-only-active");
                        cmd.push("--fps", Math.max(1, Wallpapers.wallOpts(weDir).fps || Wallpapers.weFps).toString());
                        cmd.push("--screenshot", readyFile, "--screenshot-delay", "3");
                        for (const a of weAjustes.args)
                            cmd.push("--set-property", a);
                        cmd.push(weDir);
                        // Apaga o print da execução anterior antes de subir (mesmo processo, sem corrida)
                        // pdeathsig: se o shell reiniciar/cair, o WE morre junto (antes ficava órfão
                        // desenhando a cena antiga por cima do wallpaper novo)
                        return ["setpriv", "--pdeathsig", "TERM", "--", "sh", "-c", 'rm -f "$1"; shift; exec "$@"', "sh", readyFile, ...cmd];
                    }
                }


                Visualiser {
                    anchors.fill: parent
                    screen: win.modelData
                    wallpaper: wallpaper
                    z: 2
                }
            }

            Loader {
                id: clockLoader

                readonly property int clockBarZone: Visibilities.bars.get(win.modelData.name)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + Math.max(Tokens.padding.small, Config.border.thickness))
                readonly property int clockBaseMargin: Tokens.padding.extraLargeIncreased

                asynchronous: true
                // O relógio do Eclipse agora é um estilo do relógio do end-4 (modules/end4), que cuida da posição
                active: false

                anchors.margins: clockBaseMargin
                anchors.leftMargin: Config.bar.position === "left" ? clockBaseMargin + clockBarZone : clockBaseMargin
                anchors.rightMargin: Config.bar.position === "right" ? clockBaseMargin + clockBarZone : clockBaseMargin
                anchors.topMargin: Config.bar.position === "top" ? clockBaseMargin + clockBarZone : clockBaseMargin
                anchors.bottomMargin: Config.bar.position === "bottom" ? clockBaseMargin + clockBarZone : clockBaseMargin

                anchors.horizontalCenterOffset: {
                    if (Config.bar.position === "left") return clockBarZone / 2;
                    if (Config.bar.position === "right") return -clockBarZone / 2;
                    return 0;
                }
                anchors.verticalCenterOffset: {
                    if (Config.bar.position === "top") return clockBarZone / 2;
                    if (Config.bar.position === "bottom") return -clockBarZone / 2;
                    return 0;
                }

                state: Config.background.desktopClock.position
                states: [
                    State {
                        name: "top-left"

                        AnchorChanges {
                            target: clockLoader
                            anchors.top: parent.top
                            anchors.left: parent.left
                        }
                    },
                    State {
                        name: "top-center"

                        AnchorChanges {
                            target: clockLoader
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    },
                    State {
                        name: "top-right"

                        AnchorChanges {
                            target: clockLoader
                            anchors.top: parent.top
                            anchors.right: parent.right
                        }
                    },
                    State {
                        name: "middle-left"

                        AnchorChanges {
                            target: clockLoader
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                        }
                    },
                    State {
                        name: "middle-center"

                        AnchorChanges {
                            target: clockLoader
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    },
                    State {
                        name: "middle-right"

                        AnchorChanges {
                            target: clockLoader
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: parent.right
                        }
                    },
                    State {
                        name: "bottom-left"

                        AnchorChanges {
                            target: clockLoader
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                        }
                    },
                    State {
                        name: "bottom-center"

                        AnchorChanges {
                            target: clockLoader
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    },
                    State {
                        name: "bottom-right"

                        AnchorChanges {
                            target: clockLoader
                            anchors.bottom: parent.bottom
                            anchors.right: parent.right
                        }
                    }
                ]

                transitions: Transition {
                    AnchorAnim {}
                }

                sourceComponent: DesktopClock {
                    wallpaper: behindClock
                    absX: clockLoader.x
                    absY: clockLoader.y
                }
            }

            Loader {
                id: lyricsLoader

                readonly property int lyricsBarZone: Visibilities.bars.get(win.modelData.name)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + Math.max(Tokens.padding.small, Config.border.thickness))
                readonly property int lyricsBaseMargin: Tokens.padding.large * 2

                asynchronous: true
                // Paralaxe nos widgets: anda junto com o wallpaper
                // (sem sair da tela: margem de 16 px)
                transform: Translate {
                    x: Parallax.widgets ? Math.max(16 - lyricsLoader.x, Math.min(win.width - 16 - lyricsLoader.x - lyricsLoader.width, wallpaper.paraDx * Parallax.widgetsFactor)) : 0
                    y: Parallax.widgets ? Math.max(16 - lyricsLoader.y, Math.min(win.height - 16 - lyricsLoader.y - lyricsLoader.height, wallpaper.paraDy * Parallax.widgetsFactor)) : 0
                }
                active: Config.background.desktopLyrics.enabled && !Config.background.desktopLyrics.overlay && !(GameMode.enabled && GlobalConfig.utilities.gameMode.disableDesktopLyrics)

                anchors.margins: lyricsBaseMargin
                anchors.leftMargin: Config.bar.position === "left" ? lyricsBaseMargin + lyricsBarZone : lyricsBaseMargin
                anchors.rightMargin: Config.bar.position === "right" ? lyricsBaseMargin + lyricsBarZone : lyricsBaseMargin
                anchors.topMargin: Config.bar.position === "top" ? lyricsBaseMargin + lyricsBarZone : lyricsBaseMargin
                anchors.bottomMargin: Config.bar.position === "bottom" ? lyricsBaseMargin + lyricsBarZone : lyricsBaseMargin

                anchors.horizontalCenterOffset: {
                    if (Config.bar.position === "left") return lyricsBarZone / 2;
                    if (Config.bar.position === "right") return -lyricsBarZone / 2;
                    return 0;
                }
                anchors.verticalCenterOffset: {
                    if (Config.bar.position === "top") return lyricsBarZone / 2;
                    if (Config.bar.position === "bottom") return -lyricsBarZone / 2;
                    return 0;
                }

                state: Config.background.desktopLyrics.position
                states: [
                    State {
                        name: "top-left"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.top: parent.top
                            anchors.left: parent.left
                        }
                    },
                    State {
                        name: "top-center"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    },
                    State {
                        name: "top-right"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.top: parent.top
                            anchors.right: parent.right
                        }
                    },
                    State {
                        name: "middle-left"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                        }
                    },
                    State {
                        name: "middle-center"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    },
                    State {
                        name: "middle-right"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: parent.right
                        }
                    },
                    State {
                        name: "bottom-left"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                        }
                    },
                    State {
                        name: "bottom-center"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    },
                    State {
                        name: "bottom-right"

                        AnchorChanges {
                            target: lyricsLoader
                            anchors.bottom: parent.bottom
                            anchors.right: parent.right
                        }
                    }
                ]

                transitions: Transition {
                    AnchorAnim {}
                }

                sourceComponent: DesktopLyrics {
                    screen: modelData
                    wallpaper: behindClock
                    absX: lyricsLoader.x
                    absY: lyricsLoader.y
                }
            }
        }
    }
}
