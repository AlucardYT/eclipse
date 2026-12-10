pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.editor.parts

// The bar over the desktop preview: where you are on the left, the tools on the right.
// The grid button opens its options under it.
StyledRect {
    id: root

    property real screenWidth
    property bool gridOpen
    readonly property alias popup: gridPopup

    readonly property string parentPage: Editor.parents[Editor.page] ?? ""
    readonly property var selectedEntry: {
        const inst = Widgets.instancias.find(i => i.id === Widgets.selectedId);
        return inst ? Widgets.byType[inst.tipo] : null;
    }
    readonly property string title: Editor.page === "widget" ? (Widgets.selecao.length > 1 ? Tr.tr("%1 widgets").arg(Widgets.selecao.length) : selectedEntry ? Tr.tr(selectedEntry.nome) : Tr.tr("Widget")) : Editor.pageInfo[Editor.page]?.label ?? ""
    readonly property string crumb: Editor.page === "widget" ? Tr.tr("Widgets") : parentPage ? Editor.pageInfo[parentPage]?.label ?? "" : Editor.pageInfo[Editor.page]?.group ?? ""

    implicitHeight: Editor.barHeight

    Connections {
        target: Editor

        function onPageChanged(): void {
            root.gridOpen = false;
        }

        function onActiveChanged(): void {
            root.gridOpen = false;
        }
    }

    Connections {
        target: Widgets

        function onSelectedIdChanged(): void {
            root.gridOpen = false;
        }
    }
    radius: Tokens.rounding.full
    color: Colours.tPalette.m3surface
    border.width: 1
    border.color: Colours.palette.m3outlineVariant

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.small
        anchors.rightMargin: Tokens.padding.small
        spacing: Tokens.spacing.small

        IconButton {
            visible: Editor.page !== "home"
            icon: "arrow_back"
            type: IconButton.Text
            onClicked: Editor.back()
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Editor.page === "home" ? Tokens.padding.large : 0
            spacing: Tokens.spacing.small

            StyledText {
                visible: root.crumb !== ""
                text: root.crumb
                font: Tokens.font.title.medium
                color: Colours.palette.m3onSurfaceVariant
            }

            MaterialIcon {
                visible: root.crumb !== ""
                text: "chevron_right"
                color: Colours.palette.m3outline
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font: Tokens.font.title.medium
                color: Editor.accent
                elide: Text.ElideRight
            }
        }

        IconButton {
            id: gridButton

            icon: "grid_4x4"
            type: IconButton.Text
            checked: Widgets.gridActive || root.gridOpen
            isToggle: true
            onClicked: root.gridOpen = !root.gridOpen
        }

        IconButton {
            icon: "undo"
            type: IconButton.Text
            disabled: !Widgets.canUndo
            onClicked: Widgets.undo()
        }

        IconButton {
            icon: "redo"
            type: IconButton.Text
            disabled: !Widgets.canRedo
            onClicked: Widgets.redo()
        }

        IconButton {
            icon: Editor.panelOpen ? "right_panel_close" : "right_panel_open"
            type: IconButton.Text
            disabled: Editor.page === "home"
            onClicked: Editor.panelOpen = !Editor.panelOpen
        }

        IconTextButton {
            Layout.leftMargin: Tokens.spacing.small
            icon: "check"
            text: Tr.tr("Done")
            type: IconTextButton.Filled
            onClicked: Editor.close()
        }
    }

    // The grid options, hanging from the grid button.
    StyledRect {
        id: gridPopup

        readonly property real cell: Math.round(root.screenWidth / Math.max(4, Widgets.gridColumns))

        x: Math.min(root.width - width, gridButton.x + gridButton.width / 2 - width / 2 + Tokens.padding.small)
        y: root.height + Tokens.spacing.small
        width: 340
        implicitHeight: popColumn.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.extraLarge
        color: Colours.palette.m3surfaceContainer
        border.width: 1
        border.color: Colours.palette.m3outlineVariant
        visible: opacity > 0
        opacity: root.gridOpen ? 1 : 0
        scale: root.gridOpen ? 1 : 0.92
        transformOrigin: Item.Top

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }

        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }

        ColumnLayout {
            id: popColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            spacing: Tokens.spacing.small

            OptionRow {
                icon: "grid_4x4"
                on: Widgets.gridActive
                text: Tr.tr("Snap to grid")
                subtext: Widgets.gridActive ? Tr.tr("%1 columns · %2 px cells").arg(Widgets.gridColumns).arg(gridPopup.cell) : Tr.tr("Widgets snap to the dots")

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
                valueText: gridPopup.cell + " px"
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
}
