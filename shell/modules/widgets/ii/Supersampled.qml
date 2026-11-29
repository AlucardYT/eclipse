import QtQuick
import qs.modules.widgets.ii

Item {
    id: root

    property real factor: 1
    readonly property real _f: Math.max(1, root.factor)

    default property alias content: holder.data

    Item {
        id: holder
        width: root.width * root._f
        height: root.height * root._f
        transformOrigin: Item.TopLeft
        scale: 1 / root._f
    }
}
