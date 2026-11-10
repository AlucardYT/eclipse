pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Eclipse.Components
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property Item wallpaper

    // Só com algum player tocando: antes o cava (FFT + JS a 60 Hz) ficava ligado com a área
    // de trabalho vazia mesmo sem música, desenhando ruído de chamada/jogo
    readonly property bool mediaPlaying: Players.list.some(p => p.isPlaying)
    readonly property bool shouldBeActive: Config.background.visualiser.enabled && mediaPlaying && !(GameMode.enabled && GlobalConfig.utilities.gameMode.disableVisualizer) && (!Config.background.visualiser.autoHide || (Hypr.monitorFor(screen)?.activeWorkspace?.toplevels?.values.every(t => t.lastIpcObject?.floating) ?? true))
    property real offset: shouldBeActive ? 0 : screen.height * 0.2

    readonly property int barExclusiveZone: Visibilities.bars.get(root.screen.name)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + Math.max(Tokens.padding.small, Config.border.thickness))
    readonly property real visualiserSpacing: Tokens.spacing.small * Config.background.visualiser.spacing
    readonly property real fallbackMargin: Tokens.padding.large + Tokens.spacing.small

    readonly property bool rendererGpu: Config.background.visualiser.renderer !== "cpu"

    opacity: shouldBeActive ? 1 : 0

    Loader {
        asynchronous: true
        anchors.fill: parent
        active: root.opacity > 0 && Config.background.visualiser.blur

        sourceComponent: MultiEffect {
            source: root.wallpaper
            maskSource: wrapper
            maskEnabled: true
            blurEnabled: true
            blur: 1
            blurMax: 32
            autoPaddingEnabled: false
        }
    }

    Item {
        id: wrapper

        anchors.fill: parent
        layer.enabled: true

        Loader {
            asynchronous: true
            anchors.fill: parent
            anchors.topMargin: root.offset
            anchors.bottomMargin: -root.offset

            active: root.opacity > 0

            sourceComponent: Item {
                id: visItem

                // Em silêncio (ou só com ruído de fundo, que o ganho automático do cava
                // amplifica) as barras descem pra zero e o FrameAnimation para. Antes ele
                // redesenhava a tela inteira a cada quadro sem mostrar barra nenhuma.
                readonly property real peak: {
                    let m = 0;
                    for (const v of Audio.cava.values)
                        m = Math.max(m, v);
                    return m;
                }
                property bool quiet: true
                readonly property var zeros: new Array(Math.max(0, Audio.cava.bars)).fill(0)

                onPeakChanged: quiet = quiet ? peak < 0.02 : peak < 0.008

                ServiceRef {
                    service: Audio.cava
                }

                VisualiserBars {
                    id: bars

                    readonly property real baseMargin: root.barExclusiveZone + root.visualiserSpacing

                    anchors.fill: parent
                    anchors.margins: Config.border.thickness
                    anchors.leftMargin: Config.bar.position === "left" ? (root.barExclusiveZone + root.fallbackMargin) : root.fallbackMargin
                    anchors.rightMargin: Config.bar.position === "right" ? (root.barExclusiveZone + root.fallbackMargin) : root.fallbackMargin
                    anchors.topMargin: Config.bar.position === "top" ? root.barExclusiveZone : Config.border.thickness
                    anchors.bottomMargin: Config.bar.position === "bottom" ? root.barExclusiveZone : (GlobalConfig.appearance.islands ? 0 : Config.border.thickness)

                    visible: Config.background.visualiser.renderer === "cpu"

                    values: visItem.quiet ? visItem.zeros : Audio.cava.values
                    primaryColor: Qt.alpha(Colours.palette.m3primary, 0.7)
                    secondaryColor: Qt.alpha(Colours.palette.m3inversePrimary, 0.7)
                    rounding: Tokens.rounding.medium * Config.background.visualiser.rounding
                    spacing: Tokens.spacing.extraSmall * Config.background.visualiser.spacing
                    animationDuration: Tokens.anim.durations.expressiveDefaultEffects

                    Behavior on anchors.leftMargin {
                        Anim {}
                    }
                    Behavior on anchors.rightMargin {
                        Anim {}
                    }
                    Behavior on anchors.topMargin {
                        Anim {}
                    }
                    Behavior on anchors.bottomMargin {
                        Anim {}
                    }
                }

                // Modo GPU: os valores viram uma textura N×1 que o shader desenha.
                // Só existe nesse modo (no modo CPU nada disso precisa rodar).
                Loader {
                    id: gpuLoader

                    anchors.fill: bars
                    active: root.rendererGpu

                    sourceComponent: Item {
                        function repaint(): void {
                            dataCanvas.requestPaint();
                        }

                        Canvas {
                            id: dataCanvas

                            visible: false
                            width: Math.max(1, bars.values.length)
                            height: 1

                            renderTarget: Canvas.Image
                            renderStrategy: Canvas.Cooperative

                            onPaint: {
                                const ctx = getContext("2d");
                                const vals = bars.displayValues;
                                const n = vals.length;
                                for (let i = 0; i < n; i++) {
                                    const b = vals[i];
                                    const q = b <= 0 ? 0 : b >= 1 ? 65025 : Math.round(b * 65025);
                                    ctx.fillStyle = Qt.rgba((q >> 8) / 255, (q & 255) / 255, 0, 1);
                                    ctx.fillRect(i, 0, 1, 1);
                                }
                                dataTexSource.scheduleUpdate();
                            }

                            Component.onCompleted: requestPaint()
                        }

                        ShaderEffectSource {
                            id: dataTexSource

                            sourceItem: dataCanvas
                            hideSource: true
                            smooth: false
                            live: false
                        }

                        ShaderEffect {
                            anchors.fill: parent

                            property variant dataTex: dataTexSource
                            property real itemWidth: width
                            property real itemHeight: height
                            property int barCount: dataCanvas.width
                            property real rounding: bars.rounding
                            property real spacing: bars.spacing
                            property color primaryColor: bars.primaryColor
                            property color secondaryColor: bars.secondaryColor
                            property real dpr: root.screen.devicePixelRatio

                            fragmentShader: "qrc:/shaders/visualiser.frag.qsb"
                        }
                    }
                }

                FrameAnimation {
                    // Em tela de 120 Hz+ redesenha a cada 2 quadros (~72 fps a 144 Hz): metade
                    // do trabalho, e o passo fica regular (não treme)
                    property real acc: 0

                    running: root.opacity > 0 && !bars.settled
                    onRunningChanged: acc = 0
                    onTriggered: {
                        acc += frameTime;
                        if (acc < 1 / 90)
                            return;
                        bars.advance(acc);
                        acc = 0;
                        if (root.rendererGpu)
                            gpuLoader.item?.repaint();
                    }
                }
            }
        }
    }

    Behavior on offset {
        Anim {}
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }
}
