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
        id: janela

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

            item: Editor.panelOpen ? painel : null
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
                const sel = Widgets.selectedId;
                const ids = Widgets.selecao.length ? Widgets.selecao : (sel ? [sel] : []);
                const nudgeAll = (dx, dy) => {
                    if (ids.length === 1)
                        return Widgets.empurrar(sel, dx, dy, shift);
                    Widgets._store("empurrar:" + ids.join(","));
                    Widgets._batch = true;
                    ids.forEach(i => Widgets.empurrar(i, dx, dy, shift));
                    Widgets._batch = false;
                };
                const step = 0.0025;
                if (ev.key === Qt.Key_Escape) {
                    if (painel.nexusPage)
                        painel.closeNexus();
                    else if (sel)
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
                    const ofScreen = Widgets.doMonitor(janela.modelData.name).map(i => i.id);
                    Widgets.selecionar(ofScreen, sel);
                } else if (ctrl && ev.key === Qt.Key_D && sel) {
                    Widgets.batched(() => ids.forEach(i => Widgets.duplicate(i)));
                } else if ((ev.key === Qt.Key_Delete || ev.key === Qt.Key_Backspace) && sel) {
                    Widgets.batched(() => ids.forEach(i => Widgets.remover(i)));
                } else if (ev.key === Qt.Key_Left && sel) {
                    nudgeAll(-step, 0);
                } else if (ev.key === Qt.Key_Right && sel) {
                    nudgeAll(step, 0);
                } else if (ev.key === Qt.Key_Up && sel) {
                    nudgeAll(0, -step * 16 / 9);
                } else if (ev.key === Qt.Key_Down && sel) {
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

                readonly property real free: janela.width - (Editor.panelWidth + Editor.margin * 2) * Editor.openness
                compact: free < 1180
                x: Math.max(Tokens.padding.large, (free - width) / 2)

                y: Math.max(Tokens.padding.large, janela.g.y - height - Tokens.padding.extraLarge) - (1 - janela.pBar) * 72
                opacity: janela.pBar
                scale: 0.92 + 0.08 * janela.pBar
            }

            RowLayout {
                id: hints

                x: janela.g.x + (janela.cardWidth - width) / 2
                y: janela.g.y + janela.cardHeight + Tokens.padding.large + (1 - janela.pHints) * 24
                opacity: janela.pHints
                scale: Math.min(1, janela.cardWidth / Math.max(1, implicitWidth))
                spacing: Tokens.spacing.small

                Hint {
                    tecla: "Esc"
                    texto: Tr.tr("exit")
                }

                Hint {
                    tecla: "Tab"
                    texto: Editor.panelOpen ? Tr.tr("hide panel") : Tr.tr("show panel")
                }

                Hint {
                    tecla: "Ctrl+Z"
                    texto: Tr.tr("undo")
                }

                Hint {
                    tecla: "G"
                    texto: Widgets.gridActive ? Tr.tr("grid off") : Tr.tr("grid")
                }

                Hint {
                    visible: !!Widgets.selectedId
                    tecla: "Del"
                    texto: Tr.tr("remove widget")
                }

                Hint {
                    visible: !!Widgets.selectedId
                    tecla: "← ↑ → ↓"
                    texto: Tr.tr("nudge")
                }

                Hint {
                    visible: !Widgets.selectedId
                    tecla: Tr.tr("drag")
                    texto: Tr.tr("select many")
                }

                Hint {
                    visible: !Widgets.selectedId
                    tecla: Tr.tr("double-click")
                    texto: Tr.tr("change wallpaper")
                }
            }

            SidePanel {
                id: painel

                monitor: janela.modelData.name
                card: janela.g
                screenWidth: janela.width
                screenHeight: janela.height
                ghostParent: rootDir

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: Editor.margin
                anchors.bottomMargin: Editor.margin
                width: Editor.panelWidth
                x: janela.width - (width + Editor.margin) * (0.35 + 0.65 * janela.pPanel) * Editor.openness
                opacity: janela.pPanel * Editor.openness
                scale: 0.96 + 0.04 * janela.pPanel
                transformOrigin: Item.Right
                visible: opacity > 0
            }
        }
    }

    component Hint: StyledRect {
        id: hint

        property string tecla
        property string texto

        implicitHeight: 32
        implicitWidth: linha.implicitWidth + Tokens.padding.medium * 2
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.85)

        RowLayout {
            id: linha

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
                    text: hint.tecla
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.label.small
                }
            }

            StyledText {
                text: hint.texto
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }
        }
    }
}
