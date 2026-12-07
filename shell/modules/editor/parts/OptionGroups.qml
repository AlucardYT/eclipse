pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.i18n
import qs.modules.settings

ColumnLayout {
    id: root

    required property var schema
    required property var values
    required property var write

    readonly property var groups: [...new Set(schema.map(e => e.group ?? ""))]

    function check(rule: string): bool {
        const negated = rule.startsWith("!");
        const [key, wanted] = (negated ? rule.slice(1) : rule).split("=");
        const on = wanted === undefined ? !!values[key] : String(values[key]) === wanted;
        return negated ? !on : on;
    }

    readonly property QtObject store: QtObject {
        function get(entry: var): var {
            return root.values[entry.key];
        }

        function set(entry: var, value: var): void {
            root.write(entry.key, value);
        }

        function reset(entry: var): void {
            root.write(entry.key, undefined);
        }

        function isDefault(entry: var): bool {
            return root.values[entry.key] === entry.default;
        }

        function available(entry: var): bool {
            return !entry.requires || [].concat(entry.requires).every(r => root.check(r));
        }
    }

    Layout.fillWidth: true
    spacing: Tokens.spacing.large

    Repeater {
        model: root.groups

        Group {
            id: group

            required property string modelData

            title: Tr.tr(modelData)

            Repeater {
                model: root.schema.filter(e => (e.group ?? "") === group.modelData)

                SettingRow {
                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    entry: modelData
                    store: root.store
                    divider: index > 0
                    visible: available
                }
            }
        }
    }
}
