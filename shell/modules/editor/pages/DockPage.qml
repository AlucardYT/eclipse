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
        icon: "open_with"

        EdgePicker {
            compact: true
            value: Settings.get("dock.edge")
            onPicked: edge => Settings.set("dock.edge", edge)
        }

        SchemaRows {
            feature: "dock"
            keys: ["island"]
        }
    }

    Group {
        visible: Features.on("dock")
        title: Tr.tr("Behaviour")
        icon: "tune"

        SchemaRows {
            feature: "dock"
            groups: ["Behaviour"]
            exclude: ["edge", "island"]
        }
    }

    Group {
        title: Tr.tr("Icon pack")
        icon: "interests"

        IconPacks {}
    }

    Group {
        title: Tr.tr("Icon style")
        icon: "palette"

        SchemaRows {
            feature: "dock"
            groups: ["Icons"]
        }
    }
}
