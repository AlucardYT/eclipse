import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n
import "../caelestia"

CaelCard {
    id: root

    readonly property int hour: Time.hours
    readonly property string greeting: hour < 5 ? Tr.tr("Good evening") : hour < 12 ? Tr.tr("Good morning") : hour < 18 ? Tr.tr("Good afternoon") : Tr.tr("Good evening")

    color: "transparent"
    rim: false

    Ref {
        service: Time
    }
    implicitWidth: greetingText.implicitWidth + 32
    implicitHeight: greetingText.implicitHeight + 16

    StyledText {
        id: greetingText

        anchors.centerIn: parent
        text: `${root.greeting}, ${Quickshell.env("USER")}`
        color: Colours.palette.m3onSurface
        font: Tokens.font.title.builders.large.size(Tokens.font.title.large.pointSize * 1.6).weight(Font.Medium).build()
    }
}
