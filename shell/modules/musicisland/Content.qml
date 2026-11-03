import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

// Conteúdo da ilha da música: capa pequena + "música · cantor"
Item {
    id: root

    property var track: ({})

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        StyledClippingRect {
            implicitWidth: 34
            implicitHeight: 34
            radius: Tokens.rounding.small
            color: Colours.layer(Colours.palette.m3surfaceContainer, 2)

            Image {
                id: art

                anchors.fill: parent
                source: root.track.art ?? ""
                sourceSize.width: 68
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            MaterialIcon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: root.track.icon || "music_note"
                fill: root.track.icon ? 1 : 0
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.small
            }
        }

        StyledText {
            Layout.maximumWidth: 420
            text: root.track.title ?? ""
            font: Tokens.font.body.medium
            elide: Text.ElideRight
        }

        StyledText {
            visible: text !== ""
            Layout.maximumWidth: 240
            text: root.track.artist ?? ""
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.medium
            elide: Text.ElideRight
        }
    }
}
