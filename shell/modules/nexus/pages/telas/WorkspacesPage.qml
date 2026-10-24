pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.modules.nexus.common
import qs.i18n

// Workspaces: os abertos agora por tela (ir, arrastar para outra tela, renomear) e as regras fixas
PageBase {
    id: root

    title: Tr.tr("Workspaces")

    readonly property var monitors: Hypr.monitors.values.slice().sort((a, b) => a.x - b.x || a.y - b.y)

    // workspace sendo arrastado
    property int dragId: 0
    property string dragLabel
    property point dragPos
    property int renaming: 0

    function wsOf(mon: string): var {
        return Hypr.workspaces.values.filter(w => w.id > 0 && w.monitor?.name === mon).sort((a, b) => a.id - b.id);
    }

    function ruleText(r: var): string {
        const bits = [];
        if (r.isDefault)
            bits.push(Tr.tr("padrão da tela"));
        if (r.persistent)
            bits.push(Tr.tr("sempre existe"));
        if (r.name)
            bits.push(Tr.tr("nome “%1”").arg(r.name));
        return bits.join(" · ") || Tr.tr("Só a tela");
    }

    function dropAt(p: point): void {
        for (let i = 0; i < cards.count; i++) {
            const card = cards.itemAt(i);
            const q = card.mapFromItem(wrapper, p.x, p.y);
            if (q.x >= 0 && q.y >= 0 && q.x <= card.width && q.y <= card.height) {
                const ws = Hypr.workspaces.values.find(w => w.id === root.dragId);
                if (ws && ws.monitor?.name !== card.modelData.name)
                    Telas.moveWorkspace(String(root.dragId), card.modelData.name);
                return;
            }
        }
    }

    Item {
        id: wrapper

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        implicitHeight: col.implicitHeight

        ColumnLayout {
            id: col

            width: parent.width
            spacing: Tokens.spacing.extraSmall / 2

            SectionHeader {
                first: true
                text: Tr.tr("Abertos agora")
            }

            Repeater {
                id: cards

                model: root.monitors

                delegate: ConnectedRect {
                    id: card

                    required property HyprlandMonitor modelData
                    required property int index
                    readonly property bool dropHover: root.dragId > 0 && hoverCheck.inside

                    first: index === 0
                    Layout.fillWidth: true
                    implicitHeight: cardCol.implicitHeight + Tokens.padding.large * 2
                    color: dropHover ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer

                    QtObject {
                        id: hoverCheck

                        readonly property point q: card.mapFromItem(wrapper, root.dragPos.x, root.dragPos.y)
                        readonly property bool inside: root.dragId > 0 && q.x >= 0 && q.y >= 0 && q.x <= card.width && q.y <= card.height
                    }

                    ColumnLayout {
                        id: cardCol

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.large
                        anchors.leftMargin: Tokens.padding.largeIncreased
                        anchors.rightMargin: Tokens.padding.largeIncreased
                        spacing: Tokens.spacing.medium

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.spacing.medium

                            MaterialIcon {
                                text: Telas.isVirtual(card.modelData.name) ? "cast" : "desktop_windows"
                                color: Colours.palette.m3onSurfaceVariant
                                fontStyle: Tokens.font.icon.medium
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: card.modelData.name + (Telas.isVirtual(card.modelData.name) ? Tr.tr(" (virtual)") : "")
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: Tokens.spacing.small

                            Repeater {
                                model: root.wsOf(card.modelData.name)

                                delegate: StyledRect {
                                    id: chip

                                    required property HyprlandWorkspace modelData
                                    readonly property bool active: card.modelData.activeWorkspace?.id === modelData.id
                                    // lê DesktopEntries para refazer os ícones quando a lista de apps carregar
                                    readonly property var apps: DesktopEntries.applications.values.length >= 0 && [...new Set(modelData.toplevels.values.map(t => t.wayland?.appId || t.lastIpcObject?.class || "").filter(c => c))].slice(0, 4)

                                    implicitWidth: chipRow.implicitWidth + Tokens.padding.large * 2
                                    implicitHeight: Math.max(36, chipRow.implicitHeight + Tokens.padding.small * 2)
                                    radius: active ? Tokens.rounding.medium : implicitHeight / 2
                                    color: active ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer
                                    opacity: root.dragId === modelData.id ? 0.4 : 1

                                    RowLayout {
                                        id: chipRow

                                        anchors.centerIn: parent
                                        spacing: Tokens.spacing.small

                                        StyledText {
                                            text: chip.modelData.name || chip.modelData.id
                                            font: Tokens.font.body.small
                                            color: chip.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                        }

                                        Repeater {
                                            model: chip.apps

                                            delegate: IconImage {
                                                required property string modelData

                                                implicitSize: 18
                                                source: Icons.getAppIcon(modelData, "image-missing")
                                                asynchronous: true
                                            }
                                        }
                                    }

                                    MouseArea {
                                        property point start
                                        property bool moved

                                        anchors.fill: parent
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        cursorShape: root.dragId > 0 ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                        preventStealing: true

                                        onPressed: e => {
                                            start = mapToItem(wrapper, e.x, e.y);
                                            moved = false;
                                        }
                                        onPositionChanged: e => {
                                            if (!(pressedButtons & Qt.LeftButton))
                                                return;
                                            const p = mapToItem(wrapper, e.x, e.y);
                                            if (!moved && Math.hypot(p.x - start.x, p.y - start.y) > 6) {
                                                moved = true;
                                                root.dragId = chip.modelData.id;
                                                root.dragLabel = chip.modelData.name || String(chip.modelData.id);
                                            }
                                            if (moved)
                                                root.dragPos = p;
                                        }
                                        onReleased: e => {
                                            if (moved)
                                                root.dropAt(root.dragPos);
                                            else if (e.button === Qt.RightButton)
                                                root.renaming = chip.modelData.id;
                                            else
                                                Hypr.focusWorkspace(chip.modelData.id);
                                            root.dragId = 0;
                                            moved = false;
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            TextFieldRow {
                id: renameRow

                readonly property var ws: Hypr.workspaces.values.find(w => w.id === root.renaming) ?? null

                visible: root.renaming > 0
                label: Tr.tr("Nome do workspace %1").arg(root.renaming)
                subtext: Tr.tr("Enter salva · vazio volta ao número")
                value: ws && ws.name !== String(ws.id) ? ws.name : ""
                placeholderText: String(root.renaming)
                onVisibleChanged: if (visible) field.forceActiveFocus()
                onEditingFinished: v => {
                    if (root.renaming > 0)
                        Telas.renameWorkspace(String(root.renaming), v.trim() || String(root.renaming));
                    root.renaming = 0;
                }
            }

            RowButton {
                visible: root.monitors.length === 2
                icon: "swap_horiz"
                text: Tr.tr("Trocar workspaces entre as telas")
                subtext: root.monitors.length === 2 ? Tr.tr("O que está em %1 vai para %2 e vice-versa").arg(root.monitors[0].name).arg(root.monitors[1].name) : ""
                onClicked: Telas.swapMonitors(root.monitors[0].name, root.monitors[1].name)
            }

            ConnectedRect {
                last: true
                Layout.fillWidth: true
                implicitHeight: hint.implicitHeight + Tokens.padding.medium * 2

                StyledText {
                    id: hint

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    text: Tr.tr("Clique para ir · arraste para outra tela · botão direito para renomear")
                    color: Colours.palette.m3outline
                    font: Tokens.font.label.small
                    wrapMode: Text.WordWrap
                }
            }

            SectionHeader {
                text: Tr.tr("Regras fixas")
            }

            Repeater {
                model: Telas.rules

                delegate: NavRow {
                    required property var modelData
                    required property int index

                    first: index === 0
                    icon: "push_pin"
                    text: Tr.tr("Workspace %1 → %2").arg(modelData.workspace).arg(modelData.monitor || Tr.tr("qualquer tela"))
                    subtext: root.ruleText(modelData)
                    onClicked: {
                        Telas.editingRule = index;
                        root.nState.openSubPage(2);
                    }
                }
            }

            RowButton {
                first: Telas.rules.length === 0
                last: true
                icon: "add"
                text: Tr.tr("Adicionar regra")
                subtext: Tr.tr("Prende um workspace numa tela, dá nome e mantém ele sempre aberto")
                onClicked: {
                    Telas.editingRule = Telas.addRule();
                    root.nState.openSubPage(2);
                }
            }
        }

        // fantasma do workspace arrastado
        StyledRect {
            visible: root.dragId > 0
            x: root.dragPos.x - width / 2
            y: root.dragPos.y - height / 2
            z: 10
            implicitWidth: ghostText.implicitWidth + Tokens.padding.large * 2
            implicitHeight: 36
            radius: height / 2
            color: Colours.palette.m3tertiary

            StyledText {
                id: ghostText

                anchors.centerIn: parent
                text: root.dragLabel
                color: Colours.palette.m3onTertiary
                font: Tokens.font.body.small
            }
        }
    }
}
