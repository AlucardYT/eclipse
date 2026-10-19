pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.components.containers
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

            // O layer do WE aparece ~0,6 s antes do primeiro quadro e ele não avisa quando
            // começa a desenhar: espera o layer existir e a saída dele ficar quieta.
            Timer {
                id: weReadyTimer
                interval: 150
                repeat: true
                onTriggered: {
                    const now = Date.now();
                    if (now - weProc.startedAt > 10000) {
                        weProc.showing = true;
                    } else if (weProc.mappedAt === 0) {
                        if (!weLayersProc.running)
                            weLayersProc.running = true;
                    } else if (now - weProc.mappedAt > 900 && now - weProc.lastOutputAt > 400) {
                        weProc.showing = true;
                    }
                    if (weProc.showing)
                        stop();
                }
            }

            Process {
                id: weLayersProc
                command: ["hyprctl", "layers", "-j"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        if (!weProc.running || weProc.mappedAt !== 0)
                            return;
                        try {
                            const pid = weProc.processId;
                            const mons = JSON.parse(text);
                            for (const m of Object.values(mons))
                                for (const lv of Object.values(m.levels))
                                    if (lv.some(l => l.pid === pid)) {
                                        weProc.mappedAt = Date.now();
                                        return;
                                    }
                        } catch (e) {}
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
                property real mappedAt: 0
                property real lastOutputAt: 0
                readonly property bool current: running && JSON.stringify(command) === runningCommand

                onRunningChanged: {
                    showing = false;
                    mappedAt = 0;
                    if (running) {
                        startedAt = lastOutputAt = Date.now();
                        weReadyTimer.restart();
                    } else {
                        weReadyTimer.stop();
                    }
                }

                stdout: SplitParser {
                    onRead: weProc.lastOutputAt = Date.now()
                }
                stderr: SplitParser {
                    onRead: weProc.lastOutputAt = Date.now()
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
                        cmd.push("--volume", Math.round(Wallpapers.weVolume * 100).toString());
                    }
                    if (!Wallpapers.weAutomute)
                        cmd.push("--noautomute");
                    // Por padrão o WE pausa com QUALQUER janela em tela cheia, até em outro
                    // workspace (Roblox em tela cheia no ws 1 = wallpaper preto/parado no resto).
                    // Assim ele só pausa quando a janela em tela cheia é a que está em foco.
                    cmd.push("--fullscreen-pause-only-active");
                    cmd.push("--fps", Math.max(1, Wallpapers.weFps).toString());
                    cmd.push(weDir);
                    return cmd;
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
            active: Config.background.desktopClock.enabled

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
