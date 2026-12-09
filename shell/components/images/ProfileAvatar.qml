import QtQuick
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services
import qs.utils

// ~/.face cut to the profile picture shape, on a ring of `ringColour` so it can
// sit over a banner. Used by the sidebar header and Configurações.
Item {
    id: root

    property real size: 72
    property real ring: 4
    property color ringColour: Colours.palette.m3surfaceContainer
    property int shape: GlobalConfig.dashboard.profilePicShape
    property bool playing: true

    // Reads ~/.face again (after it was replaced).
    function reload(): void {
        face.source = "";
        face.source = `file://${Paths.home}/.face`;
    }

    implicitWidth: size
    implicitHeight: size

    MaterialShape {
        anchors.centerIn: parent
        implicitSize: root.size + root.ring * 2
        shape: root.shape
        color: root.ringColour
    }

    MaterialShape {
        id: avatarShape

        anchors.centerIn: parent
        implicitSize: root.size
        shape: root.shape
        color: Colours.palette.m3primaryContainer
        layer.enabled: true
    }

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: Mask {
            maskSource: avatarShape
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: face.status !== Image.Ready
            text: "person"
            color: Colours.palette.m3onPrimaryContainer
            fontStyle: Tokens.font.icon.large
        }

        AnimatedImage {
            id: face

            anchors.fill: parent
            source: `file://${Paths.home}/.face`
            asynchronous: true
            cache: false
            fillMode: Image.PreserveAspectCrop
            playing: root.playing
        }
    }
}
