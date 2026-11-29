import QtQuick
import qs.services

WheelHandler {
    id: root

    required property Flickable goal
    property real destino: 0

    function goTo(y: real, animate: bool): void {
        const max = Math.max(0, goal.contentHeight - goal.height);
        destino = Math.max(0, Math.min(max, y));
        if (animate) {
            anim.to = destino;
            anim.restart();
        } else {
            anim.stop();
            goal.contentY = destino;
        }
    }

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    orientation: Qt.Vertical
    onWheel: event => {
        const notch = event.angleDelta.y !== 0 && event.angleDelta.y % 120 === 0;
        if (!notch && event.pixelDelta.y !== 0)
            return goTo(goal.contentY - event.pixelDelta.y, false);
        goTo((anim.running ? destino : goal.contentY) - event.angleDelta.y, true);
    }

    property NumberAnimation anim: NumberAnimation {
        target: root.goal
        property: "contentY"
        duration: Math.round(220 * Sunrice.motion.spatialScale)
        easing.type: Easing.OutCubic
    }
}
