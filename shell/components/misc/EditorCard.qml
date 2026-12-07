import QtQuick
import QtQuick.Window
import QtQuick.Effects
import qs.components
import qs.components.effects
import qs.services

Item {
    id: root

    required property string monitor
    property bool paintBg: false
    property string bgImage: ""
    property bool snapshot: false
    readonly property bool snapping: snapshot && shrunk
    readonly property real textureScale: Math.min(1, Editor.cardScale(width, height) * (Window.window?.devicePixelRatio ?? 1) * 1.25)
    default property alias content: stage.data
    readonly property alias stage: stage
    readonly property alias area: cutoff
    readonly property var g: Editor.geometry(monitor, width, height)
    readonly property bool shrunk: g.p > 0

    anchors.fill: parent

    Loader {
        anchors.fill: parent
        active: root.paintBg && root.shrunk
        opacity: root.g.p

        sourceComponent: Item {
            Rectangle {
                anchors.fill: parent
                color: Editor.bgColor
            }

            Image {
                id: fundo

                anchors.fill: parent
                source: root.bgImage
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 960
                asynchronous: true
                visible: false
            }

            MultiEffect {
                anchors.fill: parent
                source: fundo
                blurEnabled: true
                blur: 1
                blurMax: 64
                saturation: 0.15
                brightness: -0.1
                autoPaddingEnabled: false
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Colours.palette.m3scrim, 0.3)
            }

            Elevation {
                x: cutoff.x
                y: cutoff.y
                width: cutoff.width
                height: cutoff.height
                radius: Editor.radiusValue
                level: 5
            }
        }
    }

    Item {
        id: cutoff

        x: root.g.x
        y: root.g.y
        width: root.width * root.g.s
        height: root.height * root.g.s
        layer.enabled: root.shrunk
        layer.effect: Mask {
            maskSource: mascara
        }

        ShaderEffectSource {
            anchors.fill: parent
            visible: root.snapping
            live: true
            hideSource: root.snapping
            sourceItem: root.snapping ? stage : null
            textureSize: Qt.size(Math.ceil(root.width * root.textureScale), Math.ceil(root.height * root.textureScale))
            smooth: true
            mipmap: true
        }
    }

    Item {
        id: stage

        parent: root.snapping ? root : cutoff
        width: root.width
        height: root.height
        transformOrigin: Item.TopLeft
        scale: root.snapping ? 1 : root.g.s
        z: -1
        visible: opacity > 0

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    Item {
        id: mascara

        x: cutoff.x
        y: cutoff.y
        width: cutoff.width
        height: cutoff.height
        visible: false
        layer.enabled: root.shrunk

        Rectangle {
            anchors.fill: parent
            radius: Editor.radiusValue * root.g.p
            color: "black"
        }
    }
}
