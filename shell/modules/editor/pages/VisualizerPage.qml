import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.editor.parts
import qs.modules.editor.sections

InspectorPage {
    id: root

    readonly property var lyricsCfg: GlobalConfig.background.desktopLyrics
    readonly property var visCfg: GlobalConfig.background.visualiser
    readonly property var place: String(lyricsCfg.position || "bottom-center").split("-")

    function save(node: var, key: string, value: var): void {
        node[key] = value;
        GlobalConfig.save();
    }

    Group {
        title: Tr.tr("Visualizer")
        icon: "graphic_eq"

        OptionRow {
            main: true
            on: root.visCfg.enabled
            text: Tr.tr("Show the visualizer")
            subtext: Tr.tr("Reacts to the sound that is playing")

            StyledSwitch {
                checked: root.visCfg.enabled
                onToggled: root.save(root.visCfg, "enabled", checked)
            }
        }

        OptionRow {
            visible: root.visCfg.enabled
            text: Tr.tr("Blur behind")
            subtext: Tr.tr("Blurs the wallpaper under the bars")

            StyledSwitch {
                checked: root.visCfg.blur
                onToggled: root.save(root.visCfg, "blur", checked)
            }
        }
    }

    OptionGroups {
        visible: root.visCfg.enabled
        schema: Elements.schemas.visualizer
        values: Elements.vis
        write: (key, value) => Elements.set("visualizer", key, value)
    }
}
