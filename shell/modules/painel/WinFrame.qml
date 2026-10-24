import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Moldura das janelas do painel: barra arrastável, fixar e fechar; posição salva no JSON.
// pinnedView = desenhada na camada fixada (painel fechado): sem barra de título nem arraste;
// janelas "bare" (GIF) ficam também sem fundo, só o conteúdo solto em cima do jogo (como no end-4).
Card {
    id: root

    required property string winId
    property bool pinnedView: false
    // visível (entra/sai com escala + opacidade); enterDelay faz a cascata ao abrir o painel
    property bool shown: true
    property int enterDelay: 0
    property real appear: pinnedView ? 1 : 0
    readonly property bool expanded: !!saved.expanded
    readonly property bool dragging: dragArea.drag.active
    // área onde a janela pode ficar (tamanho da tela)
    property real areaWidth: 1920
    property real areaHeight: 1080

    readonly property var def: Painel.windowDefs[winId] ?? { title: winId, icon: "web_asset", fx: 0.5, fy: 0.5 }
    readonly property var saved: PainelConfig.win(winId)
    readonly property bool pinned: !!saved.pinned
    readonly property bool bare: pinnedView && !!def.bare
    // centerAnchor (GIF): a posição salva é o meio de cima, então mudar o tamanho cresce para os
    // dois lados e a janela aberta e a fixada (larguras diferentes) ficam no mesmo lugar
    readonly property bool centerAnchor: !!def.centerAnchor
    readonly property real homeX: centerAnchor ? clampX((saved.cx ?? ((saved.x ?? def.fx * areaWidth) + width / 2)) - width / 2) : clampX(saved.x ?? def.fx * areaWidth)
    readonly property real homeY: clampY(saved.y ?? def.fy * areaHeight)

    function clampX(v: real): real {
        return Math.max(0, Math.min(areaWidth - width, v));
    }

    function clampY(v: real): real {
        return Math.max(0, Math.min(areaHeight - height, v));
    }

    function rebind(): void {
        x = Qt.binding(() => homeX);
        y = Qt.binding(() => homeY);
    }

    x: homeX
    y: homeY
    z: dragging ? 10 : 0
    opacity: appear
    scale: (0.9 + 0.1 * appear) * (dragging ? 1.03 : 1)
    transformOrigin: Item.Center

    Component.onCompleted: {
        if (!pinnedView)
            enterTimer.start();
    }

    Timer {
        id: enterTimer

        interval: Math.max(1, root.enterDelay)
        onTriggered: root.appear = Qt.binding(() => root.shown ? 1 : 0)
    }

    Behavior on appear {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on scale {
        Anim {
            type: Anim.FastSpatial
        }
    }

    // posição anima quando muda sozinha (restaurar posições, tela menor); arrastando segue o mouse
    Behavior on x {
        enabled: !root.dragging && !root.pinnedView && root.appear >= 1

        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on y {
        enabled: !root.dragging && !root.pinnedView && root.appear >= 1

        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on implicitWidth {
        enabled: !root.pinnedView

        Anim {}
    }
    radius: Tokens.rounding.large
    color: bare ? "transparent" : Colours.tPalette.m3surface
    elevated: !bare
    implicitWidth: bare ? body.implicitWidth : pinnedView ? body.implicitWidth + Tokens.padding.large * 2 : Math.max(240, body.implicitWidth + Tokens.padding.large * 2, titleText.implicitWidth + (def.expandable ? 180 : 140))
    implicitHeight: header.height + body.implicitHeight + (bare ? 0 : Tokens.padding.large)

    Item {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        visible: !root.pinnedView
        // GIF solto guarda o espaço da barra para não pular ao abrir/fechar o painel
        height: root.pinnedView && !root.bare ? Tokens.padding.large : 44

        MouseArea {
            id: dragArea

            anchors.fill: parent
            enabled: !root.pinnedView
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            drag.target: root
            drag.minimumX: 0
            drag.minimumY: 0
            drag.maximumX: root.areaWidth - root.width
            drag.maximumY: root.areaHeight - root.height
            drag.threshold: 2
            onReleased: {
                if (root.x !== root.homeX || root.y !== root.homeY)
                    PainelConfig.setWin(root.winId, root.centerAnchor ? { cx: Math.round(root.x + root.width / 2), y: Math.round(root.y) } : { x: Math.round(root.x), y: Math.round(root.y) });
                root.rebind();
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.large
            anchors.rightMargin: Tokens.padding.small
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: root.def.icon
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                id: titleText

                Layout.fillWidth: true
                text: root.def.title
                font: Tokens.font.label.large
                elide: Text.ElideRight
            }

            // setinha: mostra/esconde as configurações da janela
            StyledRect {
                id: chevron

                visible: !root.pinnedView && !!root.def.expandable
                implicitWidth: 32
                implicitHeight: 32
                radius: Tokens.rounding.full
                color: root.expanded ? Colours.palette.m3secondaryContainer : "transparent"

                StateLayer {
                    radius: chevron.radius
                    color: Colours.palette.m3onSurface
                    onClicked: PainelConfig.setWin(root.winId, { expanded: !root.expanded })
                }

                MaterialIcon {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1
                    text: "expand_more"
                    rotation: root.expanded ? 180 : 0
                    color: root.expanded ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    fontStyle: Tokens.font.icon.medium

                    Behavior on rotation {
                        Anim {
                            type: Anim.DefaultSpatial
                        }
                    }
                }
            }

            IconButton {
                visible: !root.pinnedView
                icon: "push_pin"
                type: IconButton.Text
                isToggle: true
                checked: root.pinned
                onClicked: PainelConfig.setWin(root.winId, { pinned: !root.pinned })
            }

            IconButton {
                visible: !root.pinnedView
                icon: "close"
                type: IconButton.Text
                onClicked: PainelConfig.setWin(root.winId, { open: false, pinned: false })
            }
        }
    }

    Loader {
        id: body

        anchors.top: header.bottom
        anchors.left: root.centerAnchor ? undefined : parent.left
        anchors.horizontalCenter: root.centerAnchor ? parent.horizontalCenter : undefined
        anchors.leftMargin: root.bare ? 0 : Tokens.padding.large
        source: `windows/${root.winId.charAt(0).toUpperCase()}${root.winId.slice(1)}Win.qml`
    }
}
