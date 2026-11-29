import qs.modules.end4.common
import qs.modules.end4.common.widgets
import QtQuick
import Qt5Compat.GraphicalEffects


Item {
    id: root

    readonly property string quoteText: Config.options.background.widgets.clock.quote.text
    property real maxTextWidth: 320

    implicitWidth: quoteBox.implicitWidth
    implicitHeight: quoteBox.implicitHeight

    DropShadow {
        source: quoteBox 
        anchors.fill: quoteBox
        horizontalOffset: 0
        verticalOffset: 2
        radius: 12
        samples: radius * 2 + 1
        color: Appearance.colors.colShadow
        transparentBorder: true
    }
    
    Rectangle {
        id: quoteBox

        implicitWidth: quoteRow.implicitWidth + (quoteIcon.visible || distroIcon.visible ? 8 : 12) * 2
        implicitHeight: quoteRow.implicitHeight + 4 * 2
        radius: Appearance.rounding.small
        color: Appearance.colors.colSecondaryContainer

        Row {
            id: quoteRow
            anchors.centerIn: parent
            spacing: 4
            
            MaterialSymbol {
                id: quoteIcon
                readonly property string iconOption: Config.options.background.widgets.clock.quote.icon
                visible: iconOption !== "none" && !iconOption.startsWith("distro:")
                anchors.top: parent.top
                iconSize: Appearance.font.pixelSize.huge
                readonly property var icons: ["favorite", "star", "pets", "cruelty_free", "flutter_dash", "emoji_nature",
                    "local_florist", "auto_awesome", "bedtime", "cloud", "cookie", "icecream", "cake", "bakery_dining",
                    "coffee", "local_pizza", "ramen_dining", "egg", "music_note", "diamond", "toys", "redeem", "palette",
                    "headphones", "sports_esports", "rocket_launch"]
                property string randomIcon: "favorite"
                function pick() {
                    let next = randomIcon;
                    while (next === randomIcon) next = icons[Math.floor(Math.random() * icons.length)];
                    randomIcon = next;
                }
                fill: 1
                text: iconOption === "random" || iconOption === "" ? randomIcon : iconOption
                Component.onCompleted: pick()
                Timer {
                    interval: 15 * 60 * 1000
                    running: quoteIcon.iconOption === "random"
                    repeat: true
                    onTriggered: quoteIcon.pick()
                }
                color: Appearance.colors.colOnSecondaryContainer
            }
            StyledText {
                id: distroIcon
                readonly property var glyphs: ({
                        "cachyos": "\uf385", "archlinux": "\uf303", "hyprland": "\uf359", "tux": "\uf31a",
                        "debian": "\uf306", "ubuntu": "\uf31b", "fedora": "\uf30a", "linuxmint": "\uf30e",
                        "manjaro": "\uf312", "nixos": "\uf313", "gentoo": "\uf30d", "opensuse": "\uf314",
                        "pop_os": "\uf32a", "endeavour": "\uf322", "void": "\uf32e", "garuda": "\uf337",
                        "artix": "\uf31f", "nobara": "\uf380", "kali_linux": "\uf327", "alpine": "\uf300"
                    })
                readonly property string distro: quoteIcon.iconOption.startsWith("distro:") ? quoteIcon.iconOption.slice(7) : ""
                visible: distro !== ""
                height: quoteStyledText.height / Math.max(1, quoteStyledText.lineCount)
                verticalAlignment: Text.AlignVCenter
                anchors.top: parent.top
                text: glyphs[distro] ?? glyphs["tux"]
                color: Appearance.colors.colOnSecondaryContainer
                font {
                    family: "JetBrainsMono Nerd Font Propo"
                    pixelSize: Appearance.font.pixelSize.huge
                }
            }
            StyledText {
                id: quoteStyledText
                horizontalAlignment: Text.AlignLeft
                width: Math.min(implicitWidth, root.maxTextWidth)
                wrapMode: Text.Wrap
                text: Config.options.background.widgets.clock.quote.text
                color: Appearance.colors.colOnSecondaryContainer
                font {
                    family: Appearance.font.family.reading
                    pixelSize: Appearance.font.pixelSize.large
                    weight: Font.Normal
                }
            }
        }
    }
}
