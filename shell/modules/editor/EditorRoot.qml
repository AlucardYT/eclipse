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
        readonly property real pHints: Math.max(0, Math.min(1, (Editor.openProgress - 0.45) / 0.55))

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
        WlrLayershell.keyboardFocus: Editor.ativo && own ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        mask: Region {
            regions: [toolsReg, panelReg, hintsReg]
        }

        Region {
            id: toolsReg

            item: tools
        }

        Region {
            id: panelReg

            item: Editor.panelOpen ? panel : null
        }

        Region {
            id: hintsReg

            item: hints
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
                    if (panel.nexusPage)
                        panel.closeNexus();
                    else if (selected)
                        Widgets.selectedId = "";
                    else
                        Editor.fechar();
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
                } else if (ev.key >= Qt.Key_1 && ev.key <= Qt.Key_6 && (ev.modifiers & Qt.AltModifier)) {
                    Editor.secao = Editor.sections[ev.key - Qt.Key_1];
                    Editor.panelOpen = true;
                } else {
                    return;
                }
                ev.accepted = true;
            }

            EditorTools {
                id: tools

                readonly property real free: win.width - (Editor.panelWidth + Editor.margin * 2) * Editor.openness
                compact: free < 1180
                x: Math.max(Tokens.padding.large, (free - width) / 2)

                y: Math.max(Tokens.padding.large, win.g.y - height - Tokens.padding.extraLarge) - (1 - win.pBar) * 72
                opacity: win.pBar
                scale: 0.92 + 0.08 * win.pBar
            }

            RowLayout {
                id: hints

                x: win.g.x + (win.cardWidth - width) / 2
                y: win.g.y + win.cardHeight + Tokens.padding.large + (1 - win.pHints) * 24
                opacity: win.pHints
                scale: Math.min(1, win.cardWidth / Math.max(1, implicitWidth))
                spacing: Tokens.spacing.small

                Hint {
                    keys: "Esc"
                    label: Tr.tr("exit")
                }

                Hint {
                    keys: "Tab"
                    label: Editor.panelOpen ? Tr.tr("hide panel") : Tr.tr("show panel")
                }

                Hint {
                    keys: "Ctrl+Z"
                    label: Tr.tr("undo")
                }

                Hint {
                    keys: "G"
                    label: Widgets.gridActive ? Tr.tr("grid off") : Tr.tr("grid")
                }

                Hint {
                    visible: !!Widgets.selectedId
                    keys: "Del"
                    label: Tr.tr("remove widget")
                }

                Hint {
                    visible: !!Widgets.selectedId
                    keys: "← ↑ → ↓"
                    label: Tr.tr("nudge")
                }

                Hint {
                    visible: !Widgets.selectedId
                    keys: Tr.tr("drag")
                    label: Tr.tr("select many")
                }

                Hint {
                    visible: !Widgets.selectedId
                    keys: Tr.tr("double-click")
                    label: Tr.tr("change wallpaper")
                }
            }

            SidePanel {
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

    component Hint: StyledRect {
        id: hint

        property string keys
        property string label

        implicitHeight: 32
        implicitWidth: row.implicitWidth + Tokens.padding.medium * 2
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.85)

        RowLayout {
            id: row

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            StyledRect {
                implicitHeight: 22
                implicitWidth: keyText.implicitWidth + 12
                radius: 6
                color: Colours.palette.m3surfaceContainerHighest

                StyledText {
                    id: keyText

                    anchors.centerIn: parent
                    text: hint.keys
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.label.small
                }
            }

            StyledText {
                text: hint.label
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }
        }
    }
}
