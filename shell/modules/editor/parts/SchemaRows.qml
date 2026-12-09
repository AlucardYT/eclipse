pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.services
import qs.modules.settings

ColumnLayout {
    id: root

    required property string feature
    property var groups: []
    property var keys: []
    property var exclude: []

    readonly property var entries: {
        const list = Settings.schema.filter(e => e.feature === feature && !exclude.includes(e.key) && (keys.length ? keys.includes(e.key) : !groups.length || groups.includes(e.group)));
        return keys.length ? list.sort((a, b) => keys.indexOf(a.key) - keys.indexOf(b.key)) : list;
    }

    Layout.fillWidth: true
    spacing: Tokens.spacing.small

    Repeater {
        model: root.entries

        SettingRow {
            required property var modelData
            required property int index

            Layout.fillWidth: true
            entry: modelData
            tile: true
            visible: available
        }
    }
}
