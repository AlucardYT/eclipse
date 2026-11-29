pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import M3Shapes
import qs.components
import qs.components.controls
import qs.modules.nexus.common
import qs.modules.painel
import qs.services
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Dashboard")
    isSubPage: true

    readonly property list<MenuItem> dashboardShapeItems: [
        MenuItem {
            property int value: MaterialShape.Circle
            text: Tr.tr("Circle")
        },
        MenuItem {
            property int value: MaterialShape.Square
            text: Tr.tr("Square")
        },
        MenuItem {
            property int value: MaterialShape.Pill
            text: Tr.tr("Pill")
        },
        MenuItem {
            property int value: MaterialShape.Diamond
            text: Tr.tr("Diamond")
        },
        MenuItem {
            property int value: MaterialShape.ClamShell
            text: Tr.tr("Clam Shell")
        },
        MenuItem {
            property int value: MaterialShape.Pentagon
            text: Tr.tr("Pentagon")
        },
        MenuItem {
            property int value: MaterialShape.Gem
            text: Tr.tr("Gem")
        },
        MenuItem {
            property int value: MaterialShape.Cookie4Sided
            text: Tr.tr("Cookie 4-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie6Sided
            text: Tr.tr("Cookie 6-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie7Sided
            text: Tr.tr("Cookie 7-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie9Sided
            text: Tr.tr("Cookie 9-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie12Sided
            text: Tr.tr("Cookie 12-Sided")
        }
    ]

    readonly property list<MenuItem> lockShapeItems: [
        MenuItem {
            property int value: MaterialShape.Circle
            text: Tr.tr("Circle")
        },
        MenuItem {
            property int value: MaterialShape.Square
            text: Tr.tr("Square")
        },
        MenuItem {
            property int value: MaterialShape.Pill
            text: Tr.tr("Pill")
        },
        MenuItem {
            property int value: MaterialShape.Diamond
            text: Tr.tr("Diamond")
        },
        MenuItem {
            property int value: MaterialShape.ClamShell
            text: Tr.tr("Clam Shell")
        },
        MenuItem {
            property int value: MaterialShape.Pentagon
            text: Tr.tr("Pentagon")
        },
        MenuItem {
            property int value: MaterialShape.Gem
            text: Tr.tr("Gem")
        },
        MenuItem {
            property int value: MaterialShape.Cookie4Sided
            text: Tr.tr("Cookie 4-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie6Sided
            text: Tr.tr("Cookie 6-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie7Sided
            text: Tr.tr("Cookie 7-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie9Sided
            text: Tr.tr("Cookie 9-Sided")
        },
        MenuItem {
            property int value: MaterialShape.Cookie12Sided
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

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // General
        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Enabled")
            configNode: root.targetConfig.dashboard
            propertyName: "enabled"
            checked: root.targetConfig.dashboard.enabled
            onToggled: {
                root.targetConfig.dashboard.enabled = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            configNode: root.targetConfig.dashboard
            propertyName: "showOnHover"
            checked: root.targetConfig.dashboard.showOnHover
            onToggled: {
                root.targetConfig.dashboard.showOnHover = checked;
                root.targetConfig.save();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            label: Tr.tr("Dashboard profile picture shape")
            subtext: Tr.tr("Choose the shape of the profile picture on the dashboard")
            configNode: root.targetConfig.dashboard
            propertyName: "profilePicShape"
            fallbackIcon: "person"
            fallbackText: Tr.tr("Pill")
            active: {
                for (let i = 0; i < dashboardShapeItems.length; i++) {
                    if (dashboardShapeItems[i].value === root.targetConfig.dashboard.profilePicShape)
                        return dashboardShapeItems[i];
                }
                return dashboardShapeItems[0];
            }
            menuItems: dashboardShapeItems
            onSelected: item => {
                root.targetConfig.dashboard.profilePicShape = item.value;
                root.targetConfig.save();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            last: true
            label: Tr.tr("Lock screen profile picture shape")
            subtext: Tr.tr("Choose the shape of the profile picture on the lock screen")
            configNode: root.targetConfig.lock
            propertyName: "profilePicShape"
            fallbackIcon: "lock"
            fallbackText: Tr.tr("Clam Shell")
            active: {
                for (let i = 0; i < lockShapeItems.length; i++) {
                    if (lockShapeItems[i].value === root.targetConfig.lock.profilePicShape)
                        return lockShapeItems[i];
                }
                return lockShapeItems[0];
            }
            menuItems: lockShapeItems
            onSelected: item => {
                root.targetConfig.lock.profilePicShape = item.value;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Show clock seconds")
            subtext: Tr.tr("Display seconds for the clock in the main panel")
            configNode: root.targetConfig.dashboard
            propertyName: "showClockSeconds"
            checked: root.targetConfig.dashboard.showClockSeconds
            onToggled: {
                root.targetConfig.dashboard.showClockSeconds = checked;
                root.targetConfig.save();
            }
        }

        // Tabs
        SectionHeader {
            text: Tr.tr("Tabs")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Dashboard")
            configNode: root.targetConfig.dashboard
            propertyName: "showDashboard"
            checked: root.targetConfig.dashboard.showDashboard
            onToggled: {
                root.targetConfig.dashboard.showDashboard = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Media")
            configNode: root.targetConfig.dashboard
            propertyName: "showMedia"
            checked: root.targetConfig.dashboard.showMedia
            onToggled: {
                root.targetConfig.dashboard.showMedia = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Performance")
            configNode: root.targetConfig.dashboard
            propertyName: "showPerformance"
            checked: root.targetConfig.dashboard.showPerformance
            onToggled: {
                root.targetConfig.dashboard.showPerformance = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Elo")
            subtext: Tr.tr("Phone connected through Elo")
            checked: ShellExtras.dashElo
            onToggled: ShellExtras.dashElo = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Weather")
            configNode: root.targetConfig.dashboard
            propertyName: "showWeather"
            checked: root.targetConfig.dashboard.showWeather
            onToggled: {
                root.targetConfig.dashboard.showWeather = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            last: true
            text: Tr.tr("Terminal")
            configNode: root.targetConfig.dashboard
            propertyName: "showTerminal"
            checked: root.targetConfig.dashboard.showTerminal
            onToggled: {
                root.targetConfig.dashboard.showTerminal = checked;
                root.targetConfig.save();
            }
        }

        // General
        SectionHeader {
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Hyprland splash")
            subtext: Tr.tr("Show the current Hyprland splash text")
            configNode: root.targetConfig.dashboard
            propertyName: "showHyprlandSplash"
            checked: root.targetConfig.dashboard.showHyprlandSplash
            onToggled: {
                root.targetConfig.dashboard.showHyprlandSplash = checked;
                root.targetConfig.save();
            }
        }

        // Media
        SectionHeader {
            text: Tr.tr("Media")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Recolor media GIF")
            subtext: Tr.tr("Apply system theme colors to the media GIF")
            configNode: root.targetConfig.dashboard
            propertyName: "colorizeMediaGif"
            checked: root.targetConfig.dashboard.colorizeMediaGif
            onToggled: {
                root.targetConfig.dashboard.colorizeMediaGif = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Use material shapes")
            subtext: Tr.tr("Replace the media GIF with audio-reactive material shapes")
            configNode: root.targetConfig.dashboard
            propertyName: "useMediaShapes"
            checked: root.targetConfig.dashboard.useMediaShapes
            onToggled: {
                root.targetConfig.dashboard.useMediaShapes = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Randomize shape colors")
            subtext: Tr.tr("Randomly shift shape colors while morphing")
            configNode: root.targetConfig.dashboard
            propertyName: "randomizeMediaShapeColors"
            checked: root.targetConfig.dashboard.randomizeMediaShapeColors
            onToggled: {
                root.targetConfig.dashboard.randomizeMediaShapeColors = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Sync with music")
            subtext: Tr.tr("Randomly pick shapes to the beat instead of bass level")
            configNode: root.targetConfig.dashboard
            propertyName: "syncMediaShapesToBeat"
            checked: root.targetConfig.dashboard.syncMediaShapesToBeat
            onToggled: {
                root.targetConfig.dashboard.syncMediaShapesToBeat = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Replace lyrics with visuals")
            subtext: Tr.tr("Show the GIF/shapes in the media tab instead of lyrics")
            configNode: root.targetConfig.dashboard
            propertyName: "replaceMediaLyricsWithVisuals"
            checked: root.targetConfig.dashboard.replaceMediaLyricsWithVisuals
            onToggled: {
                root.targetConfig.dashboard.replaceMediaLyricsWithVisuals = checked;
                root.targetConfig.save();
            }
        }

        // Media tab (efeitos opcionais)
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
            text: Tr.tr("Lyrics")
            subtext: Tr.tr("Lyrics column next to the controls")
            checked: ShellExtras.mediaShowLyrics
            onToggled: ShellExtras.mediaShowLyrics = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Song alert")
            subtext: Tr.tr("Show the song title when the track changes")
            checked: PainelConfig.button("musicaTopo")
            onToggled: PainelConfig.setButton("musicaTopo", checked)
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Full song title")
            subtext: Tr.tr("Wrap long titles to two lines")
            checked: ShellExtras.mediaFullTitle
            onToggled: ShellExtras.mediaFullTitle = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Visualiser")
            subtext: Tr.tr("Audio-reactive bars around the cover")
            checked: ShellExtras.mediaVisualiser
            onToggled: ShellExtras.mediaVisualiser = checked
        }

        StepperRow {
            Layout.fillWidth: true
            label: Tr.tr("Visualiser bars")
            subtext: Tr.tr("Fewer bars = lighter")
            enabled: ShellExtras.mediaVisualiser
            value: ShellExtras.mediaVisualiserBars
            from: 8
            to: 48
            stepSize: 4
            onMoved: v => ShellExtras.mediaVisualiserBars = v
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Rotating cover")
            subtext: Tr.tr("Rotates the album cover while playing")
            checked: ShellExtras.mediaCoverRotate
            onToggled: ShellExtras.mediaCoverRotate = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Wavy progress bar")
            subtext: Tr.tr("Animated wave on the progress bar")
            checked: ShellExtras.mediaWavyProgress
            onToggled: ShellExtras.mediaWavyProgress = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Current lyric glow")
            subtext: Tr.tr("Shadow and blur on the playing line")
            checked: ShellExtras.mediaLyricGlow
            onToggled: ShellExtras.mediaLyricGlow = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Background shapes")
            subtext: Tr.tr("Shapes floating behind the tab (the heaviest)")
            checked: ShellExtras.mediaBgShapes
            onToggled: ShellExtras.mediaBgShapes = checked
        }

        // Weather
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

        // Elo
        SectionHeader {
            text: Tr.tr("Elo")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Phone wallpaper")
            subtext: Tr.tr("On the phone art, instead of the theme gradient")
            checked: ShellExtras.eloWallpaper
            onToggled: ShellExtras.eloWallpaper = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Battery")
            subtext: Tr.tr("Phone charge bar")
            checked: ShellExtras.eloBattery
            onToggled: ShellExtras.eloBattery = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Notifications")
            subtext: Tr.tr("Phone notifications, with a dismiss button")
            checked: ShellExtras.eloNotifs
            onToggled: ShellExtras.eloNotifs = checked
        }

        StepperRow {
            Layout.fillWidth: true
            label: Tr.tr("Notifications shown")
            subtext: Tr.tr("The rest stay in the Elo app")
            value: ShellExtras.eloMaxNotifs
            from: 1
            to: 10
            stepSize: 1
            onMoved: v => ShellExtras.eloMaxNotifs = v
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Send file button")
            checked: ShellExtras.eloShareButton
            onToggled: ShellExtras.eloShareButton = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Cast screen button")
            checked: ShellExtras.eloMirrorButton
            onToggled: ShellExtras.eloMirrorButton = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Open Elo button")
            checked: ShellExtras.eloOpenButton
            onToggled: ShellExtras.eloOpenButton = checked
        }

        // Performance widgets
        SectionHeader {
            text: Tr.tr("Performance widgets")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Battery")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showBattery"
            checked: root.targetConfig.dashboard.performance.showBattery
            onToggled: {
                root.targetConfig.dashboard.performance.showBattery = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("GPU")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showGpu"
            checked: root.targetConfig.dashboard.performance.showGpu
            onToggled: {
                root.targetConfig.dashboard.performance.showGpu = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("CPU")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showCpu"
            checked: root.targetConfig.dashboard.performance.showCpu
            onToggled: {
                root.targetConfig.dashboard.performance.showCpu = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Memory")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showMemory"
            checked: root.targetConfig.dashboard.performance.showMemory
            onToggled: {
                root.targetConfig.dashboard.performance.showMemory = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Storage")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showStorage"
            checked: root.targetConfig.dashboard.performance.showStorage
            onToggled: {
                root.targetConfig.dashboard.performance.showStorage = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Network")
            configNode: root.targetConfig.dashboard.performance
            propertyName: "showNetwork"
            checked: root.targetConfig.dashboard.performance.showNetwork
            onToggled: {
                root.targetConfig.dashboard.performance.showNetwork = checked;
                root.targetConfig.save();
            }
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        StepperRow {
            first: true
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the dashboard opens")
            configNode: root.targetConfig.dashboard
            propertyName: "dragThreshold"
            value: root.targetConfig.dashboard.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => {
                root.targetConfig.dashboard.dragThreshold = v;
                root.targetConfig.save();
            }
        }
    }
}
