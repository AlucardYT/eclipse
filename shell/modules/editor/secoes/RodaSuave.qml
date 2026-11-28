import QtQuick
import qs.services

// Rolagem das seções do editor: um entalhe da roda anda 120 px, suave; touchpad segue o dedo.
// (o Hyprland manda pixelDelta de ~15 px também na roda, e o Flickable usava isso: rolagem lerda)
WheelHandler {
    id: root

    required property Flickable alvo
    property real destino: 0

    function irPara(y: real, animar: bool): void {
        const max = Math.max(0, alvo.contentHeight - alvo.height);
        destino = Math.max(0, Math.min(max, y));
        if (animar) {
            anim.to = destino;
            anim.restart();
        } else {
            anim.stop();
            alvo.contentY = destino;
        }
    }

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    orientation: Qt.Vertical
    onWheel: event => {
        const entalhe = event.angleDelta.y !== 0 && event.angleDelta.y % 120 === 0;
        if (!entalhe && event.pixelDelta.y !== 0)
            return irPara(alvo.contentY - event.pixelDelta.y, false);
        irPara((anim.running ? destino : alvo.contentY) - event.angleDelta.y, true);
    }

    property NumberAnimation anim: NumberAnimation {
        target: root.alvo
        property: "contentY"
        duration: Math.round(220 * Sunrice.motion.spatialScale)
        easing.type: Easing.OutCubic
    }
}
