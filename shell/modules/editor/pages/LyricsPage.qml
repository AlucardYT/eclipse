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

    function save(node: var, key: string, value: var): void {
        node[key] = value;
        GlobalConfig.save();
    }

    Group {
        title: Tr.tr("Lyrics")
        icon: "lyrics"

        OptionRow {
            main: true
            on: root.lyricsCfg.enabled
            text: Tr.tr("Show the lyrics")
            subtext: Tr.tr("Synced lyrics for what's playing")

            StyledSwitch {
                checked: root.lyricsCfg.enabled
                onToggled: root.save(root.lyricsCfg, "enabled", checked)
            }
        }

        OptionRow {
            visible: root.lyricsCfg.enabled
            text: Tr.tr("Over windows")
            subtext: Tr.tr("Stays visible on top of open apps")

            StyledSwitch {
                checked: root.lyricsCfg.overlay
                onToggled: root.save(root.lyricsCfg, "overlay", checked)
            }
        }
    }

    Group {
        visible: root.lyricsCfg.enabled
        title: Tr.tr("Position on screen")
        icon: "picture_in_picture"

        PositionGrid {
            value: root.lyricsCfg.position || "bottom-center"
            onPicked: position => root.save(root.lyricsCfg, "position", position)
        }
    }

    OptionGroups {
        visible: root.lyricsCfg.enabled
        schema: Elements.schemas.lyrics
        values: Elements.lyr
        write: (key, value) => Elements.set("lyrics", key, value)
    }

    LyricsOptions {
        Layout.fillWidth: true
        visible: root.lyricsCfg.enabled
    }
}
