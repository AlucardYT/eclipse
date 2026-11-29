import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n

import QtQuick.Effects

CaelCard {
    id: root

    readonly property string escolhida: widgetInstance?.opcoes?.imagePath ?? ""
    readonly property string fonte: escolhida || Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)

    implicitWidth: 300
    implicitHeight: 300
    color: Colours.tPalette.m3surfaceContainer

    Image {
        id: img

        anchors.fill: parent
        anchors.margins: Tokens.padding.small
        source: root.fonte ? Qt.resolvedUrl(root.fonte) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 600
        visible: false
    }

    Rectangle {
        id: mascara

        anchors.fill: img
        radius: root.radius - Tokens.padding.small
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: img
        source: img
        maskEnabled: true
        maskSource: mascara
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    StateLayer {
        radius: root.radius
        color: Colours.palette.m3onSurface
        onClicked: seletor.open()
    }

    FileDialog {
        id: seletor

        title: Tr.tr("Choose a photo")
        filterLabel: Tr.tr("Images")
        filters: Images.validImageExtensions
        onAccepted: path => {
            if (root.widgetInstance)
                Widgets.definirOpcao(root.widgetInstance.id, "imagePath", path);
        }
    }
}
