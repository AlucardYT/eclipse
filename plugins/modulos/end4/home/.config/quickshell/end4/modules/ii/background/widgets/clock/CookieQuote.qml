import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Qt5Compat.GraphicalEffects


Item {
    id: root

    readonly property string quoteText: Config.options.background.widgets.clock.quote.text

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

        implicitWidth: quoteRow.implicitWidth + 8 * 2
        implicitHeight: quoteRow.implicitHeight + 4 * 2
        radius: Appearance.rounding.small
        color: Appearance.colors.colSecondaryContainer

        Row {
            id: quoteRow
            anchors.centerIn: parent
            spacing: 4
            
            MaterialSymbol {
                id: quoteIcon
                anchors.top: parent.top
                iconSize: Appearance.font.pixelSize.huge
                // Ícone aleatório no lugar das aspas; sorteia de novo a cada 15 min
                readonly property var icons: ["favorite", "star", "eco", "local_florist", "spa", "potted_plant",
                    "auto_awesome", "pets", "bedtime", "cloud", "light_mode", "music_note", "coffee", "cookie",
                    "icecream", "park", "emoji_nature", "rocket_launch", "flutter_dash", "diamond"]
                function pick() {
                    let next = text;
                    while (next === text) next = icons[Math.floor(Math.random() * icons.length)];
                    text = next;
                }
                fill: 1
                text: "favorite"
                Component.onCompleted: pick()
                Timer {
                    interval: 15 * 60 * 1000
                    running: true
                    repeat: true
                    onTriggered: quoteIcon.pick()
                }
                color: Appearance.colors.colOnSecondaryContainer
            }
            StyledText {
                id: quoteStyledText
                horizontalAlignment: Text.AlignLeft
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
