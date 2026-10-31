pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Dock flutuante (portado do op-caelestia-shell).
// As opções ficam em ~/.config/eclipse/dock.json (ver services/DockSettings.qml).
PageBase {
    id: root

    title: Tr.tr("Dock")
    isSubPage: true

    function appEntry(appId: string): var {
        return DesktopEntries.heuristicLookup(appId);
    }

    function removePinnedApp(index: int): void {
        const list = [...DockSettings.pinnedApps];
        list.splice(index, 1);
        DockSettings.pinnedApps = list;
    }

    // Arrastar pra reordenar: a linha segue o mouse e as outras abrem espaço
    property int dragFrom: -1
    property int dragTo: -1
    property real dragDy: 0
    property real rowStep: 0
    property bool committing: false

    function movePinnedApp(from: int, to: int): void {
        if (from === to || from < 0 || to < 0)
            return;
        const list = [...DockSettings.pinnedApps];
        const [item] = list.splice(from, 1);
        list.splice(to, 0, item);
        DockSettings.pinnedApps = list;
    }

    function rowOffset(index: int): real {
        if (dragFrom < 0)
            return 0;
        if (index === dragFrom)
            return dragDy;
        if (dragFrom < dragTo && index > dragFrom && index <= dragTo)
            return -rowStep;
        if (dragTo < dragFrom && index >= dragTo && index < dragFrom)
            return rowStep;
        return 0;
    }

    function addPinnedApp(appId: string): void {
        const list = [...DockSettings.pinnedApps];
        if (!list.includes(appId)) {
            list.push(appId);
            DockSettings.pinnedApps = list;
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent?.horizontalCenter
        anchors.top: parent?.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Ativado")
            subtext: Tr.tr("Mostra o dock de aplicativos na parte de baixo da tela")
            checked: DockSettings.enabled
            onToggled: DockSettings.enabled = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Mostrar ao passar o mouse")
            subtext: DockSettings.showOnHover ? Tr.tr("O dock aparece no hover; o launcher abre arrastando") : Tr.tr("O dock aparece arrastando; o launcher abre no hover")
            checked: DockSettings.showOnHover
            onToggled: {
                DockSettings.showOnHover = checked;
                // Os dois ficam na borda de baixo: um usa hover e o outro arrastar
                GlobalConfig.launcher.showOnHover = !checked;
            }
        }

        SectionHeader {
            text: Tr.tr("Comportamento e tamanho")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Apps em tamanho cheio")
            subtext: Tr.tr("Com mais apps que isso o dock vai encolhendo os ícones")
            value: DockSettings.maxSlots
            from: 3
            to: 30
            stepSize: 1
            onMoved: v => DockSettings.maxSlots = Math.round(v)
        }

        StepperRow {
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Distância para arrastar")
            subtext: Tr.tr("Quantos pixels arrastar até o dock aparecer")
            value: DockSettings.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => DockSettings.dragThreshold = Math.round(v)
        }

        SectionHeader {
            text: Tr.tr("Pastas")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Todos os apps")
            subtext: Tr.tr("Pasta com todos os apps em ordem alfabética, separados por letra")
            checked: DockSettings.allAppsFolder
            onToggled: DockSettings.allAppsFolder = checked
        }

        Repeater {
            model: DockSettings.folderDefs

            ToggleRow {
                required property var modelData
                required property int index

                last: index === DockSettings.folderDefs.length - 1
                Layout.fillWidth: true
                text: modelData.name
                subtext: Tr.tr("Apps da categoria %1, em ordem alfabética").arg(modelData.id)
                checked: DockSettings.folders.includes(modelData.id)
                onToggled: DockSettings.setFolder(modelData.id, checked)
            }
        }

        SectionHeader {
            text: Tr.tr("Apps fixados — arraste ⠿ para reordenar")
        }

        Repeater {
            model: ScriptModel {
                values: [...DockSettings.pinnedApps]
            }

            ConnectedRect {
                id: pinnedRow

                required property string modelData
                required property int index

                Layout.fillWidth: true
                first: index === 0
                last: false
                implicitHeight: rowLayout.implicitHeight + Tokens.padding.medium * 2
                z: root.dragFrom === index ? 10 : 0
                opacity: root.dragFrom === index ? 0.9 : 1

                transform: Translate {
                    y: root.rowOffset(pinnedRow.index)

                    Behavior on y {
                        enabled: !root.committing && root.dragFrom !== pinnedRow.index
                        Anim {}
                    }
                }

                RowLayout {
                    id: rowLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.medium
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "drag_indicator"
                        color: dragArea.pressed ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant

                        MouseArea {
                            id: dragArea

                            property real startY

                            anchors.fill: parent
                            anchors.margins: -Tokens.padding.small
                            preventStealing: true
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                            onPressed: mouse => {
                                startY = mapToItem(root, 0, mouse.y).y;
                                root.rowStep = pinnedRow.height + Tokens.spacing.extraSmall / 2;
                                root.dragDy = 0;
                                root.dragTo = pinnedRow.index;
                                root.dragFrom = pinnedRow.index;
                            }
                            onPositionChanged: mouse => {
                                if (root.dragFrom < 0)
                                    return;
                                const dy = mapToItem(root, 0, mouse.y).y - startY;
                                root.dragDy = dy;
                                const last = DockSettings.pinnedApps.length - 1;
                                root.dragTo = Math.max(0, Math.min(last, pinnedRow.index + Math.round(dy / root.rowStep)));
                            }
                            onReleased: {
                                const from = root.dragFrom;
                                const to = root.dragTo;
                                root.committing = true;
                                root.dragFrom = -1;
                                root.dragTo = -1;
                                root.dragDy = 0;
                                root.movePinnedApp(from, to);
                                Qt.callLater(() => root.committing = false);
                            }
                            onCanceled: {
                                root.dragFrom = -1;
                                root.dragTo = -1;
                                root.dragDy = 0;
                            }
                        }
                    }

                    IconImage {
                        source: Quickshell.iconPath(root.appEntry(pinnedRow.modelData)?.icon ?? "", "application-x-executable")
                        implicitWidth: 24
                        implicitHeight: 24
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: root.appEntry(pinnedRow.modelData)?.name ?? pinnedRow.modelData
                        font: Tokens.font.body.medium
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: root.removePinnedApp(pinnedRow.index)
                    }
                }
            }
        }

        DialogSelectButton {
            Layout.fillWidth: true

            rootParent: root.flickable
            icon: "add"
            label: Tr.tr("Fixar um app")
            header: Tr.tr("Escolha o app para fixar")
            acceptLabel: Tr.tr("Fixar")

            model: [...DesktopEntries.applications.values].filter(a => a.id && a.name && !DockSettings.pinnedApps.includes(a.id)).sort((a, b) => a.name.localeCompare(b.name)).map(a => ({
                        id: a.id,
                        label: a.name
                    }))

            onAccepted: {
                if (selectedItem)
                    root.addPinnedApp(selectedItem);
            }
        }
    }
}
