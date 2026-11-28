import QtQuick
import QtQuick.Effects
import Quickshell
import Eclipse.Config
import qs.components
import qs.services

// A tela de bloqueio desenhada sem bloquear nada (para o editor): o mesmo fundo e o mesmo
// cartão central do LockSurface, com os componentes de verdade (relógio, foto, clima, fetch,
// mídia, recursos, notificações) e a senha trocada por uma pílula parada (Center.previa).
Item {
    id: root

    property ShellScreen tela: null

    readonly property real lockHeight: Math.min(width, height)
    readonly property bool isPortrait: width < height
    readonly property real lockLong: lockHeight * Tokens.sizes.lock.heightMult * Tokens.sizes.lock.ratio
    readonly property real lockShort: lockHeight * Tokens.sizes.lock.heightMult
    readonly property real alvoW: Bloqueio.livre ? content.livreW + Tokens.padding.extraLargeIncreased : (isPortrait ? lockShort : lockLong)
    readonly property real alvoH: Bloqueio.livre ? content.livreH + Tokens.padding.extraLargeIncreased : (isPortrait ? lockLong : lockShort)

    FundoBloqueio {
        anchors.fill: parent
        tela: root.tela
    }

    Item {
        id: cartao

        anchors.centerIn: parent
        width: root.alvoW
        height: root.alvoH
        visible: Config.lock.enabled

        StyledRect {
            anchors.fill: parent
            color: Colours.palette.m3surface
            radius: Tokens.rounding.extraLarge * 1.5
            opacity: Colours.transparency.enabled ? Colours.transparency.base : 1

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: 15
                shadowColor: Qt.alpha(Colours.palette.m3shadow, 0.7)
            }
        }

        Content {
            id: content

            anchors.centerIn: parent
            width: root.alvoW - Tokens.padding.extraLargeIncreased
            height: root.alvoH - Tokens.padding.extraLargeIncreased
            lock: null
            isPortrait: root.isPortrait
            lockHeight: root.lockHeight
            livre: Bloqueio.livre
            previa: true
            enabled: false
        }
    }
}
