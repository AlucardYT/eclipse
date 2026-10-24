import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

ColumnLayout {
    spacing: 0

    StyledText {
        text: Time.format("hh:mm")
        color: Colours.palette.m3primary
        font: Tokens.font.headline.builders.large.scale(1.4).build()
    }

    StyledText {
        text: Time.format("dddd, d 'de' MMMM")
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.body.medium
    }
}
