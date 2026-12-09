pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services

// The top of the inspector, a small cousin of the category banner in Configurações:
// a wash of the page colour, a Material shape holding the page icon on the right, and
// the title on the left. The shape swings in when the page changes.
StyledClippingRect {
    id: root

    property string page
    property string icon
    property string eyebrow
    property string title
    property string text
    property bool canGoBack

    readonly property color tone: Editor.paint(page, "")
    readonly property color onTone: Editor.paint(page, "on")
    readonly property var shapes: [MaterialShape.Cookie12Sided, MaterialShape.Sunny, MaterialShape.Clover8Leaf, MaterialShape.SoftBurst, MaterialShape.Flower, MaterialShape.Cookie9Sided, MaterialShape.Puffy, MaterialShape.VerySunny]
    readonly property int seed: {
        let h = 0;
        for (let i = 0; i < page.length; i++)
            h = (h * 31 + page.charCodeAt(i)) % 9973;
        return h;
    }
    readonly property bool motion: !Settings.get("appearance.reducedMotion")
    property real spin: 0

    signal back

    Layout.fillWidth: true
    implicitHeight: Math.max(128, body.implicitHeight + Tokens.padding.large * 2)
    radius: Tokens.rounding.extraLarge
    color: Qt.alpha(tone, 0.08)

    Behavior on color {
        CAnim {}
    }

    // Only plays while the editor is on screen: a page change behind a closed editor
    // just snaps into place.
    onPageChanged: if (motion && Editor.shown)
        enter.restart()

    NumberAnimation {
        id: enter

        target: root
        property: "spin"
        from: -120
        to: 0
        duration: 900
        easing.type: Easing.OutBack
        easing.overshoot: 1.4
    }

    HoverHandler {
        id: hover
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop {
                position: 0
                color: Qt.alpha(root.tone, 0.14)
            }
            GradientStop {
                position: 0.7
                color: "transparent"
            }
        }
    }

    Item {
        id: art

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: -Tokens.padding.large
        width: 150
        height: 150

        MaterialShape {
            anchors.centerIn: parent
            implicitSize: 190
            shape: root.shapes[(root.seed + 3) % root.shapes.length]
            color: Qt.alpha(root.tone, 0.12)
            rotation: -root.spin * 0.5 + (hover.hovered && root.motion ? -12 : 0)

            Behavior on rotation {
                Anim {
                    type: Anim.DefaultSpatial
                }
            }
        }

        MaterialShape {
            anchors.centerIn: parent
            implicitSize: 96
            shape: root.shapes[root.seed % root.shapes.length]
            color: root.tone
            rotation: root.spin + (hover.hovered && root.motion ? 24 : 0)

            Behavior on rotation {
                Anim {
                    type: Anim.DefaultSpatial
                }
            }

            Behavior on color {
                CAnim {}
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: root.icon
            fill: 1
            fontStyle: Tokens.font.icon.large
            color: root.onTone
        }
    }

    ColumnLayout {
        id: body

        anchors.left: parent.left
        anchors.right: art.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tokens.padding.large
        anchors.rightMargin: Tokens.spacing.small
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.extraSmall
            spacing: Tokens.spacing.small

            IconButton {
                visible: root.canGoBack
                icon: "arrow_back"
                type: IconButton.Tonal
                onClicked: root.back()
            }

            StyledText {
                Layout.fillWidth: true
                text: root.eyebrow.toUpperCase()
                font: Tokens.font.label.medium
                color: root.tone
                elide: Text.ElideRight
            }
        }

        StyledText {
            Layout.fillWidth: true
            text: root.title
            font: Tokens.font.headline.small
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.text
            font: Tokens.font.body.small
            color: Colours.palette.m3onSurfaceVariant
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }
    }
}
