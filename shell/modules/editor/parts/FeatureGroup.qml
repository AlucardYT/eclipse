import QtQuick
import QtQuick.Layouts
import qs.components.controls
import qs.services

Group {
    id: root

    required property string feature
    property string subtext
    property var groups: []

    showTitle: false

    OptionRow {
        divider: false
        text: root.title
        subtext: root.subtext

        StyledSwitch {
            checked: Features.on(root.feature)
            onToggled: Features.set(root.feature, checked)
        }
    }

    SchemaRows {
        visible: Features.on(root.feature)
        feature: root.feature
        groups: root.groups
        leadingDivider: true
    }
}
