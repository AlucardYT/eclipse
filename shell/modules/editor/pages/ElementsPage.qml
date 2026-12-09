import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.editor.parts

InspectorPage {
    id: root

    readonly property var lyricsCfg: GlobalConfig.background.desktopLyrics
    readonly property var visCfg: GlobalConfig.background.visualiser

    function save(node: var, key: string, value: var): void {
        node[key] = value;
        GlobalConfig.save();
    }

    Group {
        title: Tr.tr("On the wallpaper")
        icon: "wallpaper"

        NavItem {
            icon: "graphic_eq"
            text: Tr.tr("Visualizer")
            subtext: root.visCfg.enabled ? Tr.tr("On") : Tr.tr("Off")
            onClicked: Editor.show("visualizer")
        }

        NavItem {
            icon: "lyrics"
            text: Tr.tr("Lyrics")
            subtext: root.lyricsCfg.enabled ? Tr.tr("On") : Tr.tr("Off")
            onClicked: Editor.show("lyrics")
        }
    }

    Group {
        title: Tr.tr("Effects")
        icon: "auto_fix_high"

        NavItem {
            icon: "graphic_eq"
            text: Tr.tr("Wallpaper to the beat")
            subtext: Features.on("wallbeat") ? Tr.tr("On") : Tr.tr("Off")
            onClicked: Editor.show("wallbeat")
        }

        NavItem {
            icon: "3d_rotation"
            text: Tr.tr("Parallax")
            subtext: Features.on("parallax") ? Tr.tr("On") : Tr.tr("Off")
            onClicked: Editor.show("parallax")
        }
    }
}
