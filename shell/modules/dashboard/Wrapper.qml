pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import qs.components
import qs.services
import qs.components.filedialog
import qs.utils
import qs.i18n

Item {
    id: root

    required property ScreenState screenState
    readonly property FileDialog facePicker: FileDialog {
        title: Tr.tr("Select a profile picture")
        filterLabel: Tr.tr("Image files")
        filters: Images.validImageExtensions
        onAccepted: path => {
            if (CUtils.copyFile(Qt.resolvedUrl(path), Qt.resolvedUrl(`${Paths.home}/.face`)))
                Quickshell.execDetached(["notify-send", "-a", "eclipse-shell", "-u", "low", "-h", `STRING:image-path:${path}`, Tr.tr("Profile picture changed"), Tr.tr("Profile picture changed to %1").arg(Paths.shortenHome(path))]);
            else
                Quickshell.execDetached(["notify-send", "-a", "eclipse-shell", "-u", "critical", Tr.tr("Unable to change profile picture"), Tr.tr("Failed to change profile picture to %1").arg(Paths.shortenHome(path))]);
        }
    }

    readonly property bool side: ShellExtras.dashEdge === "left" || ShellExtras.dashEdge === "right"
    property real maxHeight: 1000
    readonly property real nonAnimHeight: content.item?.nonAnimHeight ?? 0
    readonly property bool shouldBeActive: screenState.dashboard && Config.dashboard.enabled
    property real offsetScale: shouldBeActive ? 0 : 1

    visible: offsetScale < 1
    implicitHeight: content.implicitHeight
    implicitWidth: content.implicitWidth || 854
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    Loader {
        id: content

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom

        active: true

        sourceComponent: root.side ? sideComponent : fullComponent
    }

    Component {
        id: fullComponent

        Content {
            screenState: root.screenState
            facePicker: root.facePicker
        }
    }

    Component {
        id: sideComponent

        SideContent {
            screenState: root.screenState
            maxHeight: root.maxHeight
        }
    }
}
