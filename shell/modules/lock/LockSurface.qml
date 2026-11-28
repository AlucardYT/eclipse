pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.images
import qs.services
import qs.modules.widgets as WG

WlSessionLockSurface {
    id: root

    required property WlSessionLock lock
    required property Pam pam

    readonly property alias unlocking: unlockAnim.running
    readonly property real lockHeight: Math.min(root.screen?.width ?? 0, root.screen?.height ?? 0)
    readonly property bool isPortrait: (root.screen?.width ?? 0) < (root.screen?.height ?? 0)

    contentItem.Config.screen: screen.name
    contentItem.Tokens.screen: screen.name

    color: "transparent"

    Connections {
        function onUnlock(): void {
            unlockAnim.start();
        }

        target: root.lock
    }

    SequentialAnimation {
        id: unlockAnim

        ParallelAnimation {
            Anim {
                target: lockContent
                properties: "implicitWidth,implicitHeight"
                to: lockContent.size
            }
            Anim {
                target: lockBg
                property: "radius"
                to: lockContent.radius
            }
            Anim {
                target: content
                property: "scale"
                to: 0
            }
            Anim {
                target: content
                property: "opacity"
                to: 0
                type: Anim.StandardSmall
            }
            Anim {
                target: lockIcon
                property: "opacity"
                to: 1
                type: Anim.StandardLarge
            }
            Anim {
                target: background
                property: "opacity"
                to: 0
                type: Anim.StandardLarge
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: Tokens.anim.durations.small
                }
                Anim {
                    type: Anim.Standard
                    target: lockContent
                    property: "opacity"
                    to: 0
                }
            }
        }
        PropertyAction {
            target: root.lock
            property: "locked"
            value: false
        }
    }

    ParallelAnimation {
        id: initAnim

        running: true
        // depois da entrada o cartão segue o tamanho-alvo (o centro do modo livre pode crescer
        // quando as fontes e a foto terminam de carregar)
        onFinished: {
            lockContent.implicitWidth = Qt.binding(() => lockContent.alvoW);
            lockContent.implicitHeight = Qt.binding(() => lockContent.alvoH);
        }

        Anim {
            target: background
            property: "opacity"
            to: 1
            type: Anim.StandardLarge
        }
        SequentialAnimation {
            ParallelAnimation {
                Anim {
                    target: lockContent
                    property: "scale"
                    to: 1
                    type: Anim.FastSpatial
                }
                Anim {
                    target: lockContent
                    property: "rotation"
                    to: 360
                    duration: Tokens.anim.durations.expressiveFastSpatial
                    easing: Tokens.anim.standardAccel
                }
            }
            ParallelAnimation {
                Anim {
                    target: lockIcon
                    property: "rotation"
                    to: 360
                    easing: Tokens.anim.standardDecel
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: lockIcon
                    property: "opacity"
                    to: 0
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: content
                    property: "opacity"
                    to: 1
                }
                Anim {
                    target: content
                    property: "scale"
                    to: 1
                }
                Anim {
                    target: lockBg
                    property: "radius"
                    to: lockContent.Tokens.rounding.extraLarge * 1.5
                }
                Anim {
                    target: lockContent
                    property: "implicitWidth"
                    to: lockContent.alvoW
                }
                Anim {
                    target: lockContent
                    property: "implicitHeight"
                    to: lockContent.alvoH
                }
            }
        }
    }

    Item {
        id: background

        anchors.fill: parent
        opacity: 0

        // fundo com zoom, desfoque, saturação, brilho e forma (services/Bloqueio.qml)
        FundoBloqueio {
            anchors.fill: parent
            usarTela: !Config.lock.useWallpaper
            tela: root.screen
        }

        // widgets postos na tela de bloqueio pelo editor (camada "bloqueio")
        WG.WidgetsBloqueio {
            anchors.fill: parent
            tela: root.screen?.name ?? ""
        }
    }

    Item {
        id: lockContent

        readonly property int size: lockIcon.implicitHeight + Tokens.padding.large * 4
        readonly property int radius: size / 4 * Tokens.rounding.scale

        // Long/short axis of the lock surface relative to the monitor's short edge.
        // Portrait swaps which axis maps to width/height.
        readonly property real lockLong: root.lockHeight * Tokens.sizes.lock.heightMult * Tokens.sizes.lock.ratio
        readonly property real lockShort: root.lockHeight * Tokens.sizes.lock.heightMult
        // modo livre (Bloqueio.livre): só o centro (relógio, foto, senha); o resto vira widget
        readonly property real alvoW: Bloqueio.livre ? content.livreW + Tokens.padding.extraLargeIncreased : (root.isPortrait ? lockShort : lockLong)
        readonly property real alvoH: Bloqueio.livre ? content.livreH + Tokens.padding.extraLargeIncreased : (root.isPortrait ? lockLong : lockShort)

        anchors.centerIn: parent
        implicitWidth: size
        implicitHeight: size

        visible: Config.lock.enabled
        rotation: 180
        scale: 0

        StyledRect {
            id: lockBg

            anchors.fill: parent
            color: Colours.palette.m3surface
            radius: parent.radius
            opacity: Colours.transparency.enabled ? Colours.transparency.base : 1

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: 15
                shadowColor: Qt.alpha(Colours.palette.m3shadow, 0.7)
            }
        }

        MaterialIcon {
            id: lockIcon

            anchors.centerIn: parent
            text: "lock"
            fontStyle: Tokens.font.icon.builders.extraLarge.scale(4).weight(Font.Bold).build()
            rotation: 180
        }

        Content {
            id: content

            isPortrait: root.isPortrait
            lockHeight: root.lockHeight
            livre: Bloqueio.livre

            anchors.centerIn: parent
            width: lockContent.alvoW - Tokens.padding.extraLargeIncreased
            height: lockContent.alvoH - Tokens.padding.extraLargeIncreased

            lock: root
            opacity: 0
            scale: 0
        }
    }
}
