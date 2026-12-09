pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.editor.parts

InspectorPage {
    id: root

    readonly property var onScreen: Widgets.doMonitor(panel?.monitor ?? "")

    Group {
        title: Tr.tr("On this screen")
        icon: "widgets"
        action: Tr.tr("Add")
        onActionClicked: Editor.show("add")

        Repeater {
            model: root.onScreen

            NavItem {
                required property var modelData
                required property int index
                readonly property var entry: Widgets.byType[modelData.tipo]
                icon: entry?.icone ?? "widgets"
                text: entry ? Tr.tr(entry.nome) : modelData.tipo
                onClicked: Widgets.selecionar([modelData.id], modelData.id)
            }
        }

        NavItem {
            visible: root.onScreen.length === 0
            icon: "add"
            text: Tr.tr("Add a widget")
            subtext: Tr.tr("Clocks, weather, media, photos and more")
            onClicked: Editor.show("add")
        }
    }

    Group {
        title: Tr.tr("Grid")
        icon: "grid_4x4"

        OptionRow {
            icon: "grid_4x4"
            on: Widgets.gridActive
            text: Tr.tr("Snap to grid")
            subtext: Widgets.gridActive ? Tr.tr("%1 columns · %2 px cells").arg(Widgets.gridColumns).arg(Math.round((root.panel?.screenWidth ?? 0) / Math.max(4, Widgets.gridColumns))) : Tr.tr("Widgets snap to the dots")

            StyledSwitch {
                checked: Widgets.gridActive
                onToggled: Widgets.setGrid({
                    ativa: checked
                })
            }
        }

        OptionSlider {
            visible: Widgets.gridActive
            text: Tr.tr("Cell size")
            valueText: Math.round((root.panel?.screenWidth ?? 0) / Math.max(4, Widgets.gridColumns)) + " px"
            value: (160 - Widgets.gridColumns) / 152
            onMoved: v => Widgets.setGrid({
                colunas: Math.round(160 - v * 152)
            })
        }

        OptionSlider {
            visible: Widgets.gridActive
            text: Tr.tr("Snap gap")
            valueText: Math.round(Widgets.snapGap) + " px"
            value: Widgets.snapGap / 32
            onMoved: v => Widgets.setGrid({
                espaco: Math.round(v * 32)
            })
        }
    }
}
