pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// The top of a category page: a banner in the page's own colour with a big shape
// holding its icon, a few numbers and a chip for every card, to jump straight there.
StyledClippingRect {
    id: root

    required property string category
    property var parts: []
    property int current: -1
    property bool chips: true
    // Small pills under the description: [{ icon, text }].
    property var stats: []

    readonly property var info: SettingsUi.category(category)
    // Everything below defaults to the category; the home page sets its own.
    property string eyebrow: (info.group ?? "").toUpperCase()
    property string heading: info.label ?? ""
    property string blurb: info.description ?? ""
    property string icon: info.icon ?? "settings"
    property int shape: -1
    property color tone: SettingsUi.accent
    property color onTone: SettingsUi.onAccent
    property bool editable

    signal edit
    readonly property bool showMonitor: Screens.screens.length > 1 && ["appearance", "desktop", "bar", "panels"].includes(category)
    readonly property var shapes: [MaterialShape.Cookie12Sided, MaterialShape.Sunny, MaterialShape.Clover8Leaf, MaterialShape.SoftBurst, MaterialShape.Flower, MaterialShape.Cookie9Sided, MaterialShape.Puffy, MaterialShape.VerySunny]
    readonly property int seed: {
        let h = 0;
        for (let i = 0; i < category.length; i++)
            h = (h * 31 + category.charCodeAt(i)) % 9973;
        return h;
    }
    readonly property bool motion: !Settings.get("appearance.reducedMotion")
    property real spin: 0

    signal jump(index: int)

    Layout.fillWidth: true
    implicitHeight: Math.max(body.implicitHeight + Tokens.padding.extraLarge * 2, 200)
    radius: Tokens.rounding.extraLarge
    // A little of the colour over the window surface: whatever the scheme does with
    // its containers, the text keeps the contrast it has on the surface.
    color: Qt.alpha(root.tone, 0.08)

    Component.onCompleted: if (motion)
        enter.start()
    onCategoryChanged: if (motion)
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

    // A wash of the page colour from the left.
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
        anchors.rightMargin: root.width > 900 ? Tokens.padding.extraLarge * 2 : -40
        width: 240
        height: 240
        opacity: root.width > 640 ? 1 : 0.35

        MaterialShape {
            visible: SettingsUi.heroShapes
            anchors.centerIn: parent
            implicitSize: 300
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
            implicitSize: SettingsUi.heroShapes ? 168 : 120
            shape: root.shape >= 0 ? root.shape : SettingsUi.heroShapes ? root.shapes[root.seed % root.shapes.length] : MaterialShape.Cookie9Sided
            color: root.tone
            rotation: root.spin + (hover.hovered && root.motion ? 24 : 0)

            Behavior on rotation {
                Anim {
                    type: Anim.DefaultSpatial
                }
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: root.icon
            fill: 1
            fontStyle: Tokens.font.icon.extraLarge
            scale: SettingsUi.heroShapes ? 1.7 : 1.3
            color: root.onTone
        }
    }

    IconButton {
        z: 1
        visible: root.editable
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Tokens.padding.medium
        icon: "edit"
        type: IconButton.Tonal
        onClicked: root.edit()
    }

    ColumnLayout {
        id: body

        anchors.left: parent.left
        anchors.right: root.width > 640 ? art.left : parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.large
        spacing: Tokens.spacing.small

        StyledText {
            visible: text !== ""
            text: root.eyebrow
            font: Tokens.font.label.large
            color: root.tone
        }

        StyledText {
            Layout.fillWidth: true
            text: root.heading
            font.family: Tokens.font.headline.medium.family
            font.pointSize: Tokens.font.headline.medium.pointSize * 1.6
            font.weight: Font.Medium
            color: Colours.palette.m3onSurface
            wrapMode: Text.WordWrap
            lineHeight: 0.9
        }

        StyledText {
            Layout.fillWidth: true
            text: root.blurb
            font: Tokens.font.body.large
            color: Colours.palette.m3onSurfaceVariant
            wrapMode: Text.WordWrap
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            spacing: Tokens.spacing.small

            Repeater {
                model: root.stats

                Stat {
                    required property var modelData

                    icon: modelData.icon
                    text: modelData.text
                }
            }

            MonitorTarget {
                visible: root.showMonitor
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.medium
            visible: root.chips && root.parts.length > 1
            spacing: Tokens.spacing.small

            Repeater {
                model: root.parts

                JumpChip {
                    required property var modelData
                    required property int index

                    icon: modelData.icon
                    text: modelData.label
                    active: index === root.current
                    onClicked: root.jump(index)
                }
            }
        }
    }

    component Stat: StyledRect {
        id: stat

        property string icon
        property string text

        implicitWidth: statRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 30
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surface, 0.45)

        Row {
            id: statRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: stat.icon
                fontStyle: Tokens.font.icon.small
                color: root.tone
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: stat.text
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurfaceVariant
            }
        }
    }
}
