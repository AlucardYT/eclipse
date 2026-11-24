import QtQuick
import QtQuick.Effects
import qs.services

RectangularShadow {
    id: root

    property Item target
    property point origin
    property real strength: 1

    x: origin.x + (target?.x ?? 0)
    y: origin.y + (target?.y ?? 0)
    width: target?.width ?? 0
    height: target?.height ?? 0
    radius: Math.min(target?.radius ?? 0, width / 2, height / 2)
    color: Qt.alpha(Sunrice.accentShadow.color, Sunrice.accentShadow.color.a * strength)
    blur: Sunrice.accentShadow.blur
    offset.y: Sunrice.accentShadow.offsetY
    visible: Sunrice.accentGlow && width > 0 && height > 0 && (target?.visible ?? false)
}
