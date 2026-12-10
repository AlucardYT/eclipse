pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property ShellScreen modelData
        readonly property bool own: Editor.monitor === modelData.name
        readonly property var g: Editor.geometry(modelData.name, width, height)
        readonly property real cardWidth: width * g.s
        readonly property real cardHeight: height * g.s
        readonly property real pBar: Math.max(0, Math.min(1, (Editor.openProgress - 0.15) / 0.85))
        readonly property real pPanel: Math.max(0, Math.min(1, (Editor.openProgress - 0.25) / 0.75))

        screen: modelData
        visible: own && Editor.shown
        color: "transparent"
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "eclipse-editor"
        WlrLayershell.keyboardFocus: Editor.active && own ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        mask: Region {
            regions: [railReg, barReg, popupReg, panelReg]
        }

        Region {
            id: railReg

            item: rail
        }

        Region {
            id: barReg

            item: bar
        }

        Region {
            id: popupReg

            item: bar.gridOpen ? bar.popup : null
        }

        Region {
            id: panelReg

            item: Editor.inspecting ? panel : null
        }

        Item {
            id: rootDir

            anchors.fill: parent
            focus: true

            Keys.onPressed: ev => {
                const ctrl = ev.modifiers & Qt.ControlModifier;
                const shift = ev.modifiers & Qt.ShiftModifier;
                const selected = Widgets.selectedId;
                const ids = Widgets.selecao.length ? Widgets.selecao : (selected ? [selected] : []);
                const nudgeAll = (dx, dy) => {
                    if (ids.length === 1)
                        return Widgets.empurrar(selected, dx, dy, shift);
                    Widgets._store("empurrar:" + ids.join(","));
                    Widgets._batch = true;
                    ids.forEach(i => Widgets.empurrar(i, dx, dy, shift));
                    Widgets._batch = false;
                };
                const step = 0.0025;
                if (ev.key === Qt.Key_Escape) {
                    if (bar.gridOpen)
                        bar.gridOpen = false;
                    else if (Editor.page !== "home")
                        Editor.back();
                    else
                        Editor.close();
                } else if (ctrl && ev.key === Qt.Key_Z) {
                    if (shift)
                        Widgets.redo();
                    else
                        Widgets.undo();
                } else if (ctrl && ev.key === Qt.Key_Y) {
                    Widgets.redo();
                } else if (ctrl && ev.key === Qt.Key_A) {
                    const ofScreen = Widgets.doMonitor(win.modelData.name).map(i => i.id);
                    Widgets.selecionar(ofScreen, selected);
                } else if (ctrl && ev.key === Qt.Key_D && selected) {
                    Widgets.batched(() => ids.forEach(i => Widgets.duplicate(i)));
                } else if ((ev.key === Qt.Key_Delete || ev.key === Qt.Key_Backspace) && selected) {
                    Widgets.batched(() => ids.forEach(i => Widgets.remover(i)));
                } else if (ev.key === Qt.Key_Left && selected) {
                    nudgeAll(-step, 0);
                } else if (ev.key === Qt.Key_Right && selected) {
                    nudgeAll(step, 0);
                } else if (ev.key === Qt.Key_Up && selected) {
                    nudgeAll(0, -step * 16 / 9);
                } else if (ev.key === Qt.Key_Down && selected) {
                    nudgeAll(0, step * 16 / 9);
                } else if (ev.key === Qt.Key_G && !ctrl) {
                    Widgets.setGrid({
                        ativa: !Widgets.gridActive
                    });
                } else if (ev.key === Qt.Key_Tab) {
                    Editor.panelOpen = !Editor.panelOpen;
                } else {
                    return;
                }
                ev.accepted = true;
            }

            EditorRail {
                id: rail

                compact: Editor.railWidth(win.width) < 200
                x: Editor.margin - (1 - win.pBar) * (width + Editor.margin)
                y: Editor.margin
                width: Editor.railWidth(win.width)
                height: win.height - Editor.margin * 2
                opacity: win.pBar
                visible: opacity > 0
            }

            EditorBar {
                id: bar

                screenWidth: win.width
                x: Editor.margin * 2 + rail.width
                y: Editor.margin - (1 - win.pBar) * 72
                width: win.width - x - Editor.margin - (Editor.panelWidth + Editor.margin) * Editor.openness
                opacity: win.pBar
                visible: opacity > 0
            }

            Inspector {
                id: panel

                monitor: win.modelData.name
                card: win.g
                screenWidth: win.width
                screenHeight: win.height
                ghostParent: rootDir

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: Editor.margin
                anchors.bottomMargin: Editor.margin
                width: Editor.panelWidth
                x: win.width - (width + Editor.margin) * (0.35 + 0.65 * win.pPanel) * Editor.openness
                opacity: win.pPanel * Editor.openness
                scale: 0.96 + 0.04 * win.pPanel
                transformOrigin: Item.Right
                visible: opacity > 0
            }
        }
    }
}
