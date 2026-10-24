import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components

// Área de configurações que abre/fecha com a setinha da janela (altura e opacidade animadas)
Item {
    id: root

    property bool expanded: false
    default property alias content: inner.data

    clip: true
    implicitWidth: expanded ? inner.implicitWidth : 0
    implicitHeight: expanded ? inner.implicitHeight : 0
    opacity: expanded ? 1 : 0
    visible: implicitHeight > 0.5

    Behavior on implicitHeight {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on implicitWidth {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on opacity {
        Anim {}
    }

    ColumnLayout {
        id: inner

        width: Math.max(root.width, implicitWidth)
        spacing: Tokens.spacing.medium
    }
}
