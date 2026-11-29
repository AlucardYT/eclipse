import QtQuick
import QtQuick.Effects
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

Item {
    id: root

    required property string tela
    property bool pintarFundo: false
    property string imagemFundo: ""
    property bool ocultarNoBloqueio: true
    readonly property bool oculto: ocultarNoBloqueio && Editor.noBloqueio && Editor.monitor === tela
    default property alias content: dentro.data
    readonly property alias dentro: dentro
    readonly property alias area: corte
    readonly property var g: Editor.geometry(tela, width, height)
    readonly property bool encolhido: g.p > 0

    anchors.fill: parent

    Loader {
        anchors.fill: parent
        active: root.pintarFundo && root.encolhido
        opacity: root.g.p

        sourceComponent: Item {
            Rectangle {
                anchors.fill: parent
                color: Editor.bgColor
            }

            Image {
                id: fundo

                anchors.fill: parent
                source: root.imagemFundo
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
                x: corte.x
                y: corte.y
                width: corte.width
                height: corte.height
                radius: Editor.radiusValue
                level: 5
            }
        }
    }

    Item {
        id: corte

        x: root.g.x
        y: root.g.y
        width: root.width * root.g.s
        height: root.height * root.g.s
        layer.enabled: root.encolhido
        layer.effect: Mask {
            maskSource: mascara
        }

        Item {
            id: dentro

            width: root.width
            height: root.height
            transformOrigin: Item.TopLeft
            scale: root.g.s
            opacity: root.oculto ? 0 : 1
            visible: opacity > 0

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }
    }

    Item {
        id: mascara

        x: corte.x
        y: corte.y
        width: corte.width
        height: corte.height
        visible: false
        layer.enabled: root.encolhido

        Rectangle {
            anchors.fill: parent
            radius: Editor.radiusValue * root.g.p
            color: "black"
        }
    }
}
