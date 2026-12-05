import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

Surface {
    id: card

    property string title
    property string detail
    property alias actions: head.data
    default property alias items: body.data

    Layout.fillWidth: true
    Layout.fillHeight: true
    radius: Tokens.rounding.large
    level: Surface.High

    ColumnLayout {
        id: body

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        RowLayout {
            id: head

            Layout.fillWidth: true
            Layout.preferredHeight: 48
            Layout.maximumHeight: 48
            visible: !!card.title
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: card.title
                font: Tokens.font.title.small
                elide: Text.ElideRight
            }

            StyledText {
                visible: !!card.detail
                text: card.detail
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }
        }
    }
}
