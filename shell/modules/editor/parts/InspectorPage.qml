import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.containers

StyledFlickable {
    id: root

    property Item panel
    default property alias content: column.data

    contentHeight: column.implicitHeight + Tokens.padding.extraLarge
    clip: true
    flickableDirection: Flickable.VerticalFlick
    interactive: false

    SmoothWheel {
        goal: root
    }

    ColumnLayout {
        id: column

        width: root.width
        spacing: Tokens.spacing.large
    }
}
