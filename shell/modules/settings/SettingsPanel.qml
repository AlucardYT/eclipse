pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Eclipse.Blobs
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property ShellScreen screen

    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surface
    border.width: 1
    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.7)
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (SettingsUi.query !== "")
                SettingsUi.query = "";
            else if (SettingsUi.stack.length > 0)
                SettingsUi.pop();
            else if (SettingsUi.confirmFeature !== "")
                SettingsUi.confirmFeature = "";
            else
                SettingsUi.close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Slash || (event.key === Qt.Key_F && event.modifiers & Qt.ControlModifier)) {
            rail.focusSearch();
            event.accepted = true;
        } else if (event.text.length === 1 && event.text.trim() !== "" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            rail.focusSearch();
            SettingsUi.query += event.text;
            event.accepted = true;
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            SettingsUi.customising = false;
            root.forceActiveFocus();
        }
    }

    // What sits behind the pages: nothing, an aurora in the page colour, or the
    // wallpaper, blurred and dimmed. Nothing here moves unless the page changes.
    StyledClippingRect {
        z: -2
        anchors.fill: parent
        radius: root.radius
        color: "transparent"

        Item {
            id: aurora

            anchors.fill: parent
            visible: SettingsUi.backdrop === "aurora"

            readonly property int seed: {
                const id = SettingsUi.tintPage;
                let h = 7;
                for (let i = 0; i < id.length; i++)
                    h = (h * 31 + id.charCodeAt(i)) % 997;
                return h;
            }

            Glow {
                size: aurora.width * 0.75
                x: aurora.width * (0.45 + (aurora.seed % 7) / 30) - size / 2
                y: -size * (0.42 + (aurora.seed % 5) / 40)
                tint: SettingsUi.accent
                strength: 0.34
            }

            Glow {
                size: aurora.width * 0.6
                x: aurora.width * (0.95 - (aurora.seed % 4) / 20) - size / 2
                y: aurora.height * (0.55 + (aurora.seed % 3) / 12) - size / 2
                tint: SettingsUi.shade(Colours.palette.m3tertiary, SettingsUi.tintPage)
                strength: 0.22
            }

            Glow {
                size: aurora.width * 0.5
                x: aurora.width * (0.2 + (aurora.seed % 6) / 25) - size / 2
                y: aurora.height - size * 0.35
                tint: SettingsUi.shade(Colours.palette.m3secondary, SettingsUi.tintPage)
                strength: 0.18
            }
        }

        Loader {
            anchors.fill: parent
            active: SettingsUi.backdrop === "wallpaper" && Wallpapers.actualCurrent !== ""

            sourceComponent: Item {
                Image {
                    id: wallImage

                    anchors.fill: parent
                    source: `file://${Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)}`
                    sourceSize.width: 480
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: false
                }

                MultiEffect {
                    anchors.fill: parent
                    source: wallImage
                    blurEnabled: true
                    blur: 1
                    blurMax: 48
                    saturation: 0.2
                    opacity: wallImage.status === Image.Ready ? 1 : 0

                    Behavior on opacity {
                        Anim {}
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(Colours.palette.m3surface, 0.5)
                }
            }
        }
    }

    component Glow: Shape {
        id: glow

        property real size
        property color tint
        property real strength

        width: size
        height: size
        preferredRendererType: Shape.CurveRenderer

        Behavior on x {
            Anim {
                type: Anim.EmphasizedLarge
            }
        }

        Behavior on y {
            Anim {
                type: Anim.EmphasizedLarge
            }
        }

        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: glow.size / 2
                centerY: glow.size / 2
                centerRadius: glow.size / 2
                focalX: glow.size / 2
                focalY: glow.size / 2

                GradientStop {
                    position: 0
                    color: Qt.alpha(glow.tint, glow.strength)

                    Behavior on color {
                        CAnim {}
                    }
                }
                GradientStop {
                    position: 1
                    color: Qt.alpha(glow.tint, 0)
                }
            }

            PathAngleArc {
                centerX: glow.size / 2
                centerY: glow.size / 2
                radiusX: glow.size / 2
                radiusY: glow.size / 2
                startAngle: 0
                sweepAngle: 360
            }
        }
    }

    Rail {
        id: rail

        narrow: root.width < 1000
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
    }

    BlobGroup {
        id: frame

        smoothing: Tokens.rounding.medium
        color: Colours.tPalette.m3surfaceContainerLow
    }

    BlobInvertedRect {
        z: -1
        anchors.fill: parent
        group: frame
        opacity: frame.color.a
        radius: Tokens.rounding.large
        borderLeft: rail.width
        borderRight: Tokens.padding.medium
        borderTop: Tokens.padding.medium
        borderBottom: Tokens.padding.medium
    }

    BlobRect {
        id: closeTab

        z: -1

        anchors.right: parent.right
        anchors.top: parent.top
        group: frame
        opacity: frame.color.a
        radius: Tokens.rounding.medium
        implicitWidth: tabButtons.implicitWidth + Tokens.padding.extraSmall * 2
        implicitHeight: tabButtons.implicitHeight + Tokens.padding.extraSmall
    }

    Row {
        id: tabButtons

        z: 2
        anchors.centerIn: closeTab

        IconButton {
            icon: "palette"
            type: IconButton.Text
            label.fill: SettingsUi.customising ? 1 : 0
            inactiveOnColour: SettingsUi.customising || hovered ? SettingsUi.accent : Colours.palette.m3onSurfaceVariant
            stateLayer.opacity: 0
            onClicked: SettingsUi.customising = !SettingsUi.customising
        }

        CloseButton {
            id: closeBtn
        }
    }

    component CloseButton: IconButton {
        icon: "close"
        type: IconButton.Text
        label.fill: 0
        inactiveOnColour: hovered ? Colours.palette.m3error : Colours.palette.m3onSurfaceVariant
        stateLayer.opacity: 0
        label.scale: pressed ? 0.8 : 1
        onClicked: SettingsUi.close()

        Behavior on label.scale {
            Anim {}
        }
    }

    Item {
        id: body

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: rail.right
        anchors.right: parent.right
        anchors.margins: Tokens.padding.medium
        anchors.leftMargin: 0
        clip: true

        RowLayout {
            id: top

            readonly property bool own: !!page.item?.ownHeader && SettingsUi.query.trim() === ""

            visible: !sub.visible && !own
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Tokens.padding.extraLarge
            anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
            anchors.rightMargin: Tokens.padding.extraLarge
            spacing: Tokens.spacing.extraLarge

            PageHeader {
                eyebrow: page.item?.eyebrow ?? ""
                title: page.item?.title ?? ""

                MonitorTarget {
                    visible: Screens.screens.length > 1 && SettingsUi.query.trim() === "" && ["appearance", "desktop", "bar", "panels"].includes(SettingsUi.page)
                }
            }
        }

        Loader {
            id: page

            visible: !sub.visible
            anchors.top: top.own ? parent.top : top.bottom
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: top.own ? 0 : Tokens.padding.large
            clip: true
            opacity: 1
            transform: Translate {
                id: shift
            }

            sourceComponent: SettingsUi.query.trim() !== "" ? resultsPage : SettingsUi.page === "home" ? homePage : SettingsUi.page === "modules" ? modulesPage : categoryPage

            onSourceComponentChanged: enter.restart()

            Connections {
                target: SettingsUi

                function onPageChanged(): void {
                    enter.restart();
                }
            }

            ParallelAnimation {
                id: enter

                Anim {
                    target: page
                    property: "opacity"
                    from: 0
                    to: 1
                    type: Anim.DefaultEffects
                }
                Anim {
                    target: shift
                    property: "y"
                    from: 16
                    to: 0
                    type: Anim.DefaultSpatial
                }
            }
        }
    }

    SubPageView {
        id: sub

        z: 1
        anchors.fill: body
        visible: SettingsUi.stack.length > 0 && SettingsUi.query.trim() === ""
    }

    // The palette button: how this window looks, changed on the spot.
    StyledRect {
        id: customiser

        z: 3
        anchors.top: closeTab.bottom
        anchors.right: parent.right
        anchors.topMargin: Tokens.spacing.small
        anchors.rightMargin: Tokens.padding.medium
        width: Math.min(460, root.width * 0.42)
        implicitHeight: custCol.implicitHeight + Tokens.padding.large * 2
        radius: Tokens.rounding.extraLarge
        color: Colours.palette.m3surfaceContainer
        border.width: 1
        border.color: Qt.alpha(SettingsUi.accent, 0.35)
        opacity: SettingsUi.customising ? 1 : 0
        visible: opacity > 0
        scale: SettingsUi.customising ? 1 : 0.9
        transformOrigin: Item.TopRight

        Behavior on opacity {
            Anim {
                type: Anim.FastEffects
            }
        }

        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: custCol

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                ShapeIcon {
                    size: 40
                    icon: "palette"
                    on: true
                    accent: SettingsUi.accent
                    ink: SettingsUi.onAccent
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        text: Tr.tr("Make it yours")
                        font: Tokens.font.title.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("How this window looks. Changes show right away.")
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                        wrapMode: Text.WordWrap
                    }
                }

                IconButton {
                    icon: "close"
                    type: IconButton.Text
                    onClicked: SettingsUi.customising = false
                }
            }

            SettingGrid {
                minCell: 1000
                entries: Settings.schema.filter(e => e.feature === "settings" && e.group === "This window")
            }

            TextButton {
                Layout.alignment: Qt.AlignRight
                text: Tr.tr("Theme colors and wallpaper")
                type: TextButton.Text
                onClicked: {
                    SettingsUi.customising = false;
                    SettingsUi.go("appearance");
                }
            }
        }
    }

    Component {
        id: homePage

        HomePage {
            screen: root.screen
        }
    }

    Component {
        id: modulesPage

        ModulesPage {}
    }

    Component {
        id: categoryPage

        CategoryPage {
            category: SettingsUi.page
        }
    }

    Component {
        id: resultsPage

        SearchResults {
            onPicked: root.forceActiveFocus()
        }
    }
}
