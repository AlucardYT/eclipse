import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.editor.parts

InspectorPage {
    id: root

    FeatureGroup {
        feature: "dock"
        title: Tr.tr("Dock")
        subtext: Tr.tr("Pinned and running apps")
        groups: ["-"]
    }

    Group {
        visible: Features.on("dock")
        title: Tr.tr("Position")

        EdgePicker {
            compact: true
            value: Settings.get("dock.edge")
            onPicked: edge => Settings.set("dock.edge", edge)
        }

        SchemaRows {
            feature: "dock"
            keys: ["island"]
            leadingDivider: true
        }
    }

    Group {
        visible: Features.on("dock")
        title: Tr.tr("Behaviour")

        SchemaRows {
            feature: "dock"
            groups: ["Behaviour"]
            exclude: ["edge", "island"]
        }
    }

    Group {
        title: Tr.tr("Icon pack")

        IconPacks {}
    }

    Group {
        title: Tr.tr("Icon style")

        SchemaRows {
            feature: "dock"
            groups: ["Icons"]
        }
    }
}
