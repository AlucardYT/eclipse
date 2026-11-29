import QtQuick
import qs.modules.widgets.ii

Item {
    id: root

    default property alias surfaces: holder.data
    readonly property bool shadows: Config.options.background.widgets.enableShadows ?? true

    Item {
        id: holder
        anchors.fill: parent
        visible: !root.shadows
    }

    StyledDropShadow {
        target: holder
        visible: root.shadows
    }
}
