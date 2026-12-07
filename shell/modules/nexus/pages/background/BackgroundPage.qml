import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.services
import qs.modules.nexus
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Background elements")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        NavRow {
            first: true
            visible: Features.on("widgets")
            icon: "widgets"
            text: Tr.tr("Widgets")
            subtext: Widgets.instancias.length === 0 ? Tr.tr("Add desktop widgets · Super+Alt+W") : Widgets.instancias.length === 1 ? Tr.tr("1 widget on desktop · Super+Alt+W") : Tr.tr("%1 widgets on desktop · Super+Alt+W").arg(Widgets.instancias.length)
            onClicked: {
                Widgets.openGallery("");
                Qt.callLater(() => WindowFactory.close());
            }
        }

        NavRow {
            first: !Features.on("widgets")
            icon: "schedule"
            text: Tr.tr("Desktop clock")
            subtext: Tr.tr("Eclipse, cookie or digital")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            icon: "lyrics"
            text: Tr.tr("Desktop lyrics")
            subtext: root.targetConfig.background.desktopLyrics.enabled ? Tr.tr("Enabled") : Tr.tr("Disabled")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            icon: "equalizer"
            text: Tr.tr("Background visualiser")
            subtext: root.targetConfig.background.visualiser.enabled ? Tr.tr("Enabled") : Tr.tr("Disabled")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            icon: "graphic_eq"
            text: Tr.tr("Wallpaper to the beat")
            subtext: Features.on("wallbeat") ? Tr.tr("Enabled") : Tr.tr("Disabled")
            onClicked: root.nState.openSubPage(5)
        }

        NavRow {
            last: true
            icon: "3d_rotation"
            text: Tr.tr("Parallax")
            subtext: Features.on("parallax") ? Tr.tr("Enabled") : Tr.tr("Disabled")
            onClicked: root.nState.openSubPage(6)
        }
    }
}
