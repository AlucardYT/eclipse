pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse
import Eclipse.Config
import qs.components.rows
import qs.services
import qs.utils
import qs.modules.settings.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Wallpaper")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        NavRow {
            first: true
            icon: "photo_library"
            text: Tr.tr("All wallpapers")
            subtext: Tr.tr("Folders, filters and your own images")
            disabled: !Config.background.wallpaperEnabled
            onClicked: root.nState.openSubPage(1)
        }

        NavRow {
            last: !saveRow.visible
            icon: "palette"
            text: Tr.tr("Color scheme")
            subtext: Tr.tr("Scheme, variant and custom palettes")
            onClicked: root.nState.openSubPage(3)
        }

        RowButton {
            id: saveRow

            last: true
            visible: Config.background.wallpaperEnabled && Config.background.wallpaperRecolor
            icon: "save"
            text: Tr.tr("Save Recolored")
            subtext: "~/Downloads/recolored_wallpaper.png"
            onClicked: {
                const bgWin = ShellState.componentsFor(root.nState.screen).background;
                if (bgWin && bgWin.wallpaperLoader && bgWin.wallpaperLoader.item && bgWin.wallpaperLoader.item.current) {
                    const path = Paths.home + "/Downloads/recolored_wallpaper.png";
                    CUtils.saveItem(bgWin.wallpaperLoader.item.current, "file://" + path, function () {
                        Notifs.sendToast(Tr.tr("Wallpaper saved"), Tr.tr("Saved to %1").arg("~/Downloads/recolored_wallpaper.png"), "image", null, null);
                    });
                }
            }
        }
    }
}
