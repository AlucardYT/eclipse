pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.widgets
import qs.services
import qs.utils
import qs.i18n

// Capa do player num retângulo arredondado (ou círculo com raio = metade), com ícone sem capa.
Item {
    id: root

    property real raio: Tokens.rounding.large
    readonly property string url: Players.active?.trackArtUrl ?? ""

    StyledRect {
        anchors.fill: parent
        radius: root.raio
        color: Colours.layer(Colours.palette.m3surfaceContainerHighest, 2)

        MaterialIcon {
            anchors.centerIn: parent
            visible: img.status !== Image.Ready
            text: "music_note"
            color: Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.size(Math.max(1, parent.width * 0.35)).build()
        }
    }

    Image {
        id: img

        anchors.fill: parent
        source: root.url
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 400
        visible: false
    }

    Rectangle {
        id: mascara

        anchors.fill: parent
        radius: root.raio
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        visible: img.status === Image.Ready
        source: img
        maskEnabled: true
        maskSource: mascara
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
