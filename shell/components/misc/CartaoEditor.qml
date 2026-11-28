import QtQuick
import QtQuick.Effects
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

// Embrulha o que uma janela desenha na tela inteira (wallpaper, widgets, relógio, barra e
// dock) e, com o editor aberto nessa tela, encolhe tudo para o cartão do editor (services/
// Editor.qml), com cantos arredondados. Fechado, é um Item comum do tamanho da tela.
Item {
    id: root

    required property string tela
    // a janela do wallpaper desenha o fundo da visão do editor: o wallpaper desfocado e
    // escurecido em volta do cartão, e a sombra do cartão
    property bool pintarFundo: false
    // imagem para o fundo desfocado (o wallpaper, ou a miniatura se for vídeo/cena)
    property string imagemFundo: ""
    // no editor com a camada Bloqueio o cartão mostra a prévia da tela de bloqueio (desenhada pela
    // janela dos widgets): o resto (wallpaper, barra, dock…) some do cartão
    property bool ocultarNoBloqueio: true
    readonly property bool oculto: ocultarNoBloqueio && Editor.noBloqueio && Editor.monitor === tela
    default property alias conteudo: dentro.data
    readonly property alias dentro: dentro
    readonly property alias area: corte
    readonly property var g: Editor.geometria(tela, width, height)
    readonly property bool encolhido: g.p > 0

    anchors.fill: parent

    // ---- fundo da visão do editor ----

    Loader {
        anchors.fill: parent
        active: root.pintarFundo && root.encolhido
        opacity: root.g.p

        sourceComponent: Item {
            Rectangle {
                anchors.fill: parent
                color: Editor.corFundo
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

            // sombra do cartão
            Elevation {
                x: corte.x
                y: corte.y
                width: corte.width
                height: corte.height
                radius: Editor.raio
                level: 5
            }
        }
    }

    // ---- o cartão ----

    Item {
        id: corte

        x: root.g.x
        y: root.g.y
        width: root.width * root.g.s
        height: root.height * root.g.s
        // cantos arredondados de verdade só enquanto encolhido (fora do editor, nada de camada)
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
            radius: Editor.raio * root.g.p
            color: "black"
        }
    }
}
