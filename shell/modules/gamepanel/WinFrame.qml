import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

Card {
    id: root

    required property string winId
    property bool pinnedView: false
    property bool shown: true
    property int enterDelay: 0
    property real appear: pinnedView ? 1 : 0
    readonly property bool expanded: !!saved.expanded
    readonly property bool dragging: dragArea.drag.active
    property real areaWidth: 1920
    property real areaHeight: 1080

    readonly property var def: GamePanel.windowDefs[winId] ?? { title: winId, icon: "web_asset", fx: 0.5, fy: 0.5 }
    readonly property var saved: GamePanelConfig.win(winId)
    readonly property bool pinned: !!saved.pinned
    readonly property bool bare: pinnedView && !!def.bare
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
                    GamePanelConfig.setWin(root.winId, root.centerAnchor ? { cx: Math.round(root.x + root.width / 2), y: Math.round(root.y) } : { x: Math.round(root.x), y: Math.round(root.y) });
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

            IconButton {
                visible: !root.pinnedView && !!root.def.expandable
                icon: "expand_more"
                type: IconButton.Text
                isToggle: true
                checked: root.expanded
                label.rotation: root.expanded ? 180 : 0
                onClicked: GamePanelConfig.setWin(root.winId, { expanded: !root.expanded })

                Behavior on label.rotation {
                    Anim {
                        type: Anim.DefaultSpatial
                    }
                }
            }

            IconButton {
                visible: !root.pinnedView
                icon: "push_pin"
                type: IconButton.Text
                isToggle: true
                checked: root.pinned
                onClicked: GamePanelConfig.setWin(root.winId, { pinned: !root.pinned })
            }

            IconButton {
                visible: !root.pinnedView
                icon: "close"
                type: IconButton.Text
                onClicked: GamePanelConfig.setWin(root.winId, { open: false, pinned: false })
            }
        }
    }

    Loader {
        id: body

        anchors.top: header.bottom
        anchors.left: root.centerAnchor ? undefined : parent.left
        anchors.horizontalCenter: root.centerAnchor ? parent.horizontalCenter : undefined
        anchors.leftMargin: root.bare ? 0 : Tokens.padding.large
        source: `windows/${({ clipes: "Clips", desempenho: "Performance", gravar: "Record", mira: "Crosshair", musica: "Music", relogio: "Clock" })[root.winId] ?? root.winId.charAt(0).toUpperCase() + root.winId.slice(1)}Win.qml`
    }
}
