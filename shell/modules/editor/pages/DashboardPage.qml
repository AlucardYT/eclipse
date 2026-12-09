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
        icon: "open_with"

        EdgePicker {
            compact: true
            edges: ["top", "bottom"]
            value: Settings.get("dashboard.edge")
            onPicked: edge => Settings.set("dashboard.edge", edge)
        }

        SchemaRows {
            feature: "dashboard"
            keys: ["island"]
        }
    }

    Group {
        title: Tr.tr("Pages")
        icon: "view_carousel"
        framed: false

        DashPagesEditor {
            Layout.fillWidth: true
        }
    }
}
