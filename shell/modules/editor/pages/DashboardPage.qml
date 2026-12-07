import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.services
import qs.i18n
import qs.modules.settings
import qs.modules.editor.parts

InspectorPage {
    id: root

    Group {
        title: Tr.tr("Position")

        EdgePicker {
            compact: true
            edges: ["top", "bottom"]
            value: Settings.get("dashboard.edge")
            onPicked: edge => Settings.set("dashboard.edge", edge)
        }

        SchemaRows {
            feature: "dashboard"
            keys: ["island"]
            leadingDivider: true
        }
    }

    Group {
        title: Tr.tr("Pages")
        framed: false

        DashPagesEditor {
            Layout.fillWidth: true
        }
    }
}
