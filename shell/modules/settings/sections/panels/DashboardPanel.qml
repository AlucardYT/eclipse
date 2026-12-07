pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import M3Shapes
import qs.components.rows
import qs.components.controls
import qs.modules.settings.common
import qs.modules.gamepanel
import qs.services
import qs.i18n

PageBase {
    id: root

    readonly property list<MenuItem> shapeItems: [
        MenuItem {
            value: MaterialShape.Circle
            text: Tr.tr("Circle")
        },
        MenuItem {
            value: MaterialShape.Square
            text: Tr.tr("Square")
        },
        MenuItem {
            value: MaterialShape.Pill
            text: Tr.tr("Pill")
        },
        MenuItem {
            value: MaterialShape.Diamond
            text: Tr.tr("Diamond")
        },
        MenuItem {
            value: MaterialShape.ClamShell
            text: Tr.tr("Clam Shell")
        },
        MenuItem {
            value: MaterialShape.Pentagon
            text: Tr.tr("Pentagon")
        },
        MenuItem {
            value: MaterialShape.Gem
            text: Tr.tr("Gem")
        },
        MenuItem {
            value: MaterialShape.Cookie4Sided
            text: Tr.tr("Cookie 4-Sided")
        },
        MenuItem {
            value: MaterialShape.Cookie6Sided
            text: Tr.tr("Cookie 6-Sided")
        },
        MenuItem {
            value: MaterialShape.Cookie7Sided
            text: Tr.tr("Cookie 7-Sided")
        },
        MenuItem {
            value: MaterialShape.Cookie9Sided
            text: Tr.tr("Cookie 9-Sided")
        },
        MenuItem {
            value: MaterialShape.Cookie12Sided
            text: Tr.tr("Cookie 12-Sided")
        }
    ]

    readonly property list<MenuItem> mediaPresetItems: [
        MenuItem {
            property var preset: ({ mediaBgShapes: false, mediaVisualiser: true, mediaVisualiserBars: 16, mediaCoverRotate: false, mediaWavyProgress: false, mediaLyricGlow: false, mediaShowLyrics: true })
            text: Tr.tr("Lightweight")
        },
        MenuItem {
            property var preset: ({ mediaBgShapes: true, mediaVisualiser: true, mediaVisualiserBars: 24, mediaCoverRotate: true, mediaWavyProgress: true, mediaLyricGlow: true, mediaShowLyrics: true })
            text: Tr.tr("Full")
        },
        MenuItem {
            property var preset: ({ mediaBgShapes: false, mediaVisualiser: false, mediaCoverRotate: false, mediaWavyProgress: false, mediaLyricGlow: false, mediaShowLyrics: true })
            text: Tr.tr("Minimal")
        }
    ]

    title: Tr.tr("Dashboard")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            text: Tr.tr("Media tab")
        }

        SelectRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Preset")
            subtext: Tr.tr("Adjusts all effects at once")
            fallbackIcon: "tune"
            fallbackText: Tr.tr("Custom")
            active: {
                const e = ShellExtras;
                for (let i = 0; i < root.mediaPresetItems.length; i++) {
                    const p = root.mediaPresetItems[i].preset;
                    if (Object.keys(p).every(k => e[k] === p[k]))
                        return root.mediaPresetItems[i];
                }
                return null;
            }
            menuItems: root.mediaPresetItems
            onSelected: item => {
                const p = item.preset;
                for (const k of Object.keys(p))
                    ShellExtras[k] = p[k];
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Song alert")
            subtext: Tr.tr("Show the song title when the track changes")
            checked: GamePanelConfig.button("musicaTopo")
            onToggled: GamePanelConfig.setButton("musicaTopo", checked)
        }

        SectionHeader {
            text: Tr.tr("Weather")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Weather location")
            subtext: Tr.tr("Show the location in the weather tab")
            configNode: root.targetConfig.dashboard
            propertyName: "showWeatherLocation"
            checked: root.targetConfig.dashboard.showWeatherLocation !== false
            onToggled: {
                root.targetConfig.dashboard.showWeatherLocation = checked;
                root.targetConfig.save();
            }
        }
    }
}
