pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.settings

ColumnLayout {
    id: root

    required property string title
    required property PageNav nState
    readonly property var targetConfig: nState.targetConfig
    readonly property bool embedded: nState.embedded
    property bool isSubPage
    property bool scrollable: true
    property bool scrollLocked
    property Item viewport
    readonly property int cappedWidth: embedded ? width : Math.min(Tokens.sizes.nexus.maxContentWidth, width)
    readonly property Item flickable: embedded ? (viewport ?? plain) : scroller

    default property Item contentChild

    spacing: embedded ? 0 : Tokens.spacing.extraLargeIncreased

    MouseArea {
        z: 1
        visible: !root.embedded
        implicitWidth: header.implicitWidth
        implicitHeight: root.embedded ? 0 : header.implicitHeight - Layout.bottomMargin
        Layout.bottomMargin: root.embedded ? 0 : -scroller.topMargin
        onClicked: focus = true

        RowLayout {
            id: header

            spacing: Tokens.spacing.largeIncreased

            Loader {
                visible: active
                active: root.isSubPage && !root.embedded
                asynchronous: true
                sourceComponent: IconButton {
                    icon: "arrow_back"
                    font: Tokens.font.icon.medium
                    type: IconButton.Tonal
                    isRound: true
                    inactiveColour: Colours.tPalette.m3surfaceContainerHigh
                    inactiveOnColour: Colours.palette.m3onSurfaceVariant
                    onClicked: root.nState.closeSubPage()
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font: Tokens.font.title.large
                elide: Text.ElideRight
            }
        }
    }

    Item {
        id: plain

        readonly property real contentY: 0

        visible: root.embedded
        Layout.fillWidth: true
        Layout.fillHeight: !root.scrollable
        implicitHeight: root.scrollable ? (root.contentChild?.implicitHeight ?? 0) : (root.viewport?.height ?? 600)
        children: root.embedded && root.contentChild ? [root.contentChild] : []
    }

    VerticalFadeFlickable {
        id: scroller

        visible: !root.embedded
        interactive: root.scrollable && !root.scrollLocked
        Layout.fillWidth: true
        Layout.fillHeight: true

        Layout.topMargin: -topMargin
        topMargin: Tokens.padding.large
        bottomMargin: Tokens.padding.extraLarge

        contentHeight: root.scrollable ? (root.contentChild?.implicitHeight ?? 0) : height
        contentItem.children: !root.embedded && root.contentChild ? [root.contentChild] : []

        TapHandler {
            onTapped: scroller.focus = true
        }
    }
}
