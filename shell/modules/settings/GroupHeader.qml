import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

// Section title inside a card: icon + name + a fading rule, like ii's ContentSection.
RowLayout {
    id: root

    property string text
    property string icon

    readonly property var icons: ({
            "Behaviour": "tune",
            "Behavior": "tune",
            "Workspaces": "workspaces",
            "Media": "music_note",
            "Media tab": "queue_music",
            "Background": "wallpaper",
            "Appearance": "palette",
            "Icons": "interests",
            "Elo": "smartphone",
            "Tabs": "tab",
            "Shadow": "shadow",
            "Performance widgets": "monitoring",
            "Unlock": "lock_open",
            "Fuzzy search": "manage_search",
            "Clock": "schedule",
            "Wallpaper": "image",
            "System tray": "inbox",
            "Surfaces": "layers",
            "Lock screen and intro": "lock_clock",
            "Effects": "auto_fix_high",
            "Active window": "web_asset",
            "AI Assistant": "neurology",
            "Display": "visibility",
            "Cards": "view_agenda",
            "Animated wallpapers": "slow_motion_video",
            "Widgets": "widgets",
            "System info": "info",
            "Session": "power_settings_new",
            "Notifications": "notifications",
            "Motion": "animation",
            "Islands": "view_agenda",
            "GitHub": "code",
            "General": "settings",
            "Dock in the bar": "dock_to_bottom",
            "Dashboard": "dashboard",
            "Weather": "partly_cloudy_day",
            "Status icons": "signal_cellular_alt",
            "Resources": "memory",
            "Polling": "update",
            "Photo": "account_circle",
            "Manual custom presence": "edit_note",
            "Colors": "palette",
            "Category tabs": "tab"
        })

    Layout.fillWidth: true
    Layout.topMargin: Tokens.spacing.small
    spacing: Tokens.spacing.small

    MaterialIcon {
        text: root.icon || (root.icons[root.text] ?? "label")
        fill: 1
        fontStyle: Tokens.font.icon.small
        color: Colours.palette.m3primary
    }

    StyledText {
        text: Tr.tr(root.text)
        font: Tokens.font.title.small
        color: Colours.palette.m3primary
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.leftMargin: Tokens.spacing.small
        implicitHeight: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Qt.alpha(Colours.palette.m3primary, 0.35)
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }
}
