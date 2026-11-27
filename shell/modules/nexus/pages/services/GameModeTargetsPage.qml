pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.components.images
import qs.modules.nexus.common
import qs.services
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Eclipse
import qs.i18n

PageBase {
    id: root
    
    title: Tr.tr("Janelas alvo")
    isSubPage: true

    function addTarget(value: string): void {
        if (!value)
            return;
        const list = Array.from(GlobalConfig.utilities.gameMode.autoEnableRegexes);
        if (!list.includes(value)) {
            list.push(value);
            GlobalConfig.utilities.gameMode.autoEnableRegexes = list;
            GlobalConfig.save();
        }
    }

    ColumnLayout {
        id: mainLayout
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Adicionar janela alvo")
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: contentRow.implicitHeight + Tokens.padding.medium * 2
            z: 1

            ConnectedRect {
                anchors.fill: parent
                first: true
            }

            RowLayout {
                id: contentRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Tokens.padding.largeIncreased
                anchors.rightMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Regex personalizado")
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Adicione uma classe ou padrão regex personalizado")
                        font: Tokens.font.label.small
                        color: Colours.palette.m3outline
                        elide: Text.ElideRight
                    }
                }

                StyledTextField {
                    id: customInput

                    Layout.preferredWidth: Tokens.sizes.nexus.textFieldWidth
                    Layout.maximumWidth: contentRow.width / 2
                    Layout.alignment: Qt.AlignVCenter
                    verticalPadding: Tokens.padding.small
                    placeholderText: "^steam_app_.*$"
                    onAccepted: {
                        root.addTarget(text);
                        text = "";
                    }
                }

                IconButton {
                    Layout.alignment: Qt.AlignVCenter
                    icon: "add"
                    type: IconButton.Tonal
                    onClicked: {
                        root.addTarget(customInput.text);
                        customInput.text = "";
                    }
                }
            }
        }

        AutoEnableRow {
            Layout.fillWidth: true
            last: true
            icon: "touch_app"
            label: Tr.tr("Escolher entre as janelas abertas")
            status: Tr.tr("Selecione uma janela aberta para adicioná-la automaticamente")
            onSelected: windowClass => root.addTarget(windowClass)
        }

        SectionHeader {
            text: Tr.tr("Lista de janelas alvo")
        }

        ItemList {
            id: targetList

            showList: true
            first: true
            last: true
            placeholderIcon: "sports_esports"
            placeholderText: Tr.tr("Nenhuma janela alvo")
            model: GlobalConfig.utilities.gameMode.autoEnableRegexes

            delegate: Item {
                id: delegateRect

                required property string modelData
                required property int index
                readonly property bool isRegex: modelData.startsWith("^") && modelData.endsWith("$")

                anchors.left: targetList.list.contentItem.left
                anchors.right: targetList.list.contentItem.right
                implicitHeight: itemLayout.implicitHeight + Tokens.padding.medium * 2

                RowLayout {
                    id: itemLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    IconImage {
                        visible: !delegateRect.isRegex
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.5)
                        source: delegateRect.isRegex ? "" : Quickshell.iconPath(delegateRect.modelData, "image-missing")
                    }

                    MaterialIcon {
                        visible: delegateRect.isRegex
                        text: "code"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: delegateRect.modelData
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: {
                            const list = Array.from(GlobalConfig.utilities.gameMode.autoEnableRegexes);
                            list.splice(delegateRect.index, 1);
                            GlobalConfig.utilities.gameMode.autoEnableRegexes = list;
                            GlobalConfig.save();
                        }
                    }
                }
            }
        }
    }

    component AutoEnableRow: PopupRow {
        id: row

        readonly property int popupHeight: root.flickable.height - y + root.flickable.contentY - Tokens.padding.large - Tokens.padding.extraExtraLarge

        signal selected(windowClass: string)

        keepPopupAsChild: {
            if (root.nState.animatingContainer || root.opacity < 1)
                return true;

            let p = root.parent;
            while (p && p.objectName !== "PageContainer")
                p = p.parent;
            return p?.opacity < 1;
        }
        popup.topMovement: Math.max(Tokens.sizes.nexus.minPopupHeight - popupHeight, Tokens.padding.large)

        Loader {
            anchors.centerIn: parent
            active: row.popup.animDriver > 0

            sourceComponent: Item {
                implicitWidth: Tokens.sizes.nexus.popupWidth
                implicitHeight: CUtils.clamp(row.popupHeight, Tokens.sizes.nexus.minPopupHeight, Tokens.sizes.nexus.maxPopupHeight)

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    VerticalFadeListView {
                        id: list
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Connections {
                            target: Hyprland.toplevels
                            function onValuesChanged() {
                                list.updateModel();
                            }
                        }

                        function updateModel() {
                            let toplevels = [];
                            for (const toplevel of Hyprland.toplevels.values) {
                                if (toplevel.lastIpcObject) {
                                    toplevels.push(toplevel);
                                }
                            }
                            list.model = toplevels.sort((a, b) => (a.lastIpcObject?.title ?? "").localeCompare(b.lastIpcObject?.title ?? ""));
                        }

                        Component.onCompleted: updateModel()

                        delegate: StateLayer {
                            id: windowItem

                            required property var modelData
                            required property int index

                            anchors.fill: undefined
                            anchors.left: list.contentItem.left
                            anchors.right: list.contentItem.right
                            implicitHeight: itemLayout.implicitHeight + itemLayout.anchors.margins * 2
                            radius: Tokens.rounding.small

                            onClicked: {
                                row.popup.open = false;
                                row.selected(modelData.lastIpcObject?.class ?? "");
                            }

                            RowLayout {
                                id: itemLayout

                                anchors.fill: parent
                                anchors.margins: Tokens.padding.medium
                                spacing: Tokens.spacing.medium

                                IconImage {
                                    asynchronous: true
                                    implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.8)
                                    source: Quickshell.iconPath(windowItem.modelData.lastIpcObject?.class ?? "", "image-missing")
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    StyledText {
                                        Layout.fillWidth: true
                                        text: windowItem.modelData.lastIpcObject?.title ?? Tr.tr("Desconhecido")
                                        font: Tokens.font.body.small
                                        elide: Text.ElideRight
                                    }

                                    StyledText {
                                        Layout.fillWidth: true
                                        visible: text !== ""
                                        text: windowItem.modelData.lastIpcObject?.class ?? ""
                                        color: Colours.palette.m3outline
                                        font: Tokens.font.label.small
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
